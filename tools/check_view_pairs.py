"""Regression checks for the requested city path in a moving view pair."""
import runpy
from pathlib import Path

require_city = runpy.run_path(str(Path(__file__).with_name("view_pairs.py")))["require_city"]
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
print("check_view_pairs: OK")
