"""Exercise the archive policy with synthetic counters and no device access."""

from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

spec = spec_from_file_location("archive", Path(__file__).resolve().parents[1] / "scripts/archive-standby.py")
archive = module_from_spec(spec)
spec.loader.exec_module(archive)


class TestArchive(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.disk = self.root / "class/block/sda"
        self.part = self.disk / "sda1"
        for directory in (self.disk / "holders", self.part / "holders", self.disk / "queue"):
            directory.mkdir(parents=True)
        for path, value in {
            "queue/rotational": "1", "diskseq": "8", "dev": "8:0",
            "sda1/partition": "1", "sda1/dev": "8:1",
            "stat": "10 0 1 1 0 0 0 0 0 0 0",
        }.items():
            (self.disk / path).write_text(value)
        self.mounts = self.root / "mountinfo"
        self.mounts.touch()
        self.read = archive.snapshot

    def snapshot(self):
        return self.read(self.disk, self.root, self.mounts)

    def test_in_use(self):
        self.assertIsNotNone(self.snapshot())
        self.mounts.write_text("22 1 8:1 / /media/data rw - ext4 /dev/sda1 rw\n")
        self.assertIsNone(self.snapshot())
        self.mounts.write_text("")
        holder = self.part / "holders/dm-1"
        holder.touch()
        self.assertIsNone(self.snapshot())
        holder.unlink()
        btrfs = self.root / "fs/btrfs/test/devices/sda1"
        btrfs.mkdir(parents=True)
        self.assertIsNone(self.snapshot())
        btrfs.rmdir()
        (self.disk / "stat").write_text("10 0 1 1 0 0 0 0 1 0 0")
        self.assertIsNone(self.snapshot())

    def test_idle(self):
        with patch.object(archive, "snapshot", side_effect=lambda _: self.snapshot()), \
             patch.object(archive, "standby", return_value=True) as standby:
            def tick(now, state=None):
                return archive.tick(self.disk, state, now, "unused")

            state = tick(0)
            state = tick(899, state)
            (self.disk / "stat").write_text("11 0 1 1 0 0 0 0 0 0 0")
            state = tick(900, state)
            self.mounts.write_text("22 1 8:1 / /media/data rw - ext4 /dev/sda1 rw\n")
            state = tick(1800, state)
            self.assertIsNone(state)
            self.mounts.write_text("")
            state = tick(1900, state)
            state = tick(2799, state)
            standby.assert_not_called()
            state = tick(2800, state)
            state = tick(3800, state)
            standby.assert_called_once()
            (self.disk / "diskseq").write_text("9")
            state = tick(4000, state)
            tick(4900, state)
            self.assertEqual(standby.call_count, 2)

    def test_last_moment_change(self):
        with patch.object(archive.os, "open", return_value=42), \
             patch.object(archive.os, "close") as close, \
             patch.object(archive.os, "fstat", return_value=self.disk.stat()), \
             patch.object(archive.stat, "S_ISBLK", return_value=True), \
             patch.object(archive, "snapshot", return_value=None), \
             patch.object(archive.subprocess, "run") as run:
            self.assertFalse(archive.standby(self.disk, self.snapshot(), "unused"))
            run.assert_not_called()
            close.assert_called_once_with(42)


if __name__ == "__main__":
    unittest.main()
