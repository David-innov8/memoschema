#!/usr/bin/env python3
"""Anti-loop workflow state for review → fix → verify (max one fix round)."""
from __future__ import annotations

import json
import sys
from pathlib import Path

from importlib.machinery import SourceFileLoader

ROOT = Path(__file__).resolve().parents[2]
lib = SourceFileLoader(
    "lib_security_review",
    str(Path(__file__).resolve().parent / "lib-security-review.py"),
).load_module()

STATE_NAME = "security-workflow.json"
REPORT_NAME = "security-review-report.md"
MAX_FIX_ROUNDS = 1


def state_path(root: Path) -> Path:
    return root / ".cursor" / STATE_NAME


def report_path(root: Path) -> Path:
    return root / ".cursor" / REPORT_NAME


def load(root: Path) -> dict:
    path = state_path(root)
    if not path.is_file():
        return {
            "phase": "idle",
            "fix_rounds": 0,
            "max_fix_rounds": MAX_FIX_ROUNDS,
            "tree_fp": None,
        }
    return json.loads(path.read_text(encoding="utf-8"))


def save(root: Path, state: dict) -> None:
    path = state_path(root)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(state, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    root = lib.repo_root(str(ROOT))
    if len(sys.argv) < 2:
        print(
            "usage: security-workflow.py "
            "status|reviewed|fixes_proposed|fixes_applied|verified|reset|can_fix",
            file=sys.stderr,
        )
        raise SystemExit(2)

    cmd = sys.argv[1]
    state = load(root)

    if cmd == "status":
        print(json.dumps(state, indent=2))
        return

    if cmd == "can_fix":
        ok = state.get("fix_rounds", 0) < state.get("max_fix_rounds", MAX_FIX_ROUNDS)
        print("yes" if ok else "no")
        raise SystemExit(0 if ok else 1)

    if cmd == "reset":
        save(
            root,
            {
                "phase": "idle",
                "fix_rounds": 0,
                "max_fix_rounds": MAX_FIX_ROUNDS,
                "tree_fp": None,
            },
        )
        print("reset")
        return

    if cmd == "reviewed":
        prev = state.get("phase")
        # New cycle after idle/verified → allow one fix round again.
        if prev in (None, "idle", "verified"):
            state["fix_rounds"] = 0
        state["phase"] = "reviewed"
        state["tree_fp"] = lib.fingerprint(root)
        save(root, state)
        print(f"phase=reviewed fix_rounds={state.get('fix_rounds', 0)}")
        print(f"report={report_path(root)}")
        return

    if cmd == "fixes_proposed":
        if state.get("fix_rounds", 0) >= state.get("max_fix_rounds", MAX_FIX_ROUNDS):
            print("blocked: max fix rounds already used; verify-only or ask user", file=sys.stderr)
            raise SystemExit(1)
        state["phase"] = "fixes_proposed"
        save(root, state)
        print("phase=fixes_proposed")
        return

    if cmd == "fixes_applied":
        if state.get("fix_rounds", 0) >= state.get("max_fix_rounds", MAX_FIX_ROUNDS):
            print("blocked: max fix rounds already used", file=sys.stderr)
            raise SystemExit(1)
        state["phase"] = "fixes_applied"
        state["fix_rounds"] = int(state.get("fix_rounds", 0)) + 1
        state["tree_fp"] = lib.fingerprint(root)
        save(root, state)
        print(f"phase=fixes_applied fix_rounds={state['fix_rounds']}")
        return

    if cmd == "verified":
        state["phase"] = "verified"
        state["tree_fp"] = lib.fingerprint(root)
        save(root, state)
        lib.write_stamp(root)
        print("phase=verified (stamp written)")
        return

    print(f"unknown command: {cmd}", file=sys.stderr)
    raise SystemExit(2)


if __name__ == "__main__":
    main()
