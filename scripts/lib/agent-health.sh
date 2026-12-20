#!/bin/sh

# Catalog drift requires a migration decision. Never adopt or discard a file
# simply because its name appears in the host's agents directory.
agent_catalog_matches() (
  targets=$(scaffolding_targets) || exit 1
  [ -n "$targets" ] || exit 1
  printf '%s\n' "$targets" | awk -F'|' '
    NR==FNR { want[$1]=1; next }
    $1=="entry" { seen[$2]++ }
    END {
      for (n in want) if (!(n in seen)) {print "UNRECORDED",n; bad=1}
      for (n in seen) if (!(n in want)) {print "RETIRED",n; bad=1}
      exit bad
    }' - "$SCAFFOLDING_MANIFEST"
)

# Reserve a non-directory in the private backup. A directory replacing
# the source cannot be renamed over it, even after the last type check.
agent_capture() {
  link "$backup/guard" "$2" && mv "$1" "$2"
}

# On interruption only undo publications that are still our exact files.
# Leave uncertain destinations and the private recovery directory untouched.
agent_repair_rollback() {
  [ -f "$backup/manifest.new" ] || return 0
  while IFS='|' read -r name destination recorded current state; do
    # Capture instead of unlinking by name. If an editor won the race,
    # its actual file takes precedence over the pre-repair version.
    restore=$backup/$name.old
    if [ ! -L "$destination" ] && [ "$destination" -ef "$backup/$name.new" ]; then
      captured=$backup/$name.interrupted
      agent_capture "$destination" "$captured" || continue
      if [ -L "$captured" ] || [ ! "$captured" -ef "$backup/$name.new" ] ||
         [ "$(cksum < "$captured")" != "$current" ]; then
        restore=$captured
      fi
    fi
    [ ! -e "$destination" ] && [ ! -L "$destination" ] || continue
    if [ -L "$restore" ]; then
      # Preserve even dangling relative links without dereferencing them.
      # Use the parent as ln's directory operand so a late directory at
      # the exact filename makes publication fail instead of nesting.
      alias_path=$backup/links/${destination##*/}
      ln -P "$restore" "$alias_path" && ln -P "$alias_path" "$(dirname "$destination")" || continue
    elif [ -f "$restore" ] && [ ! "$restore" -ef "$backup/guard" ]; then
      cp -p "$restore" "$backup/$name.restore" || continue
      link "$backup/$name.restore" "$destination" && rm "$backup/$name.restore"
    fi
  done < "$backup/plan"
  echo "STOP repair interrupted; verify $backup" >&2
}

# Only repair definitions that are missing or still match our last install.
# Use the actual generator once, and keep the original migration backups intact.
agent_health() (
  umask 077
  scaffolding_target_parents_are_safe || exit 1
  scratch=$(mktemp -d "${TMPDIR:-/tmp}/agent-health.XXXXXXXX")
  trap 'rm -rf "$scratch"' EXIT
  scaffolding_targets > "$scratch/targets"
  mkdir "$scratch/render"
  "$SCAFFOLDING_ROOT/scripts/gen-agents" --host "$agent_host" --require-local-map \
    --out "$scratch/render" >/dev/null
  : > "$scratch/plan"
  ok=0 total=0 changed=0
  while IFS='|' read -r name destination source; do
    total=$((total + 1))
    recorded=$(scaffolding_manifest_field "$(scaffolding_manifest_entry "$name")" 7)
    rendered=$scratch/render/${destination##*/}
    [ -s "$rendered" ] || stop "missing render $name"
    current=$(cksum < "$rendered")
    if [ -L "$destination" ] || { [ -e "$destination" ] && [ ! -f "$destination" ]; }; then
      state=UNSAFE
    elif [ ! -e "$destination" ]; then
      state=MISSING
    elif [ "$(cksum < "$destination")" != "$recorded" ]; then
      state=MODIFIED
    elif [ "$current" != "$recorded" ]; then
      state=OUTDATED
    else
      ok=$((ok + 1))
      continue
    fi
    printf '%s %s\n' "$state" "$name"
    case $state in
      MISSING|OUTDATED)
        printf '%s|%s|%s|%s|%s\n' "$name" "$destination" "$recorded" "$current" "$state" >> "$scratch/plan" ;;
      *) changed=1 ;;
    esac
  done < "$scratch/targets"
  printf 'AGENTS %s %s/%s current; runtime unknown\n' "$agent_host" "$ok" "$total"
  if [ "$command" = doctor ]; then
    [ "$total" -gt 0 ] && [ "$ok" = "$total" ] || exit 1
    exit 0
  fi
  [ "$changed" = 0 ] || stop 'preserve modified or unsafe definitions; no files changed'
  [ -s "$scratch/plan" ] || { echo 'NOOP repair'; exit 0; }
  [ "$apply" = true ] || { echo 'PLAN repair listed definitions only'; exit 0; }

  command -v link >/dev/null || stop 'repair requires link'
  backup=$(mktemp -d "$SCAFFOLDING_STATE_DIR/repair.$agent_host.XXXXXXXX")
  printf 'BACKUP %s\n' "$backup"
  cp -p "$SCAFFOLDING_MANIFEST" "$backup/manifest"
  cp "$scratch/plan" "$backup/plan"
  mkdir "$backup/links"
  : > "$backup/guard"
  awk -F'|' 'BEGIN {OFS=FS} NR==FNR {sum[$1]=$4; next}
    $1=="entry" && ($2 in sum) {$7=sum[$2]} {print}' \
    "$backup/plan" "$backup/manifest" > "$backup/manifest.new"
  trap 'agent_repair_rollback; rm -rf "$scratch"' EXIT
  trap 'exit 1' HUP INT TERM
  while IFS='|' read -r name destination recorded current state; do
    mkdir -p "$(dirname "$destination")"
    cp "$scratch/render/${destination##*/}" "$backup/$name.new"
    if [ "$state" = OUTDATED ]; then
      [ ! -L "$destination" ] && [ -f "$destination" ] &&
        [ "$(cksum < "$destination")" = "$recorded" ] || stop "changed during repair: $name"
      # A save can replace the pathname after the check. Validate the
      # actual file captured by rename before publishing a replacement.
      old=$backup/$name.old
      agent_capture "$destination" "$old" || stop "cannot capture $name"
      [ ! -L "$old" ] && [ -f "$old" ] &&
        [ "$(cksum < "$old")" = "$recorded" ] || stop "changed during repair: $name"
    fi
    # Exclusive publication. Never overwrite a file that appeared after planning.
    [ ! -e "$destination" ] && [ ! -L "$destination" ] &&
      link "$backup/$name.new" "$destination" || stop "repair interrupted; inspect $backup"
  done < "$backup/plan"
  cmp -s "$backup/manifest" "$SCAFFOLDING_MANIFEST" || stop "manifest changed; inspect $backup"
  mv "$backup/manifest.new" "$SCAFFOLDING_MANIFEST"
  trap 'rm -rf "$scratch"' EXIT
  for staged in "$backup"/*.new; do rm "$staged"; done
  echo 'APPLY repair complete'
)
