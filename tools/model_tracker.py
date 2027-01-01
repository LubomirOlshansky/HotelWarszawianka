"""The model tracker: one list of every building, monument and place we model, have modelled or plan to.

Usage:
    python3 -I tools/model_tracker.py [--md=PATH]      # the table, build/models/TRACKER.md (gitignored)
    python3 -I tools/model_tracker.py --check          # exit 1 when a source row has no tracker row
    python3 -I tools/model_tracker.py --viewer[=DIR]   # the table and the 3D viewer in DIR (default build/models/)
          [--bins=DIR] [--blocks] [--prs] [--only=a,b] [--text-packs] [--map=CENTRUM.json]
          (--map draws another map under the dots, such as one still in a pull request)
    python3 -I tools/model_tracker.py --guard[=DIR]    # exit 1 when the site is unreadable or has private data
    python3 -I tools/model_tracker.py --shader         # compile the viewer's port of building.gdshader (glslang)
    any of them takes --sites=PATH (a list export_sites.gd --list wrote) instead of running Godot for it

F (2026-12-03): "a centralized place: what we modelled, what we planned, the priority, to see the
progress and know what to pick next", and a page to see the models, turn them round in 3D, see where
they are on the map and how each was made, by day and at night. Nothing in the tracker is written
by hand; it is worked out each run from:

  the game's sites           every landmark site landmarks.gd finds, listed live by
                              game/tools/export_sites.gd --list (Godot; --sites=PATH reuses a list)
  docs/models/queue/*.md      the modelling queue (queue-*.md: rows 1-102, T, A, B, C) and the ranked
                              next 100 places (next-*.md), one file a row so lanes never share a file
  docs/CITY_INVENTORY.md      Part 1, the ranked list of characteristic places (tiers S, A, B)
  docs/landmarks/specs/*.md   the specs (a spec with no site yet is work in progress)
  docs/models/photo-only.md   sites built from photos whose 3D Tiles are unusable (older than the
                              building): approach "photos only", never offered for a 3D Tiles rebuild
  game/scripts/landmarks*.gd  where each site is built (`_build_KEY`)

Status: done (the game builds it), partial (some buildings of a queue row are built), in progress
(claimed in the queue, or a spec with no model yet), planned, parked, skipped; with --prs the viewer
also marks places named in an open pull request "in PR" (needs `gh`, never part of the check).
Priority: P1 (next-100 rows 1-20, inventory tier S), P2 (next-100 21-60, tier A, the towers T),
P3 (queue rows, next-100 61-100, tier B), P4 the rest; `order` sorts inside a priority.

The table is written, never committed: a committed table would be touched by every model's pull
request and conflict between them (the reason docs/changes/ exists). --check fails when a site, a
queue row, a spec or a next-100 row has no row in the tracker (a source the parser lost). Godot (GODOT,
default `godot`) runs for the site list, and --viewer runs it for the triangles unless --bins names an export_sites.gd --dump folder, writes one GLB a site
(quantized, vertex colours, the material code in TEXCOORD_0) and index.html with the map, the
filters and the three.js view. Street blocks (unnamed kit blocks) get GLBs only with --blocks.
--text-packs writes the packs as base64 of gzip in .txt files, for an artifact (it serves no binary files).
Standard library only.
"""
import base64
import glob
import gzip
import hashlib
import json
import math
import os
import re
import struct
import subprocess
import sys
import unicodedata
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from safe_rm import safe_rmtree  # noqa: E402

OUT_MD = os.path.join(ROOT, 'build', 'models', 'TRACKER.md')
PACK_BYTES = 1 << 20
PACK_FILE = re.compile(r'p[0-9]+-[0-9a-f]{10}\.(?:bin|txt)')
# The whole site's GLB packs (audit, 7 Dec: 123 MB once the walls carried the game's UVs): a ceiling the
# build fails over, so a later change cannot double the site's size unnoticed. Raised on purpose when new
# models reached it and the site stopped updating: 140 -> 220 MB on 24 Dec (154.5 MB), 220 -> 400 MB on
# 29 Dec (297.8 MB in 2473 models, up from 179.4 MB in 1329: the house batches, no runaway model). A page
# loads only the ~1 MB pack of the model it shows.
MAX_GLB_BYTES = 400_000_000
REPO_URL = 'https://github.com/LubomirOlshansky/HotelWarszawianka/blob/main/'

STATUS = [  # key, label, colour (the map dots and chips)
    ('done', 'Done', '#2e9e5b'),
    ('partial', 'Partly done', '#7cc26b'),
    ('in_pr', 'In PR', '#3d8bfd'),
    ('in_progress', 'In progress', '#f1c40f'),
    ('refit', 'Refit asked', '#1abc9c'),
    ('planned', 'Planned', '#e67e22'),
    ('parked', 'Parked', '#9b59b6'),
    ('skipped', 'Skipped', '#7f8c8d'),
]
KIND_LABEL = {'model': 'bespoke model', 'tower': 'styled tower', 'skin': 'LoD2 + skin and trims',
              'block': 'street block (facade kit)', 'front': 'LoD2 + photo street fronts', 'quiet': 'garden / quiet site', 'coded': 'built inside another site',
              'listed': 'marked built in CITY_INVENTORY', 'place': 'not built'}


def read(rel):
    with open(os.path.join(ROOT, rel), encoding='utf-8') as f:
        return f.read()


def norm(s):
    s = s.replace('ł', 'l').replace('Ł', 'L')
    s = unicodedata.normalize('NFKD', s)
    s = ''.join(c for c in s if not unicodedata.combining(c)).lower()
    return ' '.join(re.sub(r'[^a-z0-9]+', ' ', s).split())


def split_row(ln):
    return [c.strip() for c in ln.strip().strip('|').split('|')]


def parts_of(name, everything=False):
    """The buildings a queue or list row names: 'A + B (street)', 'A and B', 'row: A, B'. Without
    `everything`, parts that read as an address or a description ("Plac Bankowy 1", "Jasna/Świętokrzyska",
    "west building", "B") are left out; place() still tries them against the sites ("Złota 44", "Q22")."""
    s = re.sub(r'\([^)]*\)', '', name)
    s = s.split(':', 1)[1] if ':' in s and not re.match(r'^\s*\w+\s*:', s[:4]) else s
    out = []
    for p in re.split(r' \+ |, | and | i ', s):
        p = p.strip(' .*')
        if not p:
            continue
        if not everything and ('/' in p or re.search(r'\d+[a-zA-Z]?$', p) or p[0].islower() or len(p) < 3):
            continue
        out.append(p)
    return out


def clean_name(name):
    """A row's name without markdown or a remark after it: 'Warsaw Spire: **shape fix only** (F: ...)'
    -> ('Warsaw Spire', 'shape fix only (F: ...)')."""
    name = name.replace('**', '').replace('`', '').strip()
    m = re.match(r'^(.*?):\s+([a-z(].*)$', name)
    if m:
        return m.group(1).strip(), m.group(2).strip()
    return name, ''


def map_names():
    """norm(name) -> (x, z) for every named building outline, landmark and POI of centrum.json:
    where a place with no site of its own stands."""
    data = json.loads(read('game/map/centrum.json'))
    out = {}
    def centre(p):
        xs, zs = p[0::2], p[1::2]
        return (round(sum(xs) / len(xs), 1), round(sum(zs) / len(zs), 1)) if xs else None
    for b in data.get('buildings', []) + data.get('landmarks', []):
        if b.get('name') and b.get('p'):
            out.setdefault(norm(b['name']), centre(b['p']))
    for q in data.get('pois', []):
        if q.get('name'):
            out.setdefault(norm(q['name']), (q['x'], q['z']))
    return out


