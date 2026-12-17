#!/usr/bin/env bash
# Write stamp after a security-code-review so commit/push can proceed.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ROOT="$ROOT" python3 <<'PY'
import os
from importlib.machinery import SourceFileLoader
from pathlib import Path

root = Path(os.environ["ROOT"])
lib = SourceFileLoader(
    "lib_security_review",
    str(root / ".cursor" / "hooks" / "lib-security-review.py"),
).load_module()
repo = lib.repo_root(str(root))
fp = lib.write_stamp(repo)
print(f"security-review stamp ok: {fp[:12]}…")
print(f"wrote {lib.stamp_path(repo)}")
PY
