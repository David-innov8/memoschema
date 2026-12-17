#!/usr/bin/env bash
# Install repo git hooks (does not change git config).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
HOOKS_DIR="$ROOT/.git/hooks"
SRC="$ROOT/.cursor/hooks/pre-push-main-security.sh"

if [[ ! -d "$HOOKS_DIR" ]]; then
  echo "No .git/hooks — is this a git repo?" >&2
  exit 1
fi

cp "$SRC" "$HOOKS_DIR/pre-push"
chmod +x "$HOOKS_DIR/pre-push" "$SRC"
echo "Installed: .git/hooks/pre-push → blocks push to main/master without security review"
