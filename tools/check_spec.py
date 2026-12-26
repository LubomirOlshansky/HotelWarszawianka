#!/usr/bin/env python3 -I
"""Check that a landmark spec is complete before a build starts (LANDMARKS 0.4).

Usage:
  python3 -I tools/check_spec.py                 # every docs/landmarks/specs/*.md but README.md
  python3 -I tools/check_spec.py FILE.md ...     # just those files
  python3 -I tools/check_spec.py --selftest      # the checker's own tests
  python3 -I tools/check_spec.py --changed=origin/main   # also: no changed spec may stay on a legacy list

A spec follows the model-from-photos skill, section 2: nine sections as `## ` or `### `
headings (Identity, Massing, Facade, Roof, Colour and material, Ground, Night and hours, Detail
level and budget, Parts table; an older spec's "Ground and night" heading still counts as
Ground). A spec passes when:
  S1 every section is present, in any order, with real content (not empty, not TODO/TBD/?/...);
  S2 the detail level is L1, L2 or L3, and a triangle budget (a number) is stated;
  S3 the parts table has the columns id, shape, size, position, material, feature, at least
     one row, every cell filled, unique ids;
  S4 the budget is within the skill's range for the level (L1 <= 1500, L2 <= 3000, L3 <= 8000)
     unless the spec names an exception with the word "exception";
  S5 the shape was checked against the 3D view, volume by volume (F, 2026-11-28: Gdański Business
     Center kept an old simplified tower and dressed a neighbour's house as its own). The Massing
     section holds a line `3D check: FILE YYYY-MM-DD` naming the top view that was read
     (refs/SLUG/3dtiles/SLUG_top.png, refs/SLUG/3dtiles/ (top view), or ortho.jpg with
     the words "no 3D view" and why), and a
     volumes table with the columns volume, map, 3D view, verdict: one row for every mapped part
     and every volume the 3D view shows in the site's zone (tools/massing_parts.py prints the map
     side), each verdict starting with match, fixed, differs (with the reason) or not ours (a
     neighbour's building inside the zone, with what dresses it). Specs written before the rule
     are listed in tools/spec_massing_legacy.txt; a rebuild or refit takes its spec off the list
     in the same change, and `--changed=REF` fails for a listed spec that differs from REF.
  S6 the night is designed, not left to chance (night build plan, 2026-11-29: at night only Złota 44
     and the Palace read as themselves). A section whose heading has "night" (and not "ground")
     holds, as lines that start with these words:
       `Night check: FILE YYYY-MM-DD` naming the night photo that was read, or
       `Night check: no night photo (WHY), family default` (not allowed for an L3 site);
       `Family:` one or two of the families in FAMILIES;
       `Profile:` one of PROFILES (`skin` for a tower drawn by a shader skin);
       a light elements table with the columns element, where, colour, hours, kit (kit call),
       one row per element from ELEMENTS, every cell filled, or one single row `none` whose last
       cell gives the reason;
       `By day and in rain:` what the low sun lights or mirrors and what the wet street reflects.
     Sub-headings inside it are allowed but must not contain "budget" or "parts". Specs written
     before the rule are listed in tools/spec_night_legacy.txt, which only shrinks; `--changed=REF`
     fails for a listed spec that differs from REF (a spec that is touched takes its Night section).
  S7 every side is seen in a photo before it is built (F, 2026-12-06: Teatr Wielki's Plac
     Piłsudskiego side was built as a plain wall; the brief described it from memory and the 3D
     Tiles blur the giant columns into a flat wall, so nothing caught it). The Facade section holds
     a sides table with the columns side, faces, view, photo, hero, shows: one row for every side
     a street, square or park sees; view is the turntable/closeups yaw that looks at it (a multiple
     of 45); photo names street-level photos as files, a refs street pack plus a Mapillary ID,
     or a link to a published photo file (a 3D Tiles render does not qualify),
     or `none (WHY)` for a side that is not a hero; hero is yes or no and at least one side is a
     hero (the sides the reel camera or a busy road sees, which take the detail budget); shows is
     what the photo shows on that side (orders, column groups, bays, openings). Specs written
     before the rule are listed in tools/spec_sides_legacy.txt, which only shrinks; `--changed=REF`
     fails for a listed spec that differs from REF.
An invented building (INVENTED below: one with no real counterpart anywhere, on an empty plot) has no
photo to read. For those names only, S5 is off, and S6 and S7 take "no night photo (WHY)" at L3 and
`none (WHY)` on a hero side; the Night section and the sides table are still written in full. A name joins
INVENTED only by F's ask for an invented place, never for a real building whose photos are hard to find.
Exit 0 and `check_spec: OK` when all pass, else 1 with one line per finding.
Standard library only.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPEC_DIR = ROOT / "docs" / "landmarks" / "specs"

SECTIONS = [
	("identity", r"identity"),
	("massing", r"massing"),
	("facade", r"facade"),
	("roof", r"roof"),
	("colour", r"colou?r"),
	("ground", r"ground"),
	("night", r"night"),
	("detail", r"detail level|budget"),
	("parts", r"parts? table|parts"),
]
COLUMNS = [
	("id", r"id|part"),
	("shape", r"shape"),
	("size", r"size"),
	("position", r"position|pos"),
	("material", r"material|mat"),
	("feature", r"feature|serves|identity"),
]
# Buildings with no real counterpart (see the docstring).
INVENTED = {
	"warsztat_mirka.md",  # F, 2026-11-24: Mirek's tuning workshop on an empty plot on Grzybowska
}
LEGACY = ROOT / "tools" / "spec_massing_legacy.txt"
VOLUME_COLUMNS = [
	("volume", r"volume"),
	("map", r"map"),
	("3d", r"3d"),
	("verdict", r"verdict"),
]
NIGHT_LEGACY = ROOT / "tools" / "spec_night_legacy.txt"
SIDES_LEGACY = ROOT / "tools" / "spec_sides_legacy.txt"
SIDE_COLUMNS = [
	("side", r"side"),
	("faces", r"faces|street"),
	("view", r"view|yaw"),
	("photo", r"photos?"),
	("hero", r"hero"),
	("shows", r"shows|seen"),
]
PHOTO = re.compile(r"refs/[^\s|]+\.(?:jpe?g|png|webp)\b", re.I)
MAPILLARY_PHOTO = re.compile(r"(refs/[\w/-]+/street/)\s+\(Mapillary (\d+)\)")
PUBLISHED_PHOTO = re.compile(r"\[street photo[^\]]*\]\(https://[^\s)]+\.(?:jpe?g|png|webp)(?:\?[^\s)]*)?\)", re.I)
FAMILIES = ["office tower", "edge and crown", "floodlit stone", "residential grid",
	"neon and letters", "screens and shop glass", "bridge and river"]
PROFILES = ["flats_warm", "panel_estate", "office_rows", "hotel_grid", "public_dark",
	"retail_podium", "glass_lantern", "industrial", "skin", "palace_warm", "office_late"]
ELEMENTS = ["crown", "edges", "flood", "letters", "lobby", "aviation", "screen", "stairwells"]
LIGHT_COLUMNS = [
	("element", r"element"),
	("where", r"where|place|position"),
	("colour", r"colou?r"),
	("hours", r"hours?|when"),
	("kit", r"kit"),
]
VERDICT = re.compile(r"^(match|fixed|differs|not ours)\b", re.I)
LEVEL_MAX = {"L1": 1500, "L2": 3000, "L3": 8000}
OPEN = re.compile(r"^(todo|tbd|\?+|\.{2,}|…|-|n/?a|xxx|fixme)$", re.I)


def split_sections(text):
	"""Return {key: body} for the first heading matching each required section.

	A section ends at the next heading, except Night and hours, which runs to the next heading
	of its own level or higher (it may have sub-headings). "Ground and night" (the heading before
	S6) is Ground; a heading with "night" and no "ground" is Night."""
	heads = [(m.start(), m.end(), len(m.group(1)), m.group(2).strip().lower())
		for m in re.finditer(r"^(#{2,4})\s+(.+?)\s*$", text, re.M)]
	found = {}
	inside_night = -1
	for i, (_, end, level, title) in enumerate(heads):
		if inside_night >= 0:
			if level > inside_night:
				continue
			inside_night = -1
		stop = heads[i + 1][0] if i + 1 < len(heads) else len(text)
		name = re.sub(r"^\d+[.)]?\s*", "", title)
		for key, pat in SECTIONS:
			if key in found or not re.search(pat, name):
				continue
			if key == "night" and re.search(r"ground", name):
				continue
			if key == "night":
				j = i + 1
				while j < len(heads) and heads[j][2] > level:
					j += 1
				stop = heads[j][0] if j < len(heads) else len(text)
				inside_night = level
			found[key] = text[end:stop].strip()
			break
	return found


def is_open(s):
	s = s.strip().strip("*_`")
	return s == "" or bool(OPEN.match(s))


def parse_table(body):
	rows = [[c.strip() for c in ln.strip().strip("|").split("|")]
		for ln in body.splitlines() if ln.strip().startswith("|")]
	rows = [r for r in rows if not all(re.fullmatch(r":?-{2,}:?", c) for c in r if c)]
	return rows


def tables(body):
	"""The markdown tables of a section, each as parse_table rows."""
	out, block = [], []
	for ln in body.splitlines() + [""]:
		if ln.strip().startswith("|"):
			block.append(ln)
		elif block:
			out.append(parse_table("\n".join(block)))
			block = []
	return out


def check_massing(body):
	"""S5: the 3D check line and the volumes table of the Massing section."""
	errs = []
	line = re.search(r"3D check:\s*(.+)", body)
	if not line:
		errs.append("S5 massing has no `3D check: FILE YYYY-MM-DD` line (the top view that was read)")
	else:
		txt = line.group(1)
		if not re.search(r"20\d\d-\d\d-\d\d", txt):
			errs.append("S5 the 3D check line has no date (YYYY-MM-DD)")
		if not (re.search(r"_top\.png|refs/[\w/-]+/3dtiles/\s+\(top view\)", txt)
				or (re.search(r"ortho", txt) and re.search(r"no 3D view", txt, re.I))):
			errs.append("S5 the 3D check line names no top view (a Tiles top view or an orthophoto with a reason)")
	found = None
	for rows in tables(body):
		hdr = [c.lower() for c in rows[0]] if rows else []
		idx = {}
		for name, pat in VOLUME_COLUMNS:
			for j, h in enumerate(hdr):
				if re.match(pat, h) and j not in idx.values():
					idx[name] = j
					break
		if len(idx) == len(VOLUME_COLUMNS):
			found = (rows[1:], idx)
			break
	if found is None:
		errs.append("S5 massing has no volumes table (columns: volume, map, 3D view, verdict)")
		return errs
	body_rows, idx = found
	if not body_rows:
		errs.append("S5 volumes table has no rows")
	for r in body_rows:
		for name, j in idx.items():
			if j >= len(r) or is_open(r[j]):
				errs.append(f"S5 volume '{r[0] if r else '?'}' column {name} is empty or open")
		j = idx["verdict"]
		if j < len(r) and not is_open(r[j]):
			v = r[j].strip("*_` ")
			if not VERDICT.match(v):
				errs.append(f"S5 volume '{r[0]}' verdict must start with match, fixed, differs or not ours")
			elif re.match(r"(differs|not ours)\b", v, re.I) and len(v) < 20:
				errs.append(f"S5 volume '{r[0]}' verdict '{v}' needs its reason")
	return errs


def find_table(body, columns):
	"""The first table of body whose header has every column; (rows, {name: index}) or None."""
	for rows in tables(body):
		hdr = [c.lower().strip("*_` ") for c in rows[0]] if rows else []
		idx = {}
		for name, pat in columns:
			for j, h in enumerate(hdr):
				if re.match(pat, h) and j not in idx.values():
					idx[name] = j
					break
		if len(idx) == len(columns):
			return rows[1:], idx
	return None


def line_after(body, label):
	"""The text after `label:` at the start of a line (bold or list markers allowed), or None."""
	m = re.search(r"^[\s>*_`-]*%s[*_`]*\s*:[*_`]*\s*(.*)$" % label, body, re.I | re.M)
	return m.group(1).strip() if m else None


def check_night(body, level, invented=False):
	"""S6: the Night and hours section."""
	errs = []
	for m in re.finditer(r"^#{2,4}\s+(.+)$", body, re.M):
		if re.search(r"budget|parts", m.group(1), re.I):
			errs.append(f"S6 a sub-heading of the night section has 'budget' or 'parts': {m.group(1).strip()}")
	nc = line_after(body, "night check")
	if nc is None:
		errs.append("S6 night section has no `Night check:` line (the night photo read, or \"no night photo (why)\")")
	elif re.search(r"no night photo", nc, re.I):
		why = re.search(r"\(([^)]{8,})\)", nc)
		if not why:
			errs.append("S6 `Night check: no night photo` needs its reason in brackets")
		if level == "3" and not invented:
			errs.append("S6 an L3 site needs a real night photo, not \"no night photo\"")
	else:
		if not re.search(r"20\d\d-\d\d-\d\d", nc):
			errs.append("S6 the night check line has no date (YYYY-MM-DD)")
		if not re.search(r"\S+\.(jpe?g|png|webp|heic)\b|refs/\S+", nc, re.I):
			errs.append("S6 the night check line names no photo file (refs/SLUG/... .jpg)")
	fam = line_after(body, "family")
	if fam is None:
		errs.append("S6 night section has no `Family:` line")
	else:
		names = [f.strip(" .*_`").lower() for f in re.split(r",|;|\+|/", fam) if f.strip(" .*_`")]
		known = [f for f in names if f in FAMILIES]
		if not known or len(known) != len(names) or len(known) > 2:
			errs.append(f"S6 `Family:` must be one or two of: {', '.join(FAMILIES)} (got '{fam}')")
	prof = line_after(body, "profile")
	if prof is None:
		errs.append("S6 night section has no `Profile:` line")
	else:
		p = re.split(r"[\s,(]", prof.strip("*_` "), maxsplit=1)[0].strip("*_`").lower()
		if p not in PROFILES:
			errs.append(f"S6 `Profile:` must start with one of: {', '.join(PROFILES)} (got '{prof}')")
	found = find_table(body, LIGHT_COLUMNS)
	if found is None:
		errs.append("S6 night section has no light elements table (columns: element, where, colour, hours, kit call)")
	else:
		rows, idx = found
		if not rows:
			errs.append("S6 light elements table has no rows")
		names = [r[idx["element"]].strip("*_` ").lower() if idx["element"] < len(r) else "" for r in rows]
		if "none" in names:
			if len(rows) > 1:
				errs.append("S6 a `none` row must be the light elements table's only row")
			r = rows[names.index("none")]
			if len(r[-1].strip("*_` -")) < 8:
				errs.append("S6 the `none` row needs its reason in the last cell")
		else:
			for r, n in zip(rows, names):
				if n not in ELEMENTS:
					errs.append(f"S6 light element '{n}' is not one of: {', '.join(ELEMENTS)}, none")
				for name, j in idx.items():
					if j >= len(r) or is_open(r[j]):
						errs.append(f"S6 light element '{n}' column {name} is empty or open")
	day = line_after(body, "by day and in rain")
	if day is None:
		errs.append("S6 night section has no `By day and in rain:` line (the low sun and the wet street)")
	elif len(day) < 20 or is_open(day):
		errs.append("S6 `By day and in rain:` is empty or too short")
	return errs


def local_photos(text):
	"""Resolve literal photo paths and Mapillary IDs in a street pack."""
	return PHOTO.findall(text) + [f"{folder}map_{image_id}.jpg" for folder, image_id in MAPILLARY_PHOTO.findall(text)]


def check_sides(body, invented=False):
	"""S7: the sides table of the Facade section."""
	errs = []
	rows = find_table(body, SIDE_COLUMNS)
	if rows is None:
		return ["S7 facade has no sides table (columns: side, faces, view, photo, hero, shows)"]
	body_rows, idx = rows
	if not body_rows:
		return ["S7 sides table has no rows"]
	heroes = 0
	for r in body_rows:
		name = r[0] if r else "?"
		cell = {k: (r[j].strip() if j < len(r) else "") for k, j in idx.items()}
		for k, v in cell.items():
			if is_open(v):
				errs.append(f"S7 side '{name}' column {k} is empty or open")
		if not re.fullmatch(r"\d{1,3}", cell["view"]) or int(cell["view"]) % 45 or int(cell["view"]) >= 360:
			errs.append(f"S7 side '{name}' view must be a yaw 0..315 in steps of 45 (got '{cell['view']}')")
		hero = cell["hero"].lower()
		if hero not in ("yes", "no"):
			errs.append(f"S7 side '{name}' hero must be yes or no (got '{cell['hero']}')")
		heroes += hero == "yes"
		photo = cell["photo"]
		if re.match(r"none\b", photo, re.I):
			if hero == "yes" and not invented:
				errs.append(f"S7 hero side '{name}' needs a street-level photo, not none")
			elif not re.search(r"\(.{4,}\)", photo):
				errs.append(f"S7 side '{name}' `none` needs its reason in brackets")
		else:
			files = local_photos(photo)
			if not files and not PUBLISHED_PHOTO.search(photo):
				errs.append(f"S7 side '{name}' photo names no file under refs/ (.jpg, .png, .webp)")
			elif files and all("3dtiles" in f for f in files):
				errs.append(f"S7 side '{name}' photo is a 3D Tiles render: it blurs columns and bays, use a street-level photo")
		if not is_open(cell["shows"]) and len(cell["shows"]) < 12:
			errs.append(f"S7 side '{name}' shows is too short: say what the photo shows on that side")
	if not heroes:
		errs.append("S7 no hero side: name the sides the reel camera or a busy road sees")
	return errs


def legacy(path=LEGACY):
	if not path.is_file():
		return set()
	return {ln.strip() for ln in path.read_text(encoding="utf-8").splitlines() if ln.strip() and not ln.startswith("#")}


def check(text, massing=True, night=True, sides=True, invented=False):
	errs = []
	secs = split_sections(text)
	if sides and "facade" in secs:
		errs += check_sides(secs["facade"], invented)
	if massing and not invented and "massing" in secs:
		errs += check_massing(secs["massing"])
	lvl_m = re.search(r"\bL([123])\b", secs.get("detail", ""))
	if night and "night" in secs:
		errs += check_night(secs["night"], lvl_m.group(1) if lvl_m else "", invented)
	for key, _ in SECTIONS:
		if key == "night" and not night:
			continue
		if key not in secs:
			errs.append(f"S1 section missing: {key}")
		elif is_open(re.sub(r"\s+", " ", secs[key])) or len(secs[key]) < 20:
			errs.append(f"S1 section empty or open: {key}")
		elif re.search(r"\b(TODO|TBD|FIXME)\b|\?\?", secs[key]):
			errs.append(f"S1 section has an open value (TODO/TBD/??): {key}")
	d = secs.get("detail", "")
	lvl = re.search(r"\bL([123])\b", d)
	bud = re.search(r"(?:budget|triangles?|tris)[^0-9\n]{0,40}?(~?\s*[\d][\d,._ ]*\d|\d)", d, re.I)
	if not lvl:
		errs.append("S2 detail level (L1, L2 or L3) not stated")
	if not bud:
		errs.append("S2 triangle budget (a number) not stated")
	if lvl and bud:
		n = int(re.sub(r"[^\d]", "", bud.group(1)))
		cap = LEVEL_MAX["L" + lvl.group(1)]
		if n > cap and "exception" not in d.lower():
			errs.append(f"S4 budget {n} over L{lvl.group(1)} limit {cap} with no named exception")
	if "parts" in secs:
		rows = parse_table(secs["parts"])
		if not rows:
			errs.append("S3 parts table missing")
		else:
			hdr = [c.lower() for c in rows[0]]
			idx = {}
			for name, pat in COLUMNS:
				for j, h in enumerate(hdr):
					if re.fullmatch(r"(%s)\b.*" % pat, h) and j not in idx.values():
						idx[name] = j
						break
				else:
					errs.append(f"S3 parts table column missing: {name}")
			body = rows[1:]
			if not body:
				errs.append("S3 parts table has no rows")
			ids = []
			for r in body:
				for name, j in idx.items():
					if j >= len(r) or is_open(r[j]):
						errs.append(f"S3 row '{r[0] if r else '?'}' column {name} is empty or open")
				if r:
					ids.append(r[0])
			for i in sorted({i for i in ids if ids.count(i) > 1}):
				errs.append(f"S3 duplicate part id: {i}")
	return errs


GOOD = """# Spec
## 1. Identity
The stepped tiers, the spire, the corner pinnacles and the attic parapets.
## 2. Massing
Footprint 120 x 100 m from the OSM outline, 42 m tall, setbacks at 30 m.

