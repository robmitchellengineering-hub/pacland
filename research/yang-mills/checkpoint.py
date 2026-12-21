#!/usr/bin/env python3
"""Checkpoint one Yang–Mills worktree. Run from the repository root on a topic branch."""
import argparse
import fcntl
import os
from pathlib import Path
import subprocess
import sys
import time
from datetime import datetime, timezone

LOG = "research/yang-mills/RECOVERY.md"
PERIOD = 300
LIMIT = 600


def git(*args, timeout=45):
    result = subprocess.run(["git", "--literal-pathspecs", *args], capture_output=True,
                            text=True, timeout=timeout, env={**os.environ, "GIT_TERMINAL_PROMPT": "0"})
    if result.returncode:
        raise RuntimeError(result.stderr.strip() or result.stdout.strip() or "git command failed")
    return result.stdout.strip()


def branch():
    if git("rev-parse", "--show-prefix") or not Path(LOG).is_file():
        raise RuntimeError("Run at the PACLAND worktree root.")
    name = git("branch", "--show-current")
    if not name or name in {"main", "master", "gh-pages", "feat/continuum-limit"}:
        raise RuntimeError("Use a dedicated working branch, separate from the base and publication branches.")
    return name


def paths(requested):
    allowed = [LOG]
    for name in [LOG, *requested]:
        file = Path(name)
        if (file.is_absolute() or ".." in file.parts or str(file) != name or
                not file.is_file() or file.resolve() != Path.cwd() / file or
                any(part.startswith(".") for part in file.parts) or
                any(c in name for c in "\n\r\t") or
                file.suffix not in {".lean", ".md", ".tex", ".pdf", ".py", ".json", ".html", ".yml"}):
            raise RuntimeError(f"Use an exact, existing, non-hidden research file: {name}")
        if name not in allowed:
            allowed.append(name)
    return allowed


def age(now):
    stamp = git("log", "-1", "--format=%ct", "--", LOG)
    return max(0, now - int(stamp)) if stamp else float("inf")


def snapshot(args, expected):
    lock = Path(git("rev-parse", "--git-path", "ym-checkpoint.lock"))
    with lock.open("a") as handle:
        fcntl.flock(handle, fcntl.LOCK_EX)
        if branch() != expected:
            raise RuntimeError("Branch changed. Restart the timer in the correct worktree.")
        files = paths(args.file)
        for marker in ("MERGE_HEAD", "REVERT_HEAD", "CHERRY_PICK_HEAD", "rebase-apply", "rebase-merge"):
            if Path(git("rev-parse", "--git-path", marker)).exists():
                raise RuntimeError("Finish the current Git operation before checkpointing.")
        if git("ls-files", "--unmerged"):
            raise RuntimeError("Resolve conflicts before checkpointing.")
        if git("diff", "--cached", "--name-only", "--", *files):
            raise RuntimeError("Commit or unstage the selected files first. No staged content changed.")
        automatic = args.command == "watch"
        changed = git("status", "--porcelain", "--untracked-files=all", "--", *files)
        if automatic and not changed and age(time.time()) < PERIOD - 1:
            return
        parent = git("rev-parse", "HEAD")
        stamp = datetime.now(timezone.utc).isoformat(timespec="seconds")
        lines = ["", f"### {stamp} · {expected}", "", f"Parent `{parent}`", ""]
        if automatic:
            lines += ["**Timed recovery copy.** In progress. No verification or new result is implied.",
                      "Use the most recent substantive entry for findings and open work.",
                      "Review this commit with `git show --stat` and rerun checks on unfinished files."]
        else:
            lines += [f"- **{label}** {getattr(args, key).strip()}" for key, label in
                      [("done", "Completed"), ("finding", "Finding"), ("checks", "Checks"),
                       ("open", "Outstanding"), ("next", "Resume")]]
        lines += ["", "Monitored files " + ", ".join(f"`{p}`" for p in files) + "."]
        with open(LOG, "a", encoding="utf-8") as f:
            f.write("\n".join(lines) + "\n")
            f.flush()
            os.fsync(f.fileno())
        # No recursive staging. A new file needs an explicit path even on the first save.
        git("add", "--", *files)
        title = "Timed Yang-Mills recovery copy" if automatic else "Yang-Mills checkpoint: " + args.done.splitlines()[0][:80]
        git("commit", "--only", "-m", title, "--", *files)
        head = git("rev-parse", "HEAD")
        print(f"LOCAL {head} {expected}", flush=True)
    if args.push:
        ref = f"refs/heads/{expected}"
        try:
            git("push", "origin", f"{head}:{ref}", timeout=35)
            if git("ls-remote", "origin", ref).split()[0] != head:
                raise RuntimeError("Remote HEAD differs.")
        except (RuntimeError, subprocess.TimeoutExpired, IndexError) as exc:
            print(f"REMOTE UNCONFIRMED. Local checkpoint {head} retained. {exc}", file=sys.stderr, flush=True)
            if not automatic:
                raise SystemExit(3)
        else:
            print(f"REMOTE VERIFIED {head}", flush=True)


def watch(args, expected):
    # A foreground, session-scoped timer. A failed remote never stops local saves.
    deadline = time.monotonic() + PERIOD
    print(f"Watching {expected} every five minutes. Ctrl-C stops this timer.", flush=True)
    while True:
        time.sleep(max(0, deadline - time.monotonic()))
        snapshot(args, expected)
        deadline = max(deadline + PERIOD, time.monotonic() + 1)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("status", help="Exit 2 if no local checkpoint in the last ten minutes.")
    for action in ["save", "watch"]:
        sub = commands.add_parser(action)
        sub.add_argument("--file", action="append", default=[], help="Exact file to include. Repeat as needed.")
        sub.add_argument("--push", action="store_true", help="Also push this branch to origin and verify the ref.")
        if action == "save":
            for key in ["done", "finding", "checks", "open", "next"]:
                sub.add_argument("--" + key, required=True)
    args = parser.parse_args()
    if args.command == "status":
        elapsed = age(time.time())
        print(git("log", "-1", "--format=%H %cI %s", "--", LOG))
        print("LOCAL", "OVERDUE" if elapsed >= LIMIT else "CURRENT", f"({elapsed:.0f}s)")
        return 2 if elapsed >= LIMIT else 0
    current = branch()
    paths(args.file)
    if args.command == "watch":
        watch(args, current)
    elif all(getattr(args, key).strip() for key in ["done", "finding", "checks", "open", "next"]):
        snapshot(args, current)
    else:
        parser.error("Fill all five checkpoint fields.")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        sys.exit(0)
    except (RuntimeError, OSError, subprocess.TimeoutExpired) as exc:
        sys.exit(f"Checkpoint stopped. Inspect git status and the recovery log. {exc}")
