#!/usr/bin/env python3
"""Exercise viewer builds and the privacy guard with synthetic dumps (verify step tracker).

Usage: python3 -I tools/check_model_tracker.py
"""
import contextlib
import io
import json
from pathlib import Path
import struct
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import model_tracker as tracker  # noqa: E402
from safe_rm import safe_rmtree  # noqa: E402


class ViewerTests(unittest.TestCase):
    def setUp(self):
        scratch = Path(tempfile.mkdtemp())
        self.addCleanup(safe_rmtree, scratch, scratch.parent)
        self.out = scratch / 'models[1]'
        self.bins = scratch / 'bins'
        self.bins.mkdir()
        triangle = struct.pack('<I9f12B3f', 3, 0, 0, 0, 1, 0, 0, 0, 1, 0, *([190] * 12), 0, 0, 0)
        (self.bins / 'site.bin').write_bytes(triangle)
        self.map = scratch / 'map.json'
        self.map.write_text(json.dumps(dict.fromkeys(('roads', 'areas', 'buildings', 'bounds', 'outside'), [])))
        self.site = {'key': 'site', 'kind': 'model', 'x': 0, 'z': 0}
        self.enterContext(patch.object(tracker, 'viewer_html', return_value='<html></html>'))
        self.enterContext(patch.object(tracker, 'check_viewer_shader', return_value=''))
        self.enterContext(contextlib.redirect_stdout(io.StringIO()))

    def build(self, bins=None, only='', text_packs=False):
        tracker.viewer({'sites': [self.site], 'rows': []}, self.out, self.bins if bins is None else bins,
                       False, False, only, text_packs=text_packs, map_path=self.map)

    def snapshot(self):
        return {p.relative_to(self.out): p.read_bytes() for p in self.out.rglob('*') if p.is_file()}

    def test_cleanup_only_removes_generated_packs_from_literal_output(self):
        self.build()
        sibling = self.out.with_name('models1') / 'glb'
        sibling.mkdir(parents=True)
        sibling_pack = sibling / 'p0-abcdef1234.bin'
        sibling_pack.write_bytes(b'sibling')
        own_file = self.out / 'glb' / 'keep.txt'
        own_file.write_bytes(b'keep')
        stale = next((self.out / 'glb').glob('*.bin'))
        self.build(text_packs=True)
        self.assertTrue(sibling_pack.is_file(), 'rebuild deleted a sibling pack')
        self.assertTrue(own_file.is_file(), 'rebuild deleted an unrelated file')
        self.assertFalse(stale.exists(), 'the obsolete binary pack survived a text-pack rebuild')
        self.assertTrue(list((self.out / 'glb').glob('p*.txt')))

    def test_guard_reports_category_without_echoing_match(self):
        self.build()
        # Exercise the real pattern with a synthetic marker without putting it on disk.
        marker = 'sk-' + '0' * 20
        builtin_open = open

        def open_fixture(path, *args, **kwargs):
            if Path(path) == self.out / 'data.json':
                return io.BytesIO(json.dumps({'test': marker}).encode())
            return builtin_open(path, *args, **kwargs)

        output = io.StringIO()
        with patch.object(tracker, 'open', open_fixture, create=True), contextlib.redirect_stdout(output):
            self.assertEqual(tracker.main([f'--guard={self.out}']), 1)
        self.assertTrue(marker not in output.getvalue(), 'guard diagnostic echoed the matched text')
        self.assertIn('data.json: credential', output.getvalue())

    def test_oversized_full_rebuild_preserves_existing_viewer(self):
        self.build()
        before = self.snapshot()
        with patch.object(tracker, 'MAX_GLB_BYTES', 1):
            with self.assertRaisesRegex(SystemExit, 'ceiling'):
                self.build(text_packs=True)
            self.assertEqual(self.snapshot().keys(), before.keys(), 'rejected rebuild changed the files')
            self.assertTrue(self.snapshot() == before, 'rejected rebuild changed file contents')
            self.build(only='site', text_packs=True)

    def test_missing_or_ineligible_dumps_preserve_existing_viewer(self):
        self.build()
        before = self.snapshot()
        empty = self.bins / 'empty'
        empty.mkdir()
        for bins, only in ((self.bins / 'missing', ''), (empty, ''), (self.bins, 'other')):
            with self.subTest(dumps=bins.name, only=only):
                with self.assertRaisesRegex(SystemExit, 'dump'):
                    self.build(bins, only)
                self.assertTrue(self.snapshot() == before, 'rejected rebuild changed the viewer')

    def test_guard_refuses_missing_empty_or_partial_site(self):
        cases = (None, (), ('index.html',), ('data.json',), ('index.html', 'data.json'))
        for i, files in enumerate(cases):
            with self.subTest(files=files):
                out = self.out.with_name(f'guard-case-{i}')
                if files is not None:
                    out.mkdir()
                    for name in files:
                        (out / name).write_text('fixture')
                self.assertEqual(tracker.main([f'--guard={out}']), 0 if files and len(files) == 2 else 1)
        self.out.mkdir()
        (self.out / 'index.html').write_text('fixture')
        (self.out / 'data.json').symlink_to('missing.json')
        self.assertEqual(tracker.main([f'--guard={self.out}']), 1)


if __name__ == '__main__':
    result = unittest.TextTestRunner().run(unittest.defaultTestLoader.loadTestsFromTestCase(ViewerTests))
    print('tracker viewer: ' + ('OK' if result.wasSuccessful() else 'FAIL'))
    sys.exit(not result.wasSuccessful())
