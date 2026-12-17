#!/usr/bin/env bash
# After a successful git commit, refresh stamp so push is allowed for this HEAD.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INPUT="$(cat)"
HOOK_INPUT="$INPUT" ROOT="$ROOT" python3 <<'PY'
import json, os
from importlib.machinery import SourceFileLoader
from pathlib import Path

root = Path(os.environ["ROOT"])
lib = SourceFileLoader(
    "lib_security_review",
    str(root / ".cursor" / "hooks" / "lib-security-review.py"),
).load_module()

raw = os.environ.get("HOOK_INPUT") or ""
try:
    data = json.loads(raw) if raw.strip() else {}
except json.JSONDecodeError:
    data = {}

code = data.get("exit_code", data.get("status", 0))
if code not in (0, "0", None, ""):
    raise SystemExit(0)

cwd = data.get("cwd") or str(root)
repo = lib.repo_root(cwd)
if not lib.stamp_path(repo).is_file():
    raise SystemExit(0)
lib.write_stamp(repo)
PY
