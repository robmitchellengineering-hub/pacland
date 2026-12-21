# Resume and checkpoint a Yang–Mills session

Run from the PACLAND root on Linux or macOS with Python 3.10+ and Git. A session means a dedicated working branch and worktree. Leave the base branch intact. The log is [RECOVERY.md](RECOVERY.md). Entries are chronological and include their parent. The commit carrying each entry has its own Git timestamp and hash.

## Start

```bash
git status --short --branch
git log -5 --oneline
tail -60 research/yang-mills/RECOVERY.md
python3 research/yang-mills/checkpoint.py status
```

An old checkpoint is expected when returning after a break. Record the starting state and the actual objective with the save command below. In a foreground task or a second terminal in **this same worktree**, start the timer. Replace the example file list with the exact working files. Create empty new files first if needed. The log itself is always included.

```bash
python3 research/yang-mills/checkpoint.py watch \
  --file pacland-proof/PaclandProof/QM/PhaseGap.lean \
  --file docs/MILLENNIUM-PAPER.tex
```

With an authorised writable GitHub origin, append `--push` to watch and save. Each push is a normal push to the current branch, followed by an independent ref check. A failed push leaves local history intact. Manual save exits 3 on a remote failure. Watch reports it and continues locally. Never force push. When disconnected, export a bundle after each significant finding and before leaving.

## While working

Put findings and attempts directly into the log or a watched research file immediately. Every five minutes the running watcher commits the current log and selected files, including unfinished work, unless a recent save already covers the interval. It cannot observe unsaved editor buffers or reasoning. **Every 5–10 active minutes**, and at each result or transition, supply a substantive entry like this one. State explicitly when there is no new result. Replace all example text.

```bash
python3 research/yang-mills/checkpoint.py save \
  --done "Compared the return operators on a fixed word list" \
  --finding "The test only controls this list" \
  --checks "Record actual command, exit status and evidence here" \
  --open "The uniform inequality across all lists is still needed" \
  --next "Inspect the mixed entries of equation (6)" \
  --file docs/MILLENNIUM-PAPER.tex
```

Only explicitly selected regular files are included. Avoid credentials, datasets, build products and changes from other sessions. Staged changes in selected files or an in-progress merge stop the operation. Unrelated staged work stays staged. For other files and deletions use a separate reviewed commit. Restart the timer if the file list or branch changes. `status` exits 2 at ten minutes since the last local log commit. Inspect the printed time, not just the process list. If a timer stops, make a manual checkpoint and restart it immediately.

## Close or switch

Stop watch with Ctrl-C, make a final substantive save, then check the actual local and remote heads. A matching SHA is the evidence of remote persistence. If there is no match, make an incremental bundle. Use the common base at which this review started, changing it for independent future lines of work.

```bash
git status --short --branch
git log -1 --format='%H %cI %s'
git ls-remote origin "refs/heads/$(git branch --show-current)"
base=53f0753d6a7848ffb4e9f5fe20fe5a397ccc7dfb
out="../PACLAND-YM-$(git rev-parse --short HEAD).bundle"
git bundle create "$out" "refs/heads/$(git branch --show-current)" "^$base"
git bundle verify "$out"
```

Copy the verified bundle and recovery record into durable storage accessible to the next session. The bundle needs the base commit in a PACLAND clone. If necessary fetch the base branch first. Fetch the bundled branch into a fresh worktree, confirm the expected HEAD and resume from the last substantive entry. Never overwrite an existing checkout to recover a session.

The timer lives only in the running session. It cannot save after a shutdown, guarantee remote availability or enforce a policy in another checkout that lacks these instructions. A checkpoint is a recovery point. A release requires its own verification.