def canon_district(text):
    """A queue row's own district words ("South Centre", "Ujazdów") as districts.json's English name."""
    names = [d['name_en'] for d in json.loads(read('game/data/districts.json'))['districts']]
    t = set(norm(text).split()) - {'the', 'and'}
    for n in names:
        if t and t <= set(norm(n).split()):
            return n
    return text


class SiteIndex:
    """Finds the site keys a place name refers to (whole-word token sets, no guessing on one short word)."""

    def __init__(self, sites):
        self.sites = sites
        self.toks = []
        for s in sites:
            if s['kind'] == 'block':
                continue
            names = {norm(s['key'].replace('_', ' '))}
            if s['name'] and s['name'] != s['key']:
                names.add(norm(s['name']))
            for n in names:
                self.toks.append((frozenset(n.split()), n, s['key'], bool(s['name'] and s['name'] != s['key'])))

    def match(self, part):
        n = norm(part)
        t = frozenset(n.split())
        if not t:
            return []
        exact = [k for toks, nm, k, _ in self.toks if nm == n]
        if exact:
            return sorted(set(exact))
        out = set()
        for toks, nm, k, named in self.toks:
            if not named:
                continue
            if t <= toks and (len(t) >= 2 or len(n) >= 5):
                out.add(k)
            elif toks <= t and len(toks) >= 2:
                out.add(k)
        return sorted(out)


def builders():
    """(site key -> 'file:line' of its `_build_KEY`, spec slug -> the functions whose doc comment or
    body names docs/landmarks/specs/SLUG.md) from the landmark scripts."""
    out, spec_funcs = {}, {}
    files = [os.path.join(ROOT, 'game/scripts/landmarks.gd')] + sorted(glob.glob(os.path.join(ROOT, 'game/scripts/landmarks/*.gd')))
    for f in files:
        rel = os.path.relpath(f, ROOT)
        pending, cur = [], ''
        with open(f, encoding='utf-8') as fh:
            for i, ln in enumerate(fh, 1):
                m = re.match(r'(?:static )?func ([a-z0-9_]+)\(', ln)
                if m:
                    cur = m.group(1)
                    for slug in pending:
                        spec_funcs.setdefault(slug, []).append(cur)
                    pending = []
                    b = re.match(r'_build_([a-z0-9_]+)$', cur)
                    if b and b.group(1) not in out:
                        out[b.group(1)] = '%s:%d' % (rel, i)
                for slug in re.findall(r'specs/([a-z0-9_]+)\.md', ln):
                    if ln.lstrip().startswith('##'):
                        pending.append(slug)
                    elif cur:
                        spec_funcs.setdefault(slug, []).append(cur)
    return out, spec_funcs


def districts():
    ds = json.loads(read('game/data/districts.json'))['districts']

    def inside(x, z, poly):
        n, c = len(poly), False
        j = n - 1
        for i in range(n):
            xi, zi = poly[i]
            xj, zj = poly[j]
            if (zi > z) != (zj > z) and x < (xj - xi) * (z - zi) / ((zj - zi) or 1e-9) + xi:
                c = not c
            j = i
        return c

    def at(x, z):
        if x is None:
            return ''
        for d in ds:
            for ar in d.get('areas', []):
                pts = [(ar[i], ar[i + 1]) for i in range(0, len(ar), 2)] if ar and not isinstance(ar[0], list) else ar
                if inside(x, z, pts):
                    return d['name_en']
        return 'Elsewhere'
    return at


def specs():
    out = {}
    for p in sorted(glob.glob(os.path.join(ROOT, 'docs/landmarks/specs/*.md'))):
        slug = os.path.basename(p)[:-3]
        if slug == 'README':
            continue
        text = open(p, encoding='utf-8').read()
        title = ''
        m = re.search(r'^#\s+(.+)$', text, re.M)
        if m:
            title = re.sub(r'^(Spec|Landmark spec)\s*[:\-]\s*', '', m.group(1)).strip()
        out[slug] = {'title': title, 'tiles3d': '3D check' in text, 'night': 'Night check' in text,
                     'path': 'docs/landmarks/specs/%s.md' % slug}
    return out


def photo_only():
    """docs/models/photo-only.md: {site key: why} from its "- `key`: why" lines (F, 2026-12-06)."""
    out = {}
    p = os.path.join(ROOT, 'docs/models/photo-only.md')
    if os.path.isfile(p):
        for m in re.finditer(r'^- `([a-z0-9_]+)`:\s*(.+)$', open(p, encoding='utf-8').read(), re.M):
            out[m.group(1)] = m.group(2).strip()
    return out


def row_files(prefix):
    """docs/models/queue/PREFIX-*.md as dicts: `name` from the `# ` line, then the `key: value` lines."""
    out = []
    for p in sorted(glob.glob(os.path.join(ROOT, 'docs', 'models', 'queue', prefix + '-*.md'))):
        r = {'file': os.path.relpath(p, ROOT)}
        for ln in open(p, encoding='utf-8').read().splitlines():
            if ln.startswith('# ') and 'name' not in r:
                r['name'] = ln[2:].strip()
            else:
                m = re.match(r'([a-z_]+):\s*(.*)$', ln)
                if m:
                    r[m.group(1)] = m.group(2).strip()
        out.append(r)
    return out


def queue_rows():
    """The modelling queue, one file a row (docs/models/queue/queue-*.md): 1-102, T*, A*, B*, C*."""
    rows = []
    for r in row_files('queue'):
        r['id'] = r.get('source', '').replace('queue ', '') or os.path.basename(r['file'])[6:-3]
        r.setdefault('name', r['id'])
        rows.append(r)
    order = lambda r: ('0TABCN'.index(r['id'][0]) if r['id'][0] in 'TABCN' else 0, int(re.sub(r'\D', '', r['id']) or 0))
    return sorted(rows, key=order)


def next100_rows():
    """The ranked next 100 places (docs/models/queue/next-*.md)."""
    out = []
    for r in row_files('next'):
        m = re.search(r'#(\d+)', r.get('source', ''))
        out.append({'rank': int(m.group(1)) if m else 999, 'name': r.get('name', ''), 'why': r.get('why', ''),
                    'where': r.get('where', ''), 'source': r.get('also', ''),
                    'x': float(r['x']) if r.get('x') else None, 'z': float(r['z']) if r.get('z') else None})
    return sorted(out, key=lambda r: r['rank'])


def site_list(path=None):
    """Every landmark site the game builds, from game/tools/export_sites.gd --list (run now unless
    PATH names a list it wrote): [{key, name, kind, x, z, w, d}]. Never committed: it would change in
    every model pull request (audit, 2026-12-03)."""
    if not path:
        path = os.path.join(ROOT, 'build', 'models_sites.json')
        os.makedirs(os.path.dirname(path), exist_ok=True)
        godot = os.environ.get('GODOT', 'godot')
        cmd = [godot, '--headless', '--path', os.path.join(ROOT, 'game'), '--script', 'res://tools/export_sites.gd',
               '--quit-after', '600', '--', '--nosave', '--list=' + path]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0 or not os.path.exists(path):
            raise SystemExit('model_tracker: %s failed (GODOT=%s): %s' % (' '.join(cmd[3:5]), godot, (res.stdout + res.stderr)[-400:]))
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def inventory_rows():
    text = read('docs/CITY_INVENTORY.md').split('## Part 2')[0]
    out, tier = [], ''
    for ln in text.splitlines():
        m = re.match(r'### Tier (\w):', ln)
        if m:
            tier = m.group(1)
            continue
        if tier and re.match(r'\|\s*\d+\s*\|', ln):
            c = split_row(ln)
            if len(c) >= 6:
                mark = next((x for x in ('★', '◐', '○', '⏳', '✗') if x in c[4]), '✗')
                out.append({'num': int(c[0]), 'name': c[1], 'street': c[2], 'kind': c[3], 'tier': tier, 'mark': mark,
                            'next': c[5]})
    return out


