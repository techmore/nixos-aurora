"""Offline smoke test for the installer-generated flake. No root or disk access."""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
builder = (root / "scripts/build-image").read_text()
body = builder.split('python3 - "$target/etc/nixos"')[1].split("\n", 1)[1].split("\nPY\n")[0]
revision = "a" * 40
for profile in ("kde", "gnome", "minimal"):
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        layout = folder / "layout.json"
        layout.write_text(json.dumps({profile: {}}))
        channel = "pinned" if profile == "kde" else "testing"
        owner = "techmore" if profile == "kde" else "aurora-silicon"
        subprocess.run([sys.executable, "-", tmp, revision, profile, str(layout), channel],
                       input=body, text=True, check=True)
        flake = folder / "flake.nix"
        assert f'github:{owner}/nixos-aurora/{revision}' in flake.read_text()
        assert ("aurora.nixosModules.techmore" in flake.read_text()) == (profile == "kde")
        locked = dict(type="github", owner=owner, repo="nixos-aurora", rev=revision)
        lock = folder / "flake.lock"
        def check_lock():
            lock.write_text(json.dumps({"root": "root", "nodes": {
                "root": {"inputs": {"aurora": "aurora"}}, "aurora": {"locked": locked}}}))
            return subprocess.run([sys.executable, str(root / "scripts/follow-channel.py"),
                                   tmp, revision, channel], capture_output=True)
        assert check_lock().returncode == 0
        assert (revision if profile == "kde" else "channel-testing") in flake.read_text()
        locked["owner"] = "wrong-owner"
        assert check_lock().returncode != 0
        print(profile, "OK")
