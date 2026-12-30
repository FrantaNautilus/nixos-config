"""Monitor whole-drive kernel counters without probing the disk surface."""

import os
from pathlib import Path
import stat
import subprocess
import sys
import time

IDLE_SECONDS = 600


def snapshot(device, sysfs=Path("/sys"), mountinfo=Path("/proc/self/mountinfo")):
    path = device.resolve(strict=True)
    disk = sysfs / "class/block" / path.name
    if (disk / "partition").exists() or (disk / "queue/rotational").read_text().strip() != "1":
        return None
    nodes = [disk] + [p.parent for p in disk.glob("*/partition")]
    if any(any((p / "holders").iterdir()) for p in nodes):
        return None
    ids = {(p / "dev").read_text().strip() for p in nodes}
    with mountinfo.open() as mounts:
        if any(line.split()[2] in ids for line in mounts):
            return None
    # Btrfs mounts can have anonymous device numbers in mountinfo.
    names = {node.name for node in nodes}
    if any(p.name in names for p in (sysfs / "fs/btrfs").glob("*/devices/*")):
        return None
    counters = (disk / "stat").read_text().split()
    if int(counters[8]):  # I/O in flight
        return None
    return (path, (disk / "diskseq").read_text(), counters)


def standby(device, expected, hdparm):
    # A kernel claim also covers mounts in other namespaces and races
    # with a new mount between the final check and the standby request.
    fd = os.open(device, os.O_RDONLY | os.O_NONBLOCK | os.O_EXCL)
    try:
        info = os.fstat(fd)
        if not stat.S_ISBLK(info.st_mode) or info.st_rdev != device.stat().st_rdev:
            return False
        if snapshot(device) != expected:
            return False
        subprocess.run([hdparm, "-y", f"/proc/self/fd/{fd}"], pass_fds=(fd,),
                       check=True, timeout=30)
        return True
    finally:
        os.close(fd)


def tick(device, previous, now, hdparm):
    current = snapshot(device)
    if current is None:
        return None
    if previous is None or previous[0] != current:
        return current, now
    since = previous[1]
    if since is not None and now - since >= IDLE_SECONDS:
        return (current, None) if standby(device, current, hdparm) else None
    return previous


def main(hdparm, *wwns):
    states = {Path("/dev/disk/by-id") / ("wwn-" + wwn): None for wwn in wwns}
    while True:
        for device in states:
            try:
                states[device] = tick(device, states[device], time.monotonic(), hdparm)
            except FileNotFoundError:
                states[device] = None
            except (OSError, subprocess.SubprocessError) as error:
                print(f"{device.name}: {error}", file=sys.stderr)
                states[device] = None
        time.sleep(30)


if __name__ == "__main__":
    main(*sys.argv[1:])