def queue_status(r):
    now = (r.get('now', '') + ' ' + r.get('claim', '') + ' ' + r.get('notes', '')).lower()
    lane = r.get('lane', '')
    if 'skip' in lane.lower() or 'skipped' in now:
        return 'skipped'
    if 'parked' in now or 'blocked' in now:
        return 'parked'
    if 'built' in now or 'done' in now or 'merged' in now:
        return 'done'
    if r.get('claim', '').strip() or 'starting' in now or 'started' in now:
        return 'in_progress'
    return 'planned'


def build(sites_path=None):
    sites = site_list(sites_path)
    # Photo-front houses (fronts.gd, sites pf_<id>): LoD2's mass with street fronts read from photos, named in their data.
    pf = {'pf_' + str(d['id']): d.get('name', '') for d in json.loads(read('game/data/photo_fronts.json'))}
    for s in sites:
        if s['key'] in pf:
            s['kind'] = 'front'
            s['name'] = s['name'] or pf[s['key']]
    seen_names = {}
    for s in sites:
        if s['kind'] == 'front':
            seen_names[s['name']] = seen_names.get(s['name'], 0) + 1
    count = {}
    for s in sites:
        if s['kind'] == 'front' and seen_names[s['name']] > 1:
            count[s['name']] = count.get(s['name'], 0) + 1
            s['name'] = '%s (house %d)' % (s['name'], count[s['name']])
    idx = SiteIndex(sites)
    by_key = {s['key']: s for s in sites}
    district = districts()
    spec = specs()
    built_at, spec_funcs = builders()
    q = queue_rows()
    n100 = next100_rows()
    inv = inventory_rows()

    # Each spec's site: its own key, a church_/sw_ key, a site whose builder names the spec, or its title.
    spec_of = {}
    for slug, sp in spec.items():
        cands = [slug, 'church_' + slug, 'sw_' + slug]
        for fn in spec_funcs.get(slug, []):
            cands.append(re.sub(r'^_build_', '', fn))
        key = next((k for k in cands if k in by_key), None)
        if key is None:
            title = re.sub(r':\s*spec$', '', sp['title'])
            hits = idx.match(re.sub(r'\([^)]*\)', '', title).split(',')[0])
            key = hits[0] if len(hits) == 1 else None
        sp['site'] = key
        sp['in_code'] = bool(spec_funcs.get(slug))
        if key and key not in spec_of:
            spec_of[key] = slug

    where = map_names()

    def unnamed(s):
        """A site with no info card: the named map outline nearest its centre, inside its box, else its key."""
        best, bd = None, (max(s['w'], s['d']) / 2.0) ** 2
        for nm, c in named_outlines:
            d = (c[0] - s['x']) ** 2 + (c[1] - s['z']) ** 2
            if d < bd:
                best, bd = nm, d
        return best or s['key'].replace('_', ' ')
    data = json.loads(read('game/map/centrum.json'))
    named_outlines = []
    for b in data.get('buildings', []) + data.get('landmarks', []):
        if b.get('name') and b.get('p'):
            xs, zs = b['p'][0::2], b['p'][1::2]
            named_outlines.append((b['name'], (sum(xs) / len(xs), sum(zs) / len(zs))))

    # The site rows: one a named site (street blocks are counted, not listed).
    site_row = {}
    rows = []
    for s in sites:
        if s['kind'] == 'block':
            continue
        sp = spec.get(spec_of.get(s['key'], ''))
        how = [KIND_LABEL[s['kind']]]
        if sp:
            how.append('3D Tiles + photos spec' if sp['tiles3d'] else 'photo spec')
        if s['key'] == 'palace':
            how.append('imported glb')
        r = {'id': s['key'], 'name': s['name'] if s['name'] and s['name'] != s['key'] else unnamed(s),
             'spec_kind': ('tiles' if sp['tiles3d'] else 'photo') if sp else '', 'lane': '',
             'next': ('night pass (the spec has no night check)' if sp and not sp['night'] else ''),
             'keys': [s['key']], 'kind': s['kind'], 'status': 'done', 'priority': 'P4', 'order': 9999,
             'district': district(s['x'], s['z']), 'x': s['x'], 'z': s['z'], 'how': how, 'sources': ['site'],
             'spec': sp['path'] if sp else '', 'code': built_at.get(s['key'], ''), 'note': ''}
        site_row[s['key']] = r
        rows.append(r)

    def bump(r, pri, order, src):
        if (pri, order) < (r['priority'], r['order']):
            r['priority'], r['order'] = pri, order
        if src not in r['sources']:
            r['sources'].append(src)

    def place(rid, name, status, pri, order, src, x=None, z=None, note='', lane='', refit=False):
        name, remark = clean_name(name)
        if remark:
            note = (remark + '; ' + note).strip('; ')
        keys = []
        for p in parts_of(name, everything=True):
            keys += [k for k in idx.match(p) if k not in keys]
        wanted = [p for p in parts_of(name, everything=True) if idx.match(p) or p in parts_of(name)]
        nparts = max(1, len(wanted))
        matched_parts = sum(1 for p in wanted if idx.match(p))
        # A row can name its sites outright: `key` in backticks (the way to fix a name the index misses).
        named = [k for k in re.findall(r'`([a-z0-9_]+)`', name + ' ' + note) if k in by_key and k not in keys]
        if named:
            keys += named
            matched_parts = nparts if len(named) >= nparts else matched_parts + len(named)
        how = []
        if lane.startswith('C'):
            how.append('Codex lane')
        elif lane.startswith('G'):
            how.append('Gemini lane')
        fronts_only = keys and all(by_key[k]['kind'] == 'front' for k in keys)
        if fronts_only and status in ('planned', 'in_progress'):
            note = ('has photo street fronts only (%s); ' % ', '.join(keys)) + note
        if refit and keys and status in ('planned', 'in_progress'):
            # A rebuild or fix of a model the game already has (the queue's T and A rows).
            if not fronts_only and matched_parts >= nparts:
                # It names only built sites: those sites' rows carry the refit, no second row.
                for k in keys:
                    sr = site_row[k]
                    bump(sr, pri, order, src)
                    sr['status'] = 'refit'
                    sr['next'] = 'refit the built model: ' + (note or 'see the queue row')
                    sr['note'] = ((sr['note'] + '; ') if sr['note'] else '') + 'refit asked (%s)' % src
                    for h in how:
                        if h not in sr['how']:
                            sr['how'].append(h)
                    if lane[:1] in 'CG' and not sr['lane']:
                        sr['lane'] = 'Codex' if lane.startswith('C') else 'Gemini'
                return None
            status = 'refit'
        elif keys and not fronts_only and matched_parts >= nparts and status in ('planned', 'in_progress', 'done'):
            # Every building the row names is built: the row is its sites.
            for k in keys:
                bump(site_row[k], pri, order, src)
                for h in how:
                    if h not in site_row[k]['how']:
                        site_row[k]['how'].append(h)
                if lane[:1] in 'CG' and not site_row[k]['lane']:
                    site_row[k]['lane'] = 'Codex' if lane.startswith('C') else 'Gemini'
            return None
        if keys and status in ('planned', 'in_progress'):
            status = 'partial'
        if x is None and keys:
            x, z = by_key[keys[0]]['x'], by_key[keys[0]]['z']
        if x is None:
            # Where the map names it: a part's outline, landmark or POI name, whole or by its words.
            for p in parts_of(name, everything=True) + [name]:
                c = where.get(norm(p))
                if c is None:
                    t = set(norm(p).split())
                    hits = [v for k, v in where.items() if len(t) >= 2 and t <= set(k.split())]
                    c = hits[0] if len(hits) == 1 else None
                if c:
                    x, z = c
                    break
        if status == 'refit':
            nxt = 'refit the built model: ' + (note or 'see the queue row')
        elif fronts_only:
            nxt = 'build a model of its own (it has photo street fronts only)'
        elif status == 'partial':
            missing = [p for p in wanted if not idx.match(p)]
            nxt = 'build the rest: ' + ', '.join(missing) if missing else 'build the rest of the group'
        elif status in ('planned', 'in_progress'):
            nxt = 'write the spec (3D check first), then build' if status == 'planned' else 'finish the build'
        else:
            nxt = ''
        r = {'id': rid, 'name': name, 'keys': keys, 'kind': 'listed' if status == 'done' else 'place', 'status': status, 'priority': pri, 'order': order,
             'district': district(x, z) if x is not None else '', 'x': x, 'z': z, 'how': how, 'sources': [src],
             'spec': '', 'code': '', 'note': note, 'spec_kind': '', 'next': nxt,
             'lane': 'Codex' if lane.startswith('C') else 'Gemini' if lane.startswith('G') else ''}
        rows.append(r)
        return r

    for r in n100:
        pri = 'P1' if r['rank'] <= 20 else 'P2' if r['rank'] <= 60 else 'P3'
        place('next-%d' % r['rank'], r['name'], 'planned', pri, r['rank'], 'next-100 #%d' % r['rank'], r['x'], r['z'],
              r['why'])
    for i, r in enumerate(q):
        st = queue_status(r)
        rid = r['id']
        pri = r.get('priority') or ('P2' if rid.startswith('T') else 'P3')
        dist = r.get('district', '')
        xz = (float(r['x']), float(r['z'])) if r.get('x') and r.get('z') else (None, None)
        got = place('queue-' + rid, r['name'], st, pri, 100 + i, 'queue %s' % rid, xz[0], xz[1], note=(r.get('now', '') + ' ' + r.get('notes', '')).strip(), lane=r.get('lane', ''),
                    refit=rid[0] in 'TA' and bool(r.get('key_now', '').strip(' —-')) or rid[0] == 'A')
        if got is not None and not got['district']:
            got['district'] = canon_district(dist)
    for r in inv:
        pri = {'S': 'P1', 'A': 'P2'}.get(r['tier'], 'P3')
        st = {'★': 'done', '◐': 'done', '○': 'planned', '⏳': 'in_progress'}.get(r['mark'], 'planned')
        place('inv-%d' % r['num'], r['name'], st, pri, 300 + r['num'], 'inventory #%d (%s)' % (r['num'], r['tier']),
              note=r['next'])

    # Specs with no site: written, not yet built (or a spec under another key).
    for slug, sp in spec.items():
        if sp['site'] in site_row:
            if 'spec ' + slug not in site_row[sp['site']]['sources']:
                site_row[sp['site']]['sources'].append('spec ' + slug)
            continue
        built = sp['in_code']
        r = {'id': 'spec-' + slug, 'name': re.sub(r':\s*spec$', '', sp['title']) or slug, 'keys': [],
             'kind': 'coded' if built else 'place', 'status': 'done' if built else 'in_progress',
             'priority': 'P3', 'order': 5000, 'district': '', 'x': None, 'z': None,
             'how': ['3D Tiles + photos spec' if sp['tiles3d'] else 'photo spec'], 'sources': ['spec ' + slug],
             'spec': sp['path'], 'code': ', '.join(spec_funcs.get(slug, [])[:3]),
             'note': 'built inside another site (the code names this spec)' if built else 'spec written, no model in the game yet',
             'spec_kind': 'tiles' if sp['tiles3d'] else 'photo', 'lane': '', 'next': '' if built else 'build from the spec'}
        rows.append(r)

    # Merge not-built rows that name the same place (next-100 rows quote queue and inventory rows).
    merged, seen = [], {}
    site_by_name = {}
    for r in rows:
        if r['kind'] not in ('place', 'listed', 'coded'):
            site_by_name.setdefault(norm(r['name']), r)
    for r in rows:
        o = site_by_name.get(norm(r['name'])) if r['kind'] in ('listed', 'place') and r['status'] in ('done', 'planned') else None
        if o is not None:
            # The same place as a built site (the inventory or the queue under the site's own name).
            for s_ in r['sources']:
                if s_ not in o['sources']:
                    o['sources'].append(s_)
            if (r['priority'], r['order']) < (o['priority'], o['order']):
                o['priority'], o['order'] = r['priority'], r['order']
            continue
        if r['kind'] != 'place':
            merged.append(r)
            continue
        k = norm(r['name'])
        if k in seen:
            o = seen[k]
            for s in r['sources']:
                if s not in o['sources']:
                    o['sources'].append(s)
            # The furthest along of the two says where the place stands (a queue claim over a plain list row).
            ahead = [x[0] for x in STATUS]
            if ahead.index(r['status']) < ahead.index(o['status']):
                o['status'], o['next'] = r['status'], r['next']
                o['note'] = (r['note'] + '; ' + o['note']).strip('; ')
            for f in ('lane', 'district'):
                o[f] = o[f] or r[f]
            if o['x'] is None and r['x'] is not None:
                o['x'], o['z'] = r['x'], r['z']
            if (r['priority'], r['order']) < (o['priority'], o['order']):
                o['priority'], o['order'] = r['priority'], r['order']
            continue
        seen[k] = r
        merged.append(r)
    # Photos only (docs/models/photo-only.md): no 3D Tiles rebuild is offered for these.
    po = photo_only()
    for r in merged:
        why = next((po[k] for k in r['keys'] if k in po), None)
        if why is None:
            continue
        r['spec_kind'] = 'photo_only'
        if 'photos only, no usable 3D Tiles' not in r['how']:
            r['how'].append('photos only, no usable 3D Tiles')
        if r['next'].startswith('refit') or '3D' in r['next']:
            r['next'] = ''
        r['note'] = ('photos only: ' + why + '; ' + r['note']).strip('; ')
    blocks = [s for s in sites if s['kind'] == 'block']
    blocks_by_district = {}
    for s in blocks:
        d = district(s['x'], s['z'])
        blocks_by_district[d] = blocks_by_district.get(d, 0) + 1
    return {'rows': merged, 'blocks': blocks_by_district, 'n_blocks': len(blocks), 'queue': q, 'next100': n100,
            'specs': spec, 'sites': sites, 'photo_only': po}


