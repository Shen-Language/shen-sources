"""Exercise maintainer targets against disposable Git repositories."""
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile


def git(repo, *args):
    subprocess.run(["git", "-C", repo, "-c", "user.name=Test",
                    "-c", "user.email=test@example.org", "-c", "commit.gpgSign=false",
                    "-c", "core.autocrlf=false", *args], check=True)


def snapshot(repo):
    if not (repo / ".git").exists():
        git(repo, "init", "-q")
    git(repo, "add", "--no-warn-embedded-repo", "--", ".")
    git(repo, "commit", "-qm", "Fixture")


def files(directory):
    return {p.name: p.read_bytes() for p in directory.iterdir()}


def make(target, *args, error=None):
    result = subprocess.run([sys.argv[1], target, "Compose=" + composer, *args],
                            cwd=root, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if error is None:
        if result.returncode:
            raise RuntimeError(result.stdout)
    elif not result.returncode or error not in result.stdout:
        raise RuntimeError(f"{target} should fail with {error!r}\n{result.stdout}")


composer = shutil.which(sys.argv[2])
if not composer:
    raise SystemExit("Cannot find " + sys.argv[2])
composer = str(Path(composer).resolve())

with tempfile.TemporaryDirectory(prefix="shen-composition-") as tmp:
    root = Path(tmp)
    upstream = root / "pristine"
    sources = root / "sources"
    for name in (".gitmodules", "Makefile", "compose.shen"):
        shutil.copyfile(name, root / name)
    for name in ("modifications", "sources", "pristine/Sources"):
        shutil.copytree(name, root / name)
    snapshot(upstream)
    snapshot(root)

    baseline = files(sources)
    make("verify-sources")
    make("preview-sources", "OUTPUT=preview")
    assert files(root / "preview") == baseline
    for _ in range(2):
        make("update-sources")
        assert files(sources) == baseline

    core = sources / "core.shen"
    core.write_bytes(b"local edit\n")
    make("verify-sources", error="out of date")
    make("update-sources", error="Refusing to overwrite")
    assert core.read_bytes() == b"local edit\n"
    core.write_bytes(baseline[core.name])

    extra = sources / "stale.shen"
    extra.write_bytes(b"stale\n")
    make("verify-sources", error="unexpected outputs")
    extra.unlink()

    # A dirty submodule, then a clean checkout at the wrong commit.
    added = upstream / "Sources/extra.shen"
    added.write_bytes(b"extra\n")
    make("update-sources", error="check-pristine")
    snapshot(upstream)
    make("verify-sources", error="check-pristine")
    git(root, "add", "pristine")
    make("verify-sources", error="unlisted inputs")
    added.unlink()
    original = upstream / "Sources/core.shen"
    original.unlink()
    snapshot(upstream)
    git(root, "add", "pristine")
    make("verify-sources", error="cannot open")

    # A committed symlink passes the dirty-tree guard. Never write through it.
    if os.name != "nt":
        shutil.copyfile("pristine/Sources/core.shen", original)
        snapshot(upstream)
        outside = root / "outside"
        outside.write_bytes(b"untouched\n")
        core.unlink()
        core.symlink_to("../outside")
        snapshot(root)
        make("update-sources", error="Unexpected symlink")
        assert outside.read_bytes() == b"untouched\n"

print("Kernel composition tests passed.")
