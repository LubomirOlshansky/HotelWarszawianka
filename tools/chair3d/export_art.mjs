// Export Circle Back's art (F's own models, textures and lettering, authorised in the assignment) as static
// glTF for the native 3D floor. Run from anywhere with the pinned reference checkout (41370c6) that has
// `npm install` done and a Playwright Chromium:
//   node tools/chair3d/export_art.mjs REFDIR OUTDIR [--low]   (--low: the reference's own low-detail build)
// It bundles the reference's art builders (world, office, props, skyline, riders) with esbuild, runs them
// in headless Chromium, flattens every instanced batch into merged meshes binned by track distance (so
// Godot can cull them), and writes one .glb per part. No game logic is exported: the native race never
// reads these files for collisions (furniture.gd and panels own that), only to draw.
import {resolve, join} from 'node:path';
import {writeFileSync, mkdirSync, readFileSync} from 'node:fs';
import {createRequire} from 'node:module';
const LOW = process.argv.includes('--low');
const [REF, OUT] = process.argv.slice(2).filter(a => !a.startsWith('--')).map(p => resolve(p));
if (!REF || !OUT) { console.error('usage: node export_art.mjs REFDIR OUTDIR'); process.exit(2); }
const need = createRequire(join(REF, 'package.json'));
const {build} = need('esbuild');
const {chromium} = need('playwright');

// The office redraws only what is near the player, at a level of detail by distance. For a static export
// every object is drawn once at full detail, and the instance buffers are made large enough.
const patches = {
  'src/office.js': [
    ['if(ds < -15 || ds>Math.max(range,low?70:98))return false', 'if(globalThis.__exportAll!==true&&(ds < -15 || ds>Math.max(range,low?70:98)))return false'],
    ['mid=ds<(low?21:34)', 'mid=globalThis.__exportAll===true||ds<(low?21:34)'],
    ['close=ds<(low?11:18)', 'close=globalThis.__exportAll===true||ds<(low?11:18)'],
    ['batch(new T.BoxGeometry(),15800)', 'batch(new T.BoxGeometry(),400000)'],
    ['batch(new T.SphereGeometry(.5,low?7:9,low?5:7),5100)', 'batch(new T.SphereGeometry(.5,low?7:9,low?5:7),200000)'],
    ['batch(new T.CylinderGeometry(.5,.5,1,low?7:10),5200)', 'batch(new T.CylinderGeometry(.5,.5,1,low?7:10),200000)'],
    ['batch(new T.CylinderGeometry(.54,.42,1,9),950)', 'batch(new T.CylinderGeometry(.54,.42,1,9),40000)'],
    ['batch(new T.BoxGeometry(),174,glazed)', 'batch(new T.BoxGeometry(),8000,glazed)'],
    ['batch(new T.PlaneGeometry(1,1).rotateX(-half),600,shade)', 'batch(new T.PlaneGeometry(1,1).rotateX(-half),20000,shade)'],
    ['batch(v,280,printed)', 'batch(v,8000,printed)'],
  ],
};
const entry = readFileSync(new URL('./export_entry.js', import.meta.url), 'utf8');
const bundle = await build({stdin: {contents: entry, resolveDir: REF, loader: 'js'}, bundle: true, write: false, format: 'iife',
  target: 'es2022', loader: {'.mp3': 'dataurl', '.bin': 'binary', '.gz': 'binary'},
  plugins: [{name: 'patch', setup(b) {
    b.onLoad({filter: /src\/office\.js$/}, a => {
      let s = readFileSync(a.path, 'utf8');
      for (const [from, to] of patches['src/office.js']) {
        if (!s.includes(from)) throw Error('office.js patch not found: ' + from);
        s = s.replace(from, to);
      }
      return {contents: s, loader: 'js'};
    });
  }}]});
const browser = await chromium.launch({args: ['--use-angle=metal', '--ignore-gpu-blocklist']});
const page = await browser.newPage();
page.on('console', m => console.log('page:', m.text().slice(0, 300)));
page.on('pageerror', e => console.log('page error:', e.message));
await page.setContent('<html><body></body></html>');
await page.addScriptTag({content: 'globalThis.__low=' + LOW + ';'});
await page.addScriptTag({content: bundle.outputFiles[0].text});
const parts = await page.evaluate(async () => await globalThis.exportParts());
mkdirSync(OUT, {recursive: true});
for (const [name, b64] of Object.entries(parts)) {
  const bytes = Buffer.from(b64, 'base64');
  writeFileSync(join(OUT, name + '.glb'), bytes);
  console.log(name + '.glb', bytes.length, 'bytes');
}
await browser.close();