def md_cell(s):
    return str(s).replace('|', '/').replace('\n', ' ')


def write_md(t):
    rows = t['rows']
    st_label = {k: l for k, l, _ in STATUS}
    out = ['# Model tracker', '',
           'Generated by `python3 -I tools/model_tracker.py` from the sites the game builds, the modelling queue,',
           'the next-100 list, CITY_INVENTORY Part 1 and the specs (docs/models/README.md). Do not edit it:',
           'change a source (a row in docs/models/queue/, a spec, the game) and run the script again.',
           '', '## Totals', '', '| Status | Places |', '| --- | --- |']
    for k, l, _ in STATUS:
        n = sum(1 for r in rows if r['status'] == k)
        if n:
            out.append('| %s | %d |' % (l, n))
    out.append('| Street blocks built from the facade kit (not listed) | %d |' % t['n_blocks'])
    kinds = {}
    for r in rows:
        if r['status'] == 'done':
            kinds[r['kind']] = kinds.get(r['kind'], 0) + 1
    out += ['', 'Built, by kind: ' + ', '.join('%s %d' % (KIND_LABEL[k], n) for k, n in sorted(kinds.items())) + '.', '']

    todo = sorted((r for r in rows if r['status'] != 'done'), key=lambda r: (r['priority'], r['order'], r['name']))
    out += ['## What next (not built yet), by priority', '',
            '| Pri | Place | District | Status | Built so far | Sources | Note |', '| --- | --- | --- | --- | --- | --- | --- |']
    for r in todo:
        out.append('| %s | %s | %s | %s | %s | %s | %s |' % (
            r['priority'], md_cell(r['name']), md_cell(r['district']), st_label[r['status']],
            ', '.join('`%s`' % k for k in r['keys']), md_cell('; '.join(r['sources'])), md_cell(r['note'][:120])))
    done = sorted((r for r in rows if r['status'] == 'done'), key=lambda r: (r['district'], r['priority'], r['name']))
    out += ['', '## Built (%d), by district' % len(done), '',
            '| Place | Key | District | Kind and approach | Pri | Spec | Code |', '| --- | --- | --- | --- | --- | --- | --- |']
    for r in done:
        out.append('| %s | `%s` | %s | %s | %s | %s | %s |' % (
            md_cell(r['name']), r['id'], md_cell(r['district']), md_cell(', '.join(r['how'])), r['priority'],
            '[spec](../../%s)' % r['spec'].replace('docs/', '') if r['spec'] else '',
            '`%s`' % r['code'] if r['code'] else ''))
    out += ['', '## Street blocks by district', '', '| District | Blocks |', '| --- | --- |']
    for d, n in sorted(t['blocks'].items()):
        out.append('| %s | %d |' % (d, n))
    return '\n'.join(out) + '\n'


