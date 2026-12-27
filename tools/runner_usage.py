"""How much memory and disk a build job used at its peak (the `release` workflow's measurement).

Usage (on a Linux or macOS runner):
    python3 -I tools/runner_usage.py watch FILE [--every 5]   sample until killed (run it with &)
    python3 -I tools/runner_usage.py report FILE              the peaks, one Markdown line each

A sample is a line "seconds memory_used swap_used disk_used disk_free" in MB. Memory used is what
could not be given to another program: Linux MemTotal - MemAvailable; macOS active + wired +
compressed pages. Disk is the volume of the current folder.
"""
import os
import re
import shutil
import subprocess
import sys
import time

MB = 1024 * 1024


def memory() -> tuple[float, float]:
    """(memory used, swap used) in MB."""
    if sys.platform == "darwin":
        text = subprocess.run(["vm_stat"], capture_output=True, text=True, check=True).stdout
        page = int(re.search(r"page size of (\d+)", text).group(1))
        used = 0
        for name in ("Pages active", "Pages wired down", "Pages occupied by compressor"):
            used += int(re.search(re.escape(name) + r":\s+(\d+)", text).group(1))
        swap = subprocess.run(["sysctl", "-n", "vm.swapusage"], capture_output=True, text=True, check=True).stdout
        return used * page / MB, float(re.search(r"used = ([\d.]+)M", swap).group(1))
    with open("/proc/meminfo", encoding="ascii") as f:
        kb = {line.split(":")[0]: int(line.split()[1]) for line in f}
    return (kb["MemTotal"] - kb["MemAvailable"]) / 1024, (kb["SwapTotal"] - kb["SwapFree"]) / 1024


def watch(path: str, every: float) -> None:
    start = time.time()
    with open(path, "a", encoding="ascii") as f:
        while True:
            mem, swap = memory()
            disk = shutil.disk_usage(".")
            f.write("%d %d %d %d %d\n" % (time.time() - start, mem, swap, disk.used / MB, disk.free / MB))
            f.flush()
            time.sleep(every)


def report(path: str) -> int:
    with open(path, encoding="ascii") as f:
        rows = [[int(v) for v in line.split()] for line in f if len(line.split()) == 5]
    if not rows:
        print("no samples in " + path)
        return 1
    first = rows[0]
    print("- memory: %d MB at the start, %d MB at the peak" % (first[1], max(r[1] for r in rows)))
    print("- swap: %d MB at the peak" % max(r[2] for r in rows))
    print("- disk: %d MB more than at the start at the peak, never less than %d MB free (%d MB free at the start)"
          % (max(r[3] for r in rows) - first[3], min(r[4] for r in rows), first[4]))
    print("- watched for %d min %d s, %d CPUs" % (rows[-1][0] // 60, rows[-1][0] % 60, os.cpu_count()))
    return 0


def main() -> int:
    a = sys.argv[1:]
    if len(a) >= 2 and a[0] == "watch":
        watch(a[1], float(a[a.index("--every") + 1]) if "--every" in a else 5.0)
        return 0
    if len(a) == 2 and a[0] == "report":
        return report(a[1])
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
