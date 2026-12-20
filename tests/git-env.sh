# Sourced by the launcher and by suites that invoke Git directly. A hook's
# exported repository, index or config overrides take precedence over git -C.
# Abort before any fixture writes if Git cannot enumerate its local variables.
git_local_vars=$(git rev-parse --local-env-vars) || exit 1
for git_local_var in $git_local_vars; do
  unset "$git_local_var"
done
unset git_local_var git_local_vars

# Do not install personal template hooks or inherit signing and hooks settings.
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_TEMPLATE_DIR=