def coverage(t):
    """Every source row has a tracker row (directly or through the sites it names)."""
    probs = []
    keys = set()
    srcs = set()
    for r in t['rows']:
        keys.update(r['keys'])
        srcs.update(r['sources'])
    site_keys = {s['key'] for s in t['sites']}
    for k in sorted(t.get('photo_only', {})):
        if k not in site_keys:
            probs.append('photo-only.md names `%s`, which is no site' % k)
    for s in t['sites']:
        if s['kind'] != 'block' and s['key'] not in keys:
            probs.append('site %s has no row' % s['key'])
    for r in t['queue']:
        if 'queue %s' % r['id'] not in srcs:
            probs.append('queue row %s (%s) has no row' % (r['id'], r['name'][:40]))
    for r in t['next100']:
        if 'next-100 #%d' % r['rank'] not in srcs:
            probs.append('next-100 row %d (%s) has no row' % (r['rank'], r['name'][:40]))
    for slug in t['specs']:
        if 'spec ' + slug not in srcs:
            probs.append('spec %s has no row' % slug)
    return probs


# --- the viewer -------------------------------------------------------------------------------

def ear_clip(pts):
    """Triangles (index triples) of a simple polygon [(x, z)...], either winding."""
    n = len(pts)
    if n < 3:
        return []
    area = sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n))
    idx = list(range(n)) if area > 0 else list(range(n))[::-1]
    out, guard = [], 0
    def inside(p, a, b, c):
        d1 = (p[0] - b[0]) * (a[1] - b[1]) - (a[0] - b[0]) * (p[1] - b[1])
        d2 = (p[0] - c[0]) * (b[1] - c[1]) - (b[0] - c[0]) * (p[1] - c[1])
        d3 = (p[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (p[1] - a[1])
        return not ((d1 < 0 or d2 < 0 or d3 < 0) and (d1 > 0 or d2 > 0 or d3 > 0))
    while len(idx) > 3 and guard < 10000:
        guard += 1
        for k in range(len(idx)):
            i0, i1, i2 = idx[k - 1], idx[k], idx[(k + 1) % len(idx)]
            a, b, c = pts[i0], pts[i1], pts[i2]
            if (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]) <= 0:
                continue
            if any(inside(pts[j], a, b, c) for j in idx if j not in (i0, i1, i2)):
                continue
            out.append((i0, i1, i2))
            idx.pop(k)
            break
        else:
            break
    if len(idx) == 3:
        out.append(tuple(idx))
    return out


def mass_tris(outline, y0, y1, wall, roof):
    """A plain block over a flat outline [x0, z0, x1, z1, ...] from y0 to y1: walls and a roof, as
    (positions, colour bytes, codes) per vertex. The viewer's stand-in for the LoD2 building a photo
    front stands on (the game draws the measured LoD2 mass, which this container has no copy of)."""
    pts = [(outline[i], outline[i + 1]) for i in range(0, len(outline) - 1, 2)]
    if len(pts) > 2 and pts[0] == pts[-1]:
        pts.pop()
    hexc = lambda h: bytes(int(h.lstrip('#')[i:i + 2], 16) for i in (0, 2, 4)) + b'\xff'
    cw, cr = hexc(wall), hexc(roof)
    pos, cols, codes, uvs, tops = [], b'', [], [], []
    def v(x, y, z, c, code, u=-1.0, h=-1.0):
        nonlocal cols
        pos.extend((x, y, z))
        cols += c
        codes.append(code)
        uvs.extend((u, h))
        tops.append(y1 - y0)
    n = len(pts)
    seed = (abs(hash(tuple(outline[:4]))) % 997) / 997.0
    run = 0.0
    for i in range(n):
        a, b = pts[i], pts[(i + 1) % n]
        u0, u1 = run, run + math.hypot(b[0] - a[0], b[1] - a[1])
        run = u1
        for (x, y, z, u) in ((a[0], y0, a[1], u0), (b[0], y0, b[1], u1), (b[0], y1, b[1], u1),
                             (a[0], y0, a[1], u0), (b[0], y1, b[1], u1), (a[0], y1, a[1], u0)):
            v(x, y, z, cw, seed, u, y - y0)  # a style seed under 1: the game's generic facade (windows, shop band)
    for t in ear_clip(pts):
        for j in t:
            v(pts[j][0], y1, pts[j][1], cr, seed)
    return pos, cols, codes, uvs, tops


def lod2_tail(path):
    """How many of a dump's vertices are the site's LoD2 buildings (export_sites.gd's last u32; 0 in an older dump)."""
    raw = open(path, 'rb').read()
    n = struct.unpack_from('<I', raw, 0)[0]
    return struct.unpack_from('<I', raw, 4 + n * 32)[0] if len(raw) >= 4 + n * 32 + 4 else 0


def glb_from_bin(path, cx, cz, extra=None):
    """export_sites.gd's dump -> GLB bytes: welded, int16 positions (KHR_mesh_quantization), uint8
    colours (alpha < 0.75 = glass), float TEXCOORD_0 = the game's UV (metres along the wall and up) and
    float TEXCOORD_1 = its UV2 (material code or style seed, the wall's top): what building.gdshader
    draws windows and fronts from (the viewer runs a port of it). Returns (bytes, tris, y0)."""
    raw = open(path, 'rb').read()
    n = struct.unpack_from('<I', raw, 0)[0]
    pos = struct.unpack_from('<%df' % (n * 3), raw, 4)
    cols = raw[4 + n * 12: 4 + n * 16]
    codes = struct.unpack_from('<%df' % n, raw, 4 + n * 16)
    if len(raw) >= 4 + n * 32:
        uvs = struct.unpack_from('<%df' % (n * 2), raw, 4 + n * 20)
        tops = struct.unpack_from('<%df' % n, raw, 4 + n * 28)
    else:  # an older dump: no UVs, so no windows drawn
        uvs, tops = (-1.0,) * (n * 2), (0.0,) * n
    if extra:
        ep, ec, eo, eu, et = extra(min(pos[1::3]), max(pos[1::3]))
        pos, cols, codes = tuple(pos) + tuple(ep), cols + ec, tuple(codes) + tuple(eo)
        uvs, tops, n = tuple(uvs) + tuple(eu), tuple(tops) + tuple(et), n + len(eo)
    ys = pos[1::3]
    y0 = min(ys)
    xs = [p - cx for p in pos[0::3]]
    zs = [p - cz for p in pos[2::3]]
    ys = [y - y0 for y in ys]
    ext = max(max(abs(v) for v in xs), max(abs(v) for v in zs), max(ys), 1.0)
    scale = ext / 32767.0
    weld, verts, idx = {}, [], []
    for i in range(n):
        qx, qy, qz = round(xs[i] / scale), round(ys[i] / scale), round(zs[i] / scale)
        # UVs to a millimetre, the code to 1/65536 (a house's type and seed share it), the top to a centimetre.
        key = (qx, qy, qz, cols[i * 4:i * 4 + 4], round(uvs[i * 2], 3), round(uvs[i * 2 + 1], 3),
               round(codes[i], 5), round(tops[i], 2))
        j = weld.get(key)
        if j is None:
            j = weld[key] = len(verts)
            verts.append(key)
        idx.append(j)
    # Drop degenerate triangles left by the weld.
    tri = []
    for t in range(0, len(idx) - 2, 3):
        a, b, c = idx[t], idx[t + 1], idx[t + 2]
        if a != b and b != c and a != c:
            tri += (a, b, c)
    nv = len(verts)
    p_buf = b''.join(struct.pack('<hhhh', v[0], v[1], v[2], 0) for v in verts)
    c_buf = b''.join(v[3] for v in verts)
    u_buf = b''.join(struct.pack('<ff', v[4], v[5]) for v in verts)
    s_buf = b''.join(struct.pack('<ff', v[6], v[7]) for v in verts)
    big = nv > 65535
    i_buf = struct.pack('<%d%s' % (len(tri), 'I' if big else 'H'), *tri)
    if len(i_buf) % 4:
        i_buf += b'\0' * (4 - len(i_buf) % 4)
    views, off = [], 0
    for b, stride in ((p_buf, 8), (c_buf, 4), (u_buf, 8), (s_buf, 8), (i_buf, None)):
        v = {'buffer': 0, 'byteOffset': off, 'byteLength': len(b)}
        if stride:
            v['byteStride'] = stride
            v['target'] = 34962
        else:
            v['target'] = 34963
        views.append(v)
        off += len(b)
    qmin = [min(v[k] for v in verts) for k in range(3)]
    qmax = [max(v[k] for v in verts) for k in range(3)]
    gl = {
        'asset': {'version': '2.0', 'generator': 'Around Warsaw tools/model_tracker.py'},
        'extensionsUsed': ['KHR_mesh_quantization'], 'extensionsRequired': ['KHR_mesh_quantization'],
        'scene': 0, 'scenes': [{'nodes': [0]}],
        'nodes': [{'mesh': 0, 'scale': [scale, scale, scale]}],
        'meshes': [{'primitives': [{'attributes': {'POSITION': 0, 'COLOR_0': 1, 'TEXCOORD_0': 2, 'TEXCOORD_1': 3}, 'indices': 4}]}],
        'accessors': [
            {'bufferView': 0, 'componentType': 5122, 'count': nv, 'type': 'VEC3', 'min': qmin, 'max': qmax},
            {'bufferView': 1, 'componentType': 5121, 'normalized': True, 'count': nv, 'type': 'VEC4'},
            {'bufferView': 2, 'componentType': 5126, 'count': nv, 'type': 'VEC2'},
            {'bufferView': 3, 'componentType': 5126, 'count': nv, 'type': 'VEC2'},
            {'bufferView': 4, 'componentType': 5125 if big else 5123, 'count': len(tri), 'type': 'SCALAR'},
        ],
        'bufferViews': views, 'buffers': [{'byteLength': off}],
    }
    js = json.dumps(gl, separators=(',', ':')).encode()
    js += b' ' * ((4 - len(js) % 4) % 4)
    body = p_buf + c_buf + u_buf + s_buf + i_buf
    glb = struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(body))
    glb += struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(body), 0x004E4942) + body
    return glb, len(tri) // 3, round(y0, 2)