3D check: refs/palace/3dtiles/palace_top.png 2026-11-28, with the eight orbit views.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main block | 120 x 100 m, h 42 | a stepped block, about 11 storeys | match |
| east wing | not mapped | a 3-storey wing on the east side | fixed: added as its own prism, 12 m |
## 3. Facade, base to top
Base arcade of 9 bays, middle 11 storeys, top cornice and attic parapet.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Plac Defilad | 0 | refs/palace/photos/south_1.jpg | yes | the 9-bay arcade, 11 storeys, the attic parapet |
| east | Marszałkowska | 90 | refs/palace/photos/east_2.jpg, refs/palace/photos/east_3.jpg | yes | a 3-storey wing in front of the tower, 14 bays |
| north | the service yard | 180 | none (no public view: a closed yard), wall rhythm from the 3D top | no | plain service wall, loading doors |
## 4. Roof
Flat with a central spire, 4 pinnacles counted from ortho.jpg.
## 5. Colour and material
Warm sand stone mapped to the art bible palette, code M_STONE.
## 6. Ground
Forecourt steps, a low granite plinth round the whole block.
## 7. Night and hours
Night check: refs/palace/night/palace_night_1.jpg 2026-11-29, from the east at about 21:00.
Family: floodlit stone, edge and crown
Profile: public_dark (the offices inside are dark after 19:00; the entrance hall stays lit)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | all four faces, from the forecourt | warm cream | dusk to 01:00 | kit_flood(CREAM) |
| crown | the clock storey and the spire | white gold | all night | kit_crown_band(150, 160, GOLD) |
| aviation | the spire's tip | red | all night | kit_aviation([tip]) |

