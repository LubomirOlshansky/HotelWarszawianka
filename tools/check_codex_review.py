#!/usr/bin/env python3
"""Verify step `codexreview`: the daily review runner cannot move its checkpoint wrongly.

Usage: python3 -I tools/check_codex_review.py
Covers report_done (the marker must be the report's last line, not quoted prose), read_checkpoint
(blank or unknown sha refused) and write_checkpoint (replaced in one step), and that a checkpoint run
refuses --only (a part left out would be skipped for good) and several --pr options.
"""
import importlib.util
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("codex_review", ROOT / "tools/codex_review.py")
cr = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cr)

fails: list[str] = []


def expect(name: str, cond: bool) -> None:
    if not cond:
        fails.append(name)


expect("complete", cr.report_done("1. S2 thing\n\nREVIEW-DONE: 3 findings\n"))
expect("one finding", cr.report_done("x\nREVIEW-DONE: 1 finding"))
expect("partial", not cr.report_done("Stopped before finishing. The result has no REVIEW-DONE: line."))
expect("quoted", not cr.report_done("REVIEW-DONE: 2 findings\nthen more text"))
expect("empty", not cr.report_done(""))


def exits(fn) -> bool:
    try:
        fn()
    except SystemExit:
        return True
    return False


head = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "cp.txt"
    f.write_text("\n")
    expect("blank refused", exits(lambda: cr.read_checkpoint(f, head)))
    f.write_text("49f5b3f5\n")
    expect("short sha refused", exits(lambda: cr.read_checkpoint(f, head)))
    f.write_text("0" * 40 + "\n")
    expect("unknown sha refused", exits(lambda: cr.read_checkpoint(f, head)))
    cr.write_checkpoint(f, head)
    expect("write then read", f.read_text().strip() == head and cr.read_checkpoint(f, head) == head)
    expect("no temp left", not (pathlib.Path(d) / "cp.txt.tmp").exists())
    f.write_text(head + "\n")
    expect("--only refused", exits(lambda: cr.main([f"--checkpoint={f}", "--only=tools"])))
expect("two --pr refused", exits(lambda: cr.main(["--pr=1", "--pr=2", "--dry-run"])))
# The refusals come from the option check itself, not from a fetch that happened to fail first.
expect("option check: --only with --checkpoint", exits(lambda: cr.check_opts({"checkpoint": ["x"], "only": ["tools"]})))
expect("option check: two --pr", exits(lambda: cr.check_opts({"pr": ["1", "2"]})))
expect("option check: one --pr passes", not exits(lambda: cr.check_opts({"pr": ["1"]})))
# The Android export plugin is a platform path (it sets Play's Vulkan requirements).
expect("export plugin is reviewed", cr.areas_of(["game/addons/nw_android_export/plugin.gd"]) == ["platform"])
if fails:
    print("check_codex_review: FAIL: " + ", ".join(fails))
    sys.exit(1)
print("check_codex_review: OK")