# The game's building shader, ported for the viewer (game_shader): building.gdshader with common and
# night.gdshaderinc, its fragment() included, so the viewer runs the game's own surface code. The time
# of day's globals become the viewer's uniforms, per-material settings keep their defaults, and the
# street-lamp maps (the map's, not the model's), ghost, tunnel cut and shadow pass are left out.
NIGHT_UNIFORMS = ('uniform float lights_on, daylight; uniform vec3 sky_colour, night_sky; uniform vec4 night_share, '
                  'night_hours; uniform float uTime; uniform vec4 floodlit;\n')
VIEWER_UNIFORMS = {'lights_on', 'daylight', 'sky_colour', 'night_sky', 'night_share', 'night_hours', 'floodlit'}
# What the viewer's vertex shader writes for each of the game's varyings (GLB attributes: position, uv, uv2).
VARYING_SOURCES = {'world_pos': 'uOff + position * uScale', 'style': 'uv2', 'style_x': 'uv2.x'}
# Godot's names in the ported fragment(), as the viewer has them (nW: the face's world normal).
FRAGMENT_NAMES = {'COLOR': 'vC', 'UV': 'vUv', 'NORMAL': 'nW', 'world_n': 'nW', 'TIME': 'uTime', 'FRAGCOORD': 'gl_FragCoord',
                  'VIEW': 'normalize(cameraPosition - vW)'}  # world space, as INV_VIEW_MATRIX is the identity here


def strip_block(src, head):
    """src without the function that starts with `head` (to its closing brace)."""
    i = src.find(head)
    if i < 0:
        return src
    j, depth = src.index('{', i), 0
    for k in range(j, len(src)):
        depth += {'{': 1, '}': -1}.get(src[k], 0)
        if depth == 0:
            return src[:i] + src[k + 1:]
    return src


def game_shader():
    """building.gdshader as WebGL2 GLSL for the viewer, generated from the game's files at every build so
    the two never drift: {'frag': declarations, functions and game_surface() (fragment() up to the shadow
    pass, writing ALBEDO and EMISSION), 'vin': the varyings for the fragment shader, 'vout': for the vertex
    shader, 'vset': the vertex shader's assignments}. Raises SystemExit on a shape it cannot carry (a new
    varying, a fragment() without its shadow-pass block); check_viewer_shader compiles the result."""
    def body(rel):
        t = read(rel)
        t = re.sub(r'/\*.*?\*/', '', t, flags=re.S)
        return '\n'.join(re.sub(r'\s*//.*$', '', ln) for ln in t.split('\n'))
    src = body('game/shaders/building.gdshader')
    m = re.search(r'void fragment\(\)\s*\{(.*?)\n\tif \(!IN_SHADOW_PASS\)', src, re.S)
    if not m:
        raise SystemExit('model_tracker: building.gdshader fragment() has no "if (!IN_SHADOW_PASS)" block to stop at')
    frag_body = m.group(1)
    for k, v in FRAGMENT_NAMES.items():
        frag_body = re.sub(r'\b%s\b' % k, v, frag_body)
    frag_body = frag_body.replace('INV_VIEW_MATRIX', 'mat4(1.0)')
    frag_body = re.sub(r'\bPROJECTION_MATRIX\b', 'mat4(0.0)', frag_body)  # a perspective camera: [3].w is 0
    vin, vout, vset = [], [], []
    for flat, typ, name in re.findall(r'^varying\s+(flat\s+)?(\w+)\s+(\w+)\s*;', src, re.M):
        if name == 'world_n':
            continue
        if name not in VARYING_SOURCES:
            raise SystemExit('model_tracker: building.gdshader has a varying the viewer does not know: %s '
                             '(add it to VARYING_SOURCES)' % name)
        vin.append('%sin %s %s;' % (flat, typ, name))
        vout.append('%sout %s %s;' % (flat, typ, name))
        vset.append('%s = %s;' % (name, VARYING_SOURCES[name]))
    src = strip_block(strip_block(src, 'void vertex()'), 'void fragment()')
    parts = [body('game/shaders/common.gdshaderinc'), body('game/shaders/night.gdshaderinc'), src]
    out = []
    for ln in '\n'.join(parts).split('\n'):
        st = ln.strip()
        if st.startswith(('shader_type', 'render_mode', '#include', 'varying ')) or not st:
            continue
        um = re.match(r'(?:global\s+)?uniform\s+(\w+)\s+(\w+)\s*(?::[^=;]*)?(?:=\s*([^;]+))?;', st)
        if um:
            typ, name, val = um.groups()
            if name in VIEWER_UNIFORMS:
                continue
            if val is None:
                val = {'float': '0.0', 'int': '0'}.get(typ, typ + '(0.0)')
            out.append('const %s %s = %s;' % (typ, name, val))
            continue
        out.append(ln)
    # The viewer uses the legacy glass path, like its previous glass_mode default of zero.
    glsl = ('#define BUILDING_LITE\n#define TIME uTime\n#define PI 3.14159265359\n#define TAU 6.28318530718\n' + NIGHT_UNIFORMS
            + '\n'.join(vin) + '\nvec3 nW;\n'
            # The game's world-normal varying is the viewer's nW everywhere, helper functions too (palace_night
            # reads it outside fragment(), #1622: the viewer shader stopped compiling on 16 Dec).
            + '#define world_n nW\nvec3 ALBEDO;\nvec3 EMISSION;\nfloat ROUGHNESS;\nfloat SPECULAR;\nfloat METALLIC;\n'
            + 'vec2 city_light_at(vec2 xz) { return vec2(0.0); }\n'
            + '\n'.join(out) + '\nvoid game_surface() {\n\tEMISSION = vec3(0.0);' + frag_body + '\n}\n')
    # Names Godot's shader language allows but GLSL ES reserves.
    glsl = re.sub(r'\b(patch|sample|input|output|filter|active|common|partition|resource|buffer|shared|half|fixed|long|short|'
                  r'double|class|union|enum|this|interface|external|template|cast|namespace|using|goto|typedef|sizeof|asm|'
                  r'inline|noinline|volatile|public|static|extern|superp|unsigned|subroutine)\b', r'\1_', glsl)
    return {'frag': re.sub(r'\n\s*\n', '\n', glsl), 'vout': '\n'.join(vout), 'vset': ' '.join(vset)}


