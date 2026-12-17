#!/usr/bin/env python3
"""Fingerprint + stamp helpers for security-code-review gate."""
from __future__ import annotations

import hashlib
import os
import subprocess
import sys
from pathlib import Path

STAMP_NAME = "security-review.stamp"


def repo_root(cwd: str | None = None) -> Path:
    r = subprocess.run(
        ["git", "rev-parse", "--show-toplevel"],
        cwd=cwd or None,
        capture_output=True,
        text=True,
    )
    if r.returncode != 0:
        return Path(cwd or os.getcwd()).resolve()
    return Path(r.stdout.strip())


def stamp_path(root: Path) -> Path:
    return root / ".cursor" / STAMP_NAME


def _git(root: Path, *args: str) -> str:
    r = subprocess.run(
        ["git", *args],
        cwd=root,
        capture_output=True,
        text=True,
    )
    return r.stdout if r.returncode == 0 else ""


def fingerprint(root: Path) -> str:
    head = _git(root, "rev-parse", "HEAD").strip() or "NOHEAD"
    status = _git(root, "status", "--porcelain=v1")
    staged = _git(root, "diff", "--cached")
    unstaged = _git(root, "diff")
    blob = f"{head}\n--STATUS--\n{status}\n--STAGED--\n{staged}\n--UNSTAGED--\n{unstaged}"
    return hashlib.sha256(blob.encode()).hexdigest()


def write_stamp(root: Path) -> str:
    fp = fingerprint(root)
    path = stamp_path(root)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(fp + "\n", encoding="utf-8")
    return fp


def stamp_matches(root: Path) -> bool:
    path = stamp_path(root)
    if not path.is_file():
        return False
    stored = path.read_text(encoding="utf-8").strip().splitlines()
    if not stored:
        return False
    return stored[0].strip() == fingerprint(root)


def json_out(obj: dict) -> None:
    import json

    sys.stdout.write(json.dumps(obj))
