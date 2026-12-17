#!/usr/bin/env bash
# Git pre-push: block pushes to main/master without a matching security-review stamp.
# Installed as .git/hooks/pre-push (see install-git-hooks.sh).
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
HOOK_DIR="$ROOT/.cursor/hooks"
PROTECTED='^(main|master)$'

if [[ "${SECURITY_REVIEW_BYPASS:-}" == "1" ]]; then
  echo "pre-push: SECURITY_REVIEW_BYPASS=1 — allowing protected-branch push" >&2
  exit 0
fi

pushing_protected=0
while read -r local_ref local_sha remote_ref remote_sha; do
  [[ -z "${local_ref:-}" ]] && continue
  # delete
  if [[ "$local_sha" =~ ^0+$ ]]; then
    continue
  fi
  if [[ "$remote_ref" =~ refs/heads/(.+)$ ]]; then
    branch="${BASH_REMATCH[1]}"
    if [[ "$branch" =~ $PROTECTED ]]; then
      pushing_protected=1
      break
    fi
  fi
done

if [[ "$pushing_protected" -eq 0 ]]; then
  exit 0
fi

# Require stamp for current tree (same fingerprint as agent gate).
if ! python3 - "$ROOT" <<'PY'
import sys
from importlib.machinery import SourceFileLoader
from pathlib import Path

root = Path(sys.argv[1])
lib = SourceFileLoader(
    "lib_security_review",
    str(root / ".cursor" / "hooks" / "lib-security-review.py"),
).load_module()

if not lib.stamp_matches(root):
    sys.stderr.write(
        "pre-push blocked: push to main/master requires a security code review stamp.\n"
        "1) /security-code-review (then /security-fix if needed, then verify)\n"
        "2) python3 .cursor/hooks/security-workflow.py verified\n"
        "   (or: bash .cursor/hooks/mark-security-review.sh)\n"
        "3) git push again\n"
        "Emergency only: SECURITY_REVIEW_BYPASS=1 git push …\n"
    )
    raise SystemExit(1)

# Prefer verified phase when workflow state exists.
wf = root / ".cursor" / "security-workflow.json"
if wf.is_file():
    import json
    state = json.loads(wf.read_text(encoding="utf-8"))
    phase = state.get("phase")
    if phase not in ("verified", "idle"):
        # idle = never started; allow if stamp matches (manual mark).
        # reviewed/fixes_* = mid-cycle — block push to main.
        if phase in ("reviewed", "fixes_proposed", "fixes_applied"):
            sys.stderr.write(
                f"pre-push blocked: security workflow phase is '{phase}', not verified.\n"
                "Finish verify-only /security-code-review, then:\n"
                "  python3 .cursor/hooks/security-workflow.py verified\n"
            )
            raise SystemExit(1)
PY
then
  exit 1
fi

echo "pre-push: security review stamp OK for main/master" >&2
exit 0
