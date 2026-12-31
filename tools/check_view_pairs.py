"""Regression checks for the requested city path and graphics config in a moving view pair."""
import contextlib
import io
import json
import runpy
from pathlib import Path

view_pairs = runpy.run_path(str(Path(__file__).with_name("view_pairs.py")))
require_city = view_pairs["require_city"]
compare = view_pairs["compare"]
for city in ("runtime", "prebuilt"):
    for start in (False, True):
        for end in (False, True):
            run = {"start": {"prebuilt": start}, "end": {"prebuilt": end}}
            try:
                require_city(run, city)
                accepted = True
            except ValueError:
                accepted = False
            if accepted != (start == end == (city == "prebuilt")):
                raise SystemExit(f"wrong city verdict for {city} and {run}")


class ViewLog:
    def __init__(self, name, gfx, *, internal="(800, 360)", scale=3, end_gfx=None):
        self.name = name
        start = {
            "prebuilt": False, "request": "behind", "camera": "high", "owner": "player",
            "cap": 0, "held": True, "physics": False, "mask": 0, "events": False,
            "renderer": "mobile", "output": "(2400, 1080)", "style": 0, "choice": 0,
            "tier": "Low", "route": "marszalkowska", "headless": True,
            "internal": internal, "scale": scale,
        }
        if gfx is not None:
            start["gfx"] = gfx
        end = start.copy()
        if end_gfx is not None:
            end["gfx"] = end_gfx
        self.row = {"start": start, "end": end, "other_camera_frames": 0, "moving_s": 1,
                    "distance_m": 40 / 3.6, "physics_ticks": 60, "distribution": {}}
        for key in ("n:traffic active", "n:traffic submitted", "n:traffic beams", "n:traffic bytes",
                    "main_draws", "main_tris", "shadow_draws", "shadow_tris", "gpu"):
            self.row[key] = 0

    def read_text(self, encoding):
        return "view result " + json.dumps(self.row)


def expect_pair(before, after, *, budget=False, error=""):
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            compare([before, after], budget, "runtime")
    except ValueError as exc:
        if error and error in str(exc):
            return
        raise SystemExit(f"{before.name} / {after.name}: {exc}") from exc
    if error:
        raise SystemExit(f"{before.name} / {after.name}: accepted a pair that should fail with {error}")


low = ViewLog("Low", {})
shadows = ViewLog("Low with shadows", {"shadows": True})
expect_pair(low, shadows, error="gfx mismatch")
expect_pair(shadows, low, error="gfx mismatch")
expect_pair(low, ViewLog("changed overrides during run", {}, end_gfx={"shadows": True}), error="gfx mismatch")
expect_pair(ViewLog("legacy", None), ViewLog("legacy candidate", None), error="missing graphics overrides")
expect_pair(shadows, ViewLog("same shadows", {"shadows": True}))
budget_low = ViewLog("Low budget trial", {"budget": 0.16}, internal="(600, 270)", scale=4)
expect_pair(low, budget_low, budget=True)
expect_pair(low, ViewLog("Low budget trial with shadows", {"budget": 0.16, "shadows": True},
                        internal="(600, 270)", scale=4), budget=True, error="gfx mismatch")
expect_pair(low, ViewLog("budget changed during run", {"budget": 0.16}, internal="(600, 270)",
                        scale=4, end_gfx={"budget": 0.17}), budget=True, error="gfx mismatch")
print("check_view_pairs: OK")
