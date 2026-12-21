"""Exercise the recovery tool with disposable real Git repositories and a virtual timer."""
import importlib.util
from pathlib import Path
import subprocess
from types import SimpleNamespace

import pytest


ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("checkpoint", ROOT / "research/yang-mills/checkpoint.py")
cp = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(cp)


def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


@pytest.fixture
def repo(tmp_path, monkeypatch):
    work = tmp_path / "work"
    work.mkdir()
    monkeypatch.chdir(work)
    git("init", "-q", "-b", "review/test")
    git("config", "user.name", "test")
    git("config", "user.email", "test@example.invalid")
    log = Path(cp.LOG)
    log.parent.mkdir(parents=True)
    log.write_text("# Session\n")
    Path("paper.md").write_text("initial")
    Path("other.md").write_text("unrelated")
    git("add", "--", cp.LOG, "paper.md", "other.md")
    git("commit", "-qm", "base")
    return SimpleNamespace(command="save", file=["paper.md"], done="tracked progress", finding="conditional",
                           checks="not checked", open="bound", next="test the matrix", push=False)


def test_commit_only_selected_files_and_keep_staged_work(repo):
    Path("other.md").write_text("staged work")
    git("add", "other.md")
    Path("paper.md").write_text("review")
    Path("lemma.lean").write_text("-- draft")
    repo.file.append("lemma.lean")
    parent = git("rev-parse", "HEAD")
    cp.snapshot(repo, cp.branch())
    assert git("show", "HEAD:other.md") == "unrelated"
    assert git("diff", "--cached", "--name-only") == "other.md"
    assert git("show", "HEAD:paper.md") == "review"
    assert git("show", "HEAD:lemma.lean") == "-- draft"
    assert all(value in Path(cp.LOG).read_text() for value in [parent, repo.finding, repo.next, repo.open])


def test_protect_branch_staging_and_file_boundaries(repo):
    git("switch", "-qc", "another")
    with pytest.raises(RuntimeError, match="Branch changed"):
        cp.snapshot(repo, "review/test")
    Path("paper.md").write_text("private staged version")
    git("add", "paper.md")
    with pytest.raises(RuntimeError, match="staged"):
        cp.snapshot(repo, "another")
    Path("link.md").symlink_to("paper.md")
    for name in ["../paper.md", ".", "link.md", ".git/config", "missing.lean", "*.md", "/tmp/a.md"]:
        with pytest.raises(RuntimeError):
            cp.paths([name])
    git("branch", "-m", "main")
    with pytest.raises(RuntimeError, match="dedicated"):
        cp.branch()


def test_remote_failure_leaves_a_commit_and_valid_remote_is_verified(repo, tmp_path, capsys):
    repo.push = True
    with pytest.raises(SystemExit) as error:
        cp.snapshot(repo, cp.branch())
    assert error.value.code == 3
    assert "REMOTE UNCONFIRMED" in capsys.readouterr().err
    assert git("rev-list", "--count", "HEAD") == "2"
    bare = str(tmp_path / "remote.git")
    git("init", "-q", "--bare", bare)
    git("remote", "add", "origin", bare)
    cp.snapshot(repo, cp.branch())
    assert git("ls-remote", "origin", "refs/heads/review/test").split()[0] == git("rev-parse", "HEAD")
    assert "REMOTE VERIFIED" in capsys.readouterr().out


def test_timed_copy_commits_and_overdue_detection(repo, monkeypatch):
    repo.command = "watch"
    Path("paper.md").write_text("unfinished")
    sleeps = []
    clock = [0]
    def advance(seconds):
        if sleeps:
            raise KeyboardInterrupt
        sleeps.append(seconds)
        clock[0] += seconds
    # Isolate the simulated timer. subprocess.wait also uses time.sleep
    # on slow Git calls, which must not consume the next virtual tick.
    monkeypatch.setattr(cp, "time", SimpleNamespace(
        monotonic=lambda: clock[0], sleep=advance, time=cp.time.time))
    with pytest.raises(KeyboardInterrupt):
        cp.watch(repo, cp.branch())
    assert sleeps == [300]
    assert git("show", "HEAD:paper.md") == "unfinished"
    assert "Timed recovery copy" in Path(cp.LOG).read_text()
    stamp = int(git("log", "-1", "--format=%ct"))
    monkeypatch.setattr(cp.sys, "argv", ["checkpoint.py", "status"])
    monkeypatch.setattr(cp.time, "time", lambda: stamp + 599)
    assert cp.main() == 0
    monkeypatch.setattr(cp.time, "time", lambda: stamp + 600)
    assert cp.main() == 2
