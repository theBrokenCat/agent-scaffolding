"""Check relative inline Markdown links in Git's view of the working tree."""
import os
from pathlib import Path
import re
import subprocess
import sys
from urllib.parse import unquote, urlsplit

root = Path(sys.argv[1]).resolve()
files = subprocess.check_output(
    ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "*.md"],
    cwd=root,
)
if not files:
    sys.exit("No Markdown files found")
errors = []
for name in files.split(b"\0")[:-1]:
    doc = root / os.fsdecode(name)
    if not doc.is_file():  # Pending deletion.
        continue
    for match in re.finditer(r"\]\((<[^>]+>|[^)]+)\)", doc.read_text(encoding="utf-8")):
        target = urlsplit(match[1].strip("<>"))
        if target.scheme or target.netloc or not target.path:
            continue
        if not (doc.parent / unquote(target.path)).exists():
            errors.append(f"broken link in {doc.relative_to(root)}: {match[1]}")
if errors:
    sys.exit("\n".join(errors))