def viewer_html():
    """tools/model_viewer.html with the ported building shader filled in (no Godot needed)."""
    with open(os.path.join(ROOT, 'tools', 'model_viewer.html'), encoding='utf-8') as f:
        html = f.read()
    gs = game_shader()
    for mark, text in (('/*GAME_SHADER*/', gs['frag']), ('/*GAME_VARYINGS*/', gs['vout']), ('/*GAME_VARYINGS_SET*/', gs['vset'])):
        html = html.replace(mark, text.replace('\\', '\\\\').replace('`', ''))
    return html


def check_viewer_shader(html):
    """Compile the viewer's two shaders as WebGL2 (GLSL ES 3.00) with glslangValidator, with the prelude
    three.js adds: a game shader edit the port cannot carry fails here, not as an empty model on the site.
    Returns error text, '' when both compile, None when glslangValidator is missing."""
    import shutil
    import tempfile
    tool = shutil.which('glslangValidator')
    if not tool:
        return None
    vs = re.search(r'vertexShader:`(.*?)`', html, re.S).group(1)
    fs = re.search(r'fragmentShader:`(.*?)`', html, re.S).group(1)
    pre = ('#version 300 es\nprecision highp float;\nprecision highp int;\nuniform mat4 modelMatrix, viewMatrix, '
           'projectionMatrix;\nuniform vec3 cameraPosition;\n')
    vpre = pre + 'in vec3 position;\nin vec2 uv;\n'
    errs = []
    with tempfile.TemporaryDirectory() as d:
        for name, text in (('v.vert', vpre + vs), ('f.frag', pre + fs)):
            path = os.path.join(d, name)
            with open(path, 'w') as f:
                f.write(text)
            r = subprocess.run([tool, path], capture_output=True, text=True)
            if r.returncode:
                errs.append(name + ':\n' + '\n'.join(r.stdout.split('\n')[:12]))
    return '\n'.join(errs)


def open_prs():
    """Open pull requests (number, title, branch) through `gh api`; [] when gh is missing or offline."""
    try:
        out = subprocess.run(['gh', 'api', 'repos/LubomirOlshansky/HotelWarszawianka/pulls?state=open&per_page=100'],
                             capture_output=True, text=True, timeout=60)
        return [{'n': p['number'], 'title': p['title'], 'url': p['html_url'], 'branch': p['head']['ref']}
                for p in json.loads(out.stdout)]
    except Exception:
        return []


# The viewer is public (models.aroundwarsaw.app): what must never be in it. Google imagery and our reference
# photos stay in the gitignored refs/ (the Google imagery rule), keys stay out of files, and so do home paths.
LEAK = re.compile(
    rb'(?P<reference>refs/|3dtiles|streetview)|(?P<absolute_path>/Users/|/home/|/mnt/)'
    rb'|(?P<credential>AIza[0-9A-Za-z_-]{20,}|ghp_[0-9A-Za-z]{20,}|sk-[0-9A-Za-z]{20,})', re.I)


def guard(out_dir, skip=('TRACKER.md', 'sites.json')):
    """Require a readable viewer and report private data by relative file name and category."""
    found = []
    required = {'index.html', 'data.json'}

    def walk_error(error):
        found.append(f'{os.path.relpath(error.filename or out_dir, out_dir)}: cannot scan viewer directory')

    for base, _, files in os.walk(out_dir, onerror=walk_error):
        for name in files:
            if name in skip:
                continue
            p = os.path.join(base, name)
            rel = os.path.relpath(p, out_dir)
            if not os.path.isfile(p):
                found.append(f'{rel}: cannot read viewer file')
                continue
            try:
                with open(p, 'rb') as f:
                    data = f.read()
                if name.endswith('.txt') and name.startswith('p'):
                    data = gzip.decompress(base64.b64decode(data))
            except (OSError, ValueError, EOFError, zlib.error):
                found.append(f'{rel}: cannot read viewer file')
                continue
            required.discard(rel)
            for m in LEAK.finditer(data):
                found.append(f'{rel}: {m.lastgroup} [redacted]')
    found.extend(f'{name}: required viewer file missing or unreadable' for name in sorted(required))
    return found


