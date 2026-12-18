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
const LOW = process.argv.includes('--low');  // --only=floor,office,rider,chair: just those parts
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
  // The floor's moving pieces are handed to the exporter, which writes them apart from the flattened floor.
  'src/world.js': [
    [' return function updateWorld(time,riders,state,badgeUntil=0){', ' globalThis.__dyn={glassDoor,lamp,director,speaker,sculpture,revolve,flicker,jammed0:jammed[0],jammed1:jammed[1]}\n return function updateWorld(time,riders,state,badgeUntil=0){'],
  ],
  // The lift lobby (the menu's room): its scene and sliding doors are handed to the exporter.
  'src/lift.js': [
    [' return (r,t,dt,opts,opening)=>{', ' globalThis.__lobby={scene,doors}\n return (r,t,dt,opts,opening)=>{'],
  ],
  // A rider's joints get names, so the native rig (game/scripts/chair3d/rider_rig.gd) finds and poses them.
  'src/rider.js': [
    [' // Collapse adjacent solid parts', " body.name='body';axle.name='axle';seat.name='seat';torso.name='torso';head.name='head';eyes.name='eyes';" +
      "pupils.name='pupils';brows.name='brows';mouth.name='mouth';tail.name='tail';locks.name='locks';briefcase.name='briefcase';" +
      "screenLid.name='screenLid';badge.name='badge';necktie.name='necktie';silk.name='silk';belly.name='belly';bag.name='bag';" +
      "fabric.name='fabric';for(const l of legs){const k=l.s<0?'L':'R';l.thigh.name='thigh'+k;l.shin.name='shin'+k;l.foot.name='foot'+k}" +
      "for(const a of arms){const k=a.s<0?'L':'R';a.arm.name='arm'+k;a.elbow.name='elbow'+k;a.hand.name='hand'+k}" +
      "casters.forEach((c,i)=>{c.pivot.name='pivot'+i;c.spin.name='spin'+i});\n // Collapse adjacent solid parts"],
    ['many.castShadow=!low;many.receiveShadow=!low;many.boundingSphere', "many.name='caster_'+key;many.castShadow=!low;many.receiveShadow=!low;many.boundingSphere"],
    ['proxy.visible=false', "proxy.visible=false;proxy.name='proxy'"],
  ],
};
const entry = readFileSync(new URL('./export_entry.js', import.meta.url), 'utf8');
const bundle = await build({stdin: {contents: entry, resolveDir: REF, loader: 'js'}, bundle: true, write: false, format: 'iife',
  target: 'es2022', loader: {'.mp3': 'dataurl', '.bin': 'binary', '.gz': 'binary'},
  plugins: [{name: 'patch', setup(b) {
    b.onLoad({filter: /src\/(office|rider|world|lift)\.js$/}, a => {
      const key = 'src/' + a.path.split('/').pop();
      let s = readFileSync(a.path, 'utf8');
      for (const [from, to] of patches[key]) {
        if (!s.includes(from)) throw Error(key + ' patch not found: ' + from);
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
const ONLY = (process.argv.find(a => a.startsWith('--only=')) || '').slice(7);
await page.addScriptTag({content: 'globalThis.__low=' + LOW + ';globalThis.__only=' + JSON.stringify(ONLY) + ';'});
await page.addScriptTag({content: bundle.outputFiles[0].text});
const parts = await page.evaluate(async () => await globalThis.exportParts());
mkdirSync(OUT, {recursive: true});
for (const [name, b64] of Object.entries(parts)) {
  const bytes = Buffer.from(b64, 'base64');
  // A part ending in `_inst` is the placement list of a part's shared pieces (JSON), not a glb.
  writeFileSync(join(OUT, name + (name.endsWith('_inst') ? '.json' : '.glb')), bytes);
  console.log(name + '.glb', bytes.length, 'bytes');
}
await browser.close();