By day and in rain: the west face goes gold at golden hour; at night the wet forecourt carries the
cream flood and the spire's gold in long streaks.
## 8. Detail level and budget
L3, triangle budget 6000.
## 9. Parts table
| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| tier1 | box | 40x30x20 | 0,0 | M_STONE | stepped tiers |
| spire | cone | 6x6x40 | 0,0 | M_STONE | spire |
"""


def selftest():
	assert check(GOOD) == [], check(GOOD)
	cases = {
		"S1 section missing: roof": re.sub(r"## 4\. Roof\n.*\n", "", GOOD),
		"S1 section empty or open: ground": GOOD.replace("Forecourt steps, a low granite plinth round the whole block.", "TBD"),
		"S1 section missing: night": GOOD.replace("## 7. Night and hours", "## 7. Evening lights"),
		"S6 night section has no `Night check:`": GOOD.replace("Night check:", "Looked at:"),
		"S6 the night check line has no date": GOOD.replace("palace_night_1.jpg 2026-11-29", "palace_night_1.jpg"),
		"S6 the night check line names no photo file": GOOD.replace("refs/palace/night/palace_night_1.jpg", "a photo"),
		"S6 an L3 site needs a real night photo": GOOD.replace(
			"refs/palace/night/palace_night_1.jpg 2026-11-29, from the east at about 21:00.",
			"no night photo (the cloud reaches no photo host), family default"),
		"needs its reason in brackets": GOOD.replace("L3, triangle", "L2, triangle").replace(
			"refs/palace/night/palace_night_1.jpg 2026-11-29, from the east at about 21:00.", "no night photo"),
		"S6 `Family:` must be": GOOD.replace("Family: floodlit stone", "Family: pretty lights"),
		"S6 night section has no `Profile:`": GOOD.replace("Profile:", "Kind:"),
		"S6 `Profile:` must start": GOOD.replace("Profile: public_dark", "Profile: dark"),
		"S6 night section has no light elements table": GOOD.replace("| element |", "| thing |"),
		"S6 light element 'disco' is not one of": GOOD.replace("| aviation |", "| disco |"),
		"S6 light element 'crown' column hours": GOOD.replace("| all night | kit_crown_band", "| TBD | kit_crown_band"),
		"S6 a `none` row must be": GOOD.replace("| aviation |", "| none |"),
		"S6 night section has no `By day and in rain:`": GOOD.replace("By day and in rain:", "By day:"),
		"S6 a sub-heading of the night section": GOOD.replace("By day and in rain:", "### Lamp budget\nBy day and in rain:"),
		"S2 detail level": GOOD.replace("L3, ", ""),
		"S2 triangle budget": GOOD.replace("triangle budget 6000", ""),
		"S4 budget 9000": GOOD.replace("6000", "9000"),
		"S3 parts table column missing: feature": GOOD.replace("| feature |", "| note |"),
		"S3 row 'spire' column size": GOOD.replace("6x6x40", "?"),
		"S3 duplicate part id: spire": GOOD.replace("tier1", "spire"),
		"S3 parts table has no rows": GOOD.split("| tier1")[0],
		"S7 facade has no sides table": GOOD.replace("| side | faces |", "| part | faces |"),
		"S7 side 'south' photo names no file": GOOD.replace("refs/palace/photos/south_1.jpg", "a photo of it"),
		"S7 side 'south' photo is a 3D Tiles render": GOOD.replace("refs/palace/photos/south_1.jpg", "refs/palace/3dtiles/palace_h000.png"),
		"S7 hero side 'south' needs a street-level photo": GOOD.replace("refs/palace/photos/south_1.jpg", "none (no photo found)"),
		"S7 side 'north' `none` needs its reason": GOOD.replace("none (no public view: a closed yard)", "none"),
		"S7 side 'east' view must be a yaw": GOOD.replace("| Marszałkowska | 90 |", "| Marszałkowska | 80 |"),
		"S7 side 'north' hero must be yes or no": GOOD.replace("wall rhythm from the 3D top | no |", "wall rhythm from the 3D top | maybe |"),
		"S7 no hero side": GOOD.replace("| yes |", "| no |").replace("refs/palace/photos/south_1.jpg | no", "refs/palace/photos/south_1.jpg | no"),
		"S7 side 'east' shows is too short": GOOD.replace("a 3-storey wing in front of the tower, 14 bays", "a wing"),
		"S7 side 'south' column photo is empty or open": GOOD.replace("refs/palace/photos/south_1.jpg", "TBD"),
		"S5 massing has no `3D check": GOOD.replace("3D check:", "Looked at:"),
		"S5 the 3D check line has no date": GOOD.replace(" 2026-11-28, with", ", with"),
		"S5 the 3D check line names no top view": GOOD.replace("palace_top.png", "palace_h000.png"),
		"S5 massing has no volumes table": GOOD.replace("| volume | map |", "| part | map |"),
		"S5 volume 'main block' verdict must start": GOOD.replace("| match |", "| fine |"),
		"S5 volume 'east wing' column 3d": GOOD.replace("a 3-storey wing on the east side", "TBD"),
		"needs its reason": GOOD.replace("fixed: added as its own prism, 12 m", "differs"),
	}
	for want, txt in cases.items():
		got = check(txt)
		assert any(want in e for e in got), (want, got)
	assert check(GOOD.replace("6000", "9000 (exception: the Palace)")) == []
	folder_top = GOOD.replace("refs/palace/3dtiles/palace_top.png", "refs/palace/3dtiles/ (top view)")
	folder_sides = folder_top.replace("refs/palace/photos/south_1.jpg", "refs/palace/street/ (Mapillary 1234)")
	assert check(folder_sides) == [], check(folder_sides)
	assert local_photos("refs/palace/street/ (Mapillary 1234)") == ["refs/palace/street/map_1234.jpg"]
	published_side = folder_top.replace("refs/palace/photos/south_1.jpg",
		"[Street photo of south face](https://example.com/south.jpg)")
	assert check(published_side) == [], check(published_side)
	# an L2 site may take the family default, and a dark building one `none` row
	l2 = GOOD.replace("L3, triangle budget 6000", "L2, triangle budget 2500").replace(
		"refs/palace/night/palace_night_1.jpg 2026-11-29, from the east at about 21:00.",
		"no night photo (the cloud reaches no photo host), family default")
	assert check(l2) == [], check(l2)
	dark = re.sub(r"\| flood \|.*\n\| crown \|.*\n\| aviation \|.*\n",
		"| none | - | - | - | a plain block: lit windows only, by its profile |\n", GOOD)
	assert check(dark) == [], check(dark)
	# sub-headings inside the night section stay in it; the old heading still counts as Ground
	sub = GOOD.replace("By day and in rain:", "### Light elements, in order\nBy day and in rain:")
	assert check(sub) == [], check(sub)
	before = GOOD.replace("## 6. Ground\n", "## 6. Ground and night\n")
	before = re.sub(r"## 7\. Night and hours\n.*?(?=## 8\.)", "", before, flags=re.S)
	assert check(before, night=False) == [], check(before, night=False)
	assert any("S1 section missing: night" in e for e in check(before))
	old = GOOD.split("\n3D check:")[0] + "\n## 3." + GOOD.split("## 3.")[1]
	assert check(old, massing=False) == [], check(old, massing=False)
	assert any("S5" in e for e in check(old))
	nosides = re.sub(r"\n\| side \|.*?(?=## 4\.)", "\n", GOOD, flags=re.S)
	assert check(nosides, sides=False) == [], check(nosides, sides=False)
	assert any("S7" in e for e in check(nosides))
	# an invented building: no 3D check and no photo, but the reasons, the sides and the lights are written
	made_up = re.sub(r"\n3D check:.*?(?=## 3\.)", "\n", GOOD, flags=re.S).replace(
		"refs/palace/night/palace_night_1.jpg 2026-11-29, from the east at about 21:00.", "no night photo (invented building)").replace(
		"refs/palace/photos/south_1.jpg", "none (invented building)")
	assert check(made_up, invented=True) == [], check(made_up, invented=True)
	assert len(check(made_up)) >= 3, check(made_up)
	for want, txt in {
		"needs its reason in brackets": made_up.replace("no night photo (invented building)", "no night photo"),
		"`none` needs its reason": made_up.replace("none (invented building)", "none"),
		"S7 facade has no sides table": made_up.replace("| side | faces |", "| part | faces |"),
		"S6 night section has no light elements": made_up.replace("| element |", "| thing |"),
	}.items():
		assert any(want in e for e in check(txt, invented=True)), want
	missing = sorted(n for n in INVENTED if not (SPEC_DIR / n).is_file())
	assert not missing, f"INVENTED names no spec: {missing}"
	print("check_spec selftest: OK")


def main(argv):
	if "--selftest" in argv:
		selftest()
		return 0
	files = [Path(a) for a in argv if not a.startswith("-")] or sorted(f for f in SPEC_DIR.glob("*.md") if f.name != "README.md")
	old = legacy()
	old_night = legacy(NIGHT_LEGACY)
	old_sides = legacy(SIDES_LEGACY)
	bad = 0
	present = {f.name for f in SPEC_DIR.glob("*.md")}
	for rule, names, path in (("S5", old, LEGACY), ("S6", old_night, NIGHT_LEGACY), ("S7", old_sides, SIDES_LEGACY)):
		for name in sorted(names - present):
			print(f"check_spec: {name}: {rule} on {path.relative_to(ROOT)} but not a spec file (remove the line)")
			bad += 1
	for f in files:
		for e in check(f.read_text(encoding="utf-8"), massing=f.name not in old, night=f.name not in old_night,
				sides=f.name not in old_sides, invented=f.name in INVENTED):
			print(f"check_spec: {f.name}: {e}")
			bad += 1
	ref = next((a.split("=", 1)[1] for a in argv if a.startswith("--changed=")), "")
	if ref:
		import subprocess
		res = subprocess.run(["git", "-C", str(ROOT), "diff", "--name-only", ref, "--", "docs/landmarks/specs"],
			capture_output=True, text=True)
		if res.returncode != 0:
			print(f"check_spec: --changed={ref}: git diff failed: {res.stderr.strip()}")
			bad += 1
		changed = {Path(ln).name for ln in res.stdout.splitlines()}
		for name in sorted(changed & old):
			print(f"check_spec: {name}: S5 the spec changed but is still on tools/spec_massing_legacy.txt: "
				"add its 3D check and volumes table and take it off the list")
			bad += 1
		for name in sorted(changed & old_night):
			print(f"check_spec: {name}: S6 the spec changed but is still on tools/spec_night_legacy.txt: "
				"add its Night and hours section and take it off the list")
			bad += 1
		for name in sorted(changed & old_sides):
			print(f"check_spec: {name}: S7 the spec changed but is still on tools/spec_sides_legacy.txt: "
				"add the Facade section's sides table (a street-level photo per side) and take it off the list")
			bad += 1
	print(f"check_spec counts: {len(files)} specs, {bad} findings")
	print("check_spec: OK" if not bad else f"check_spec: FAIL ({bad} findings)")
	return 1 if bad else 0


if __name__ == "__main__":
	sys.exit(main(sys.argv[1:]))