def viewer(t, out_dir, bins, blocks, prs, only, text_packs=False, map_path=''):
    import status_page
    if bins is not None:
        if not bins or not os.path.isdir(bins):
            raise SystemExit(f'model_tracker: --bins must name a dump directory: {bins!r}')
    else:
        if os.environ.get('CI') and not os.path.exists(os.path.join(ROOT, 'game', 'map', 'lod2.bin')):
            raise SystemExit('model_tracker: game/map/lod2.bin is missing (tools/map_pack.py fetch): the skins and '
                             'photo fronts would ship without their buildings')
        bins = os.path.join(ROOT, 'build', 'models_bins')
        godot = os.environ.get('GODOT', 'godot')
        cmd = [godot, '--headless', '--path', os.path.join(ROOT, 'game'), '--script', 'res://tools/export_sites.gd',
               '--quit-after', '600', '--', '--nosave', '--dump=' + bins] + (['--only=' + only] if only else [])
        print('running', ' '.join(cmd))
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL)
    sites = {s['key']: s for s in t['sites']}
    want = set(only.split(',')) if only else None
    models, packs = {}, []
    fronts = {'pf_' + str(d['id']): d for d in json.loads(read('game/data/photo_fronts.json'))}
    for s in t['sites']:
        if s['kind'] == 'block' and not blocks:
            continue
        if want and s['key'] not in want:
            continue
        p = os.path.join(bins, s['key'] + '.bin')
        if not os.path.isfile(p):
            continue
        extra = None
        if s['key'] in fronts and not lod2_tail(p):
            # A photo front with no LoD2 building in its dump (the city draws its OSM outline): a plain mass.
            d = fronts[s['key']]
            top_h = max((float(f.get('h', 0)) for f in d.get('fronts', [])), default=0.0)
            extra = lambda lo, hi, d=d, top_h=top_h: mass_tris(d['outline'], lo, max(hi - 0.6, lo + top_h - 0.6),
                                                             d.get('wall', '#cfc8bb'), d.get('roof', '#6c6a66'))
        glb, tris, y0 = glb_from_bin(p, s['x'], s['z'], extra)
        # Packs of about 1 MB (an artifact holds at most 511 files): glb/pN-HASH.bin, sliced by offset.
        if not packs or len(packs[-1]) + len(glb) > PACK_BYTES:
            packs.append(bytearray())
        models[s['key']] = {'tris': tris, 'kb': round(len(glb) / 1024), 'x': s['x'], 'z': s['z'], 'y0': y0,
                            'p': len(packs) - 1, 'o': len(packs[-1]), 'n': len(glb)}
        packs[-1] += glb
    if not models:
        raise SystemExit(f'model_tracker: no eligible model dumps in {bins!r}')
    total = sum(len(b) for b in packs)
    if not only and total > MAX_GLB_BYTES:
        raise SystemExit('model_tracker: the GLB packs are %.1f MB, over the %.0f MB ceiling (MAX_GLB_BYTES): '
                         'shrink the models or raise it on purpose' % (total / 1e6, MAX_GLB_BYTES / 1e6))
    # Each pack is named by its content (pN-HASH): a browser holding last build's pack under the same
    # name sliced it at this build's offsets ("Could not load the model file", F 8 Dec), and the packs
    # are cached for an hour. A changed pack is a new URL; an unchanged one stays cached.
    pack_names = [f'p{i}-{hashlib.sha256(b).hexdigest()[:10]}' for i, b in enumerate(packs)]
    rows = t['rows']
    if prs:
        for pr in open_prs():
            title_toks = set(norm(pr['title']).split())
            qrows = set()
            m = re.search(r'\brows? ((?:\d+(?:, | and |, and )?)+)', pr['title'])
            if m:
                qrows = set(re.findall(r'\d+', m.group(1)))
            for r in rows:
                if r['status'] == 'done':
                    continue
                hit = r['id'].startswith('queue-') and r['id'][6:] in qrows
                for part in parts_of(r['name']):
                    toks = set(norm(part).split())
                    if len(toks) >= 2 and toks <= title_toks:
                        hit = True
                if hit:
                    r['status'] = 'in_pr'
                    r['pr'] = [pr['n'], pr['title'], pr['url']]
    # The map under the dots: main's centrum.json, or another one (--map=PATH, a map still in a pull request).
    data = json.loads(open(map_path, encoding='utf-8').read() if map_path else read('game/map/centrum.json'))
    layers = status_page.map_layers(data)
    blocks_xy = [[round(s['x']), round(s['z'])] for s in t['sites'] if s['kind'] == 'block']
    payload = {'packs': 'txt' if text_packs else 'bin', 'pack_names': pack_names, 'rows': rows, 'models': models, 'status': STATUS, 'kinds': KIND_LABEL, 'map': layers,
               'blocks': blocks_xy, 'repo': REPO_URL}
    for r in rows:
        # The site is public: a note's working-copy folder (refs/...) or project-files path is not shown.
        for f in ('note', 'next'):
            r[f] = re.sub(r'`?(?:refs|/mnt)/[^\s`;,)]*`?', 'reference photos', r.get(f) or '')
        r['glb'] = [k for k in r['keys'] if k in models]
        r['area'] = round(sum(sites[k]['w'] * sites[k]['d'] for k in r['keys'] if k in sites))
    html = viewer_html()
    bad = check_viewer_shader(html)
    if bad:
        raise SystemExit('model_tracker: the viewer\'s port of building.gdshader does not compile as WebGL2:\n' + bad)
    if bad is None:
        if os.environ.get('CI'):
            raise SystemExit('model_tracker: glslangValidator is missing (apt-get install glslang-tools): the viewer shader must be compiled before a deploy')
        print('model_tracker: glslangValidator not found, the viewer shader is not compiled here')

    pack_dir = os.path.join(out_dir, 'glb')
    if os.path.islink(pack_dir):
        raise SystemExit('model_tracker: glb must be a real directory in the viewer output')
    os.makedirs(pack_dir, exist_ok=True)
    suffix = '.txt' if text_packs else '.bin'
    current_packs = {name + suffix for name in pack_names}
    for name, b in zip(pack_names, packs):
        path = os.path.join(pack_dir, name + suffix)
        if os.path.islink(path):
            safe_rmtree(path, out_dir)
        with open(path, 'wb') as f:
            # An artifact serves no binary files: gzip, then base64 in a .txt (the page un-gzips natively).
            f.write(base64.b64encode(gzip.compress(bytes(b), 9, mtime=0)) if text_packs else b)
    with open(os.path.join(out_dir, 'index.html'), 'w', encoding='utf-8') as f:
        f.write(html)
    with open(os.path.join(out_dir, 'data.json'), 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, separators=(',', ':'))
    with os.scandir(pack_dir) as entries:
        obsolete = [old.path for old in entries if old.name not in current_packs
                    and PACK_FILE.fullmatch(old.name) and (old.is_symlink() or old.is_file())]
    for path in obsolete:
        safe_rmtree(path, out_dir)
    leaks = guard(out_dir)
    if leaks:
        raise SystemExit('model_tracker: the viewer would publish what it must not:\n  ' + '\n  '.join(leaks))
    print('model_tracker: viewer in %s, %d models in %d packs, %.1f MB of GLB' % (out_dir, len(models), len(packs), total / 1e6))


def main(argv):
    opts = dict(a[2:].split('=', 1) if '=' in a else (a[2:], '') for a in argv if a.startswith('--'))
    if 'guard' in opts:
        leaks = guard(opts['guard'] or os.path.join(ROOT, 'build', 'models'), skip=())
        for x in leaks:
            print('  ' + x)
        print('model_tracker guard: %s' % ('%d problem(s)' % len(leaks) if leaks else 'OK'))
        return 1 if leaks else 0
    if 'shader' in opts:
        # The viewer's shader port alone (no Godot, ~1 s): a building.gdshader edit the port cannot carry
        # fails the pull request's quick job, not the nightly deploy days later (week review, 20 Dec).
        bad = check_viewer_shader(viewer_html())
        if bad is None:
            print('viewer shader: SKIP (glslangValidator missing: apt-get install glslang-tools)')
            return 1 if os.environ.get('CI') else 0
        print('viewer shader: ' + ('FAIL\n' + bad if bad else 'OK (building.gdshader port compiles as WebGL2)'))
        return 1 if bad else 0
    t = build(opts.get('sites'))
    text = write_md(t)
    probs = coverage(t)
    if 'check' in opts:
        if probs:
            print('tracker: %d problem(s)' % len(probs))
            for p in probs:
                print('  ' + p)
            return 1
        print('tracker: OK (%d places, %d built)' % (len(t['rows']), sum(1 for r in t['rows'] if r['status'] == 'done')))
        return 0
    md = opts.get('md') or OUT_MD
    if 'viewer' in opts:
        out_dir = opts['viewer'] or os.path.join(ROOT, 'build', 'models')
        viewer(t, out_dir, opts.get('bins'), 'blocks' in opts, 'prs' in opts, opts.get('only', ''), 'text-packs' in opts, opts.get('map', ''))
        text = write_md(t)  # after --prs marked the rows in a pull request
        md = os.path.join(out_dir, 'TRACKER.md')
    os.makedirs(os.path.dirname(os.path.abspath(md)), exist_ok=True)
    with open(md, 'w', encoding='utf-8') as f:
        f.write(text)
    for p in probs:
        print('  ' + p)
    print('model_tracker: wrote %s, %d places' % (os.path.relpath(md, ROOT), len(t['rows'])))
    return 1 if probs else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
