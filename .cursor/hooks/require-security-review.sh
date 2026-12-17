#!/usr/bin/env bash
# Deny git commit / git push until security-code-review stamp matches the tree.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INPUT="$(cat)"
HOOK_INPUT="$INPUT" ROOT="$ROOT" python3 <<'PY'
import json, os, re, sys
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

cmd = data.get("command") or ""
cwd = data.get("cwd") or str(root)

if not re.search(
    r"(?:^|[;&|]\s*|&&\s*|\|\|\s*)git\s+(?:-C\s+\S+\s+)*(?:commit|push)\b",
    cmd,
):
    lib.json_out({"permission": "allow"})
    raise SystemExit(0)

if os.environ.get("SECURITY_REVIEW_BYPASS") == "1":
    lib.json_out({"permission": "allow"})
    raise SystemExit(0)

repo = lib.repo_root(cwd)
if lib.stamp_matches(repo):
    lib.json_out({"permission": "allow"})
    raise SystemExit(0)

lib.json_out({
    "permission": "deny",
    "user_message": "Blocked: security code review required before commit/push.",
    "agent_message": (
        "git commit/push denied until a security review stamp matches this tree. "
        "1) Run the security-code-review subagent (/security-code-review) on the diff. "
        "2) After the report, run: bash .cursor/hooks/mark-security-review.sh "
        "3) Retry commit/push. "
        "Emergency only: SECURITY_REVIEW_BYPASS=1 (ask the user first)."
    ),
})
PY
