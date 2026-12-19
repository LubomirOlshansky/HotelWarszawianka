// Runs inside headless Chromium (bundled by export_art.mjs with the reference checkout as resolveDir).
// Builds the reference's art, flattens it and returns {name: base64 glb}.
const LOW = globalThis.__low === true;
import * as T from 'three';
import {GLTFExporter} from 'three/examples/jsm/exporters/GLTFExporter.js';
import {createWorld} from './src/world.js';
import {createProps} from './src/props.js';
import {createOffice} from './src/office.js';
import {createWarsaw} from './src/warsaw.js';
import {LAYOUT} from './src/office-layout.js';
import {createRider} from './src/rider.js';
import {lobby} from './src/lift.js';
import {at, wrap, L} from './src/track.js';

const CHUNK = 24;            // metres of track per culling chunk
const samples = [];
for (let s = 0; s < L; s += 1) { const a = at(s, 0); samples.push([s, a.x, a.z]); }
/** The track distance nearest to a floor point (brute force over 1 m samples, coarse is enough to bin). */
function nearestS(x, z) {
  let best = 0, bd = Infinity;
  for (const [s, sx, sz] of samples) { const d = (sx - x) ** 2 + (sz - z) ** 2; if (d < bd) { bd = d; best = s; } }
  return best;
}
const chunkOf = (x, z) => Math.floor(wrap(nearestS(x, z)) / CHUNK);

/** Copies `geo` transformed by `m`, with every vertex coloured `col` times its own colour. */
function bakeInstance(geo, m, col, out) {
  const p = geo.attributes.position, n = geo.attributes.normal, c = geo.attributes.color, uv = geo.attributes.uv;
  const nm = new T.Matrix3().getNormalMatrix(m), v = new T.Vector3(), base = out.p.length / 3;
  for (let i = 0; i < p.count; i++) {
    v.fromBufferAttribute(p, i).applyMatrix4(m); out.p.push(v.x, v.y, v.z);
    if (n) { v.fromBufferAttribute(n, i).applyMatrix3(nm).normalize(); out.n.push(v.x, v.y, v.z); } else out.n.push(0, 1, 0);
    const r = c ? c.getX(i) : 1, g = c ? c.getY(i) : 1, b = c ? c.getZ(i) : 1;
    out.c.push(r * col.r, g * col.g, b * col.b);
    if (uv) out.uv.push(uv.getX(i), uv.getY(i)); else out.uv.push(0, 0);
  }
  const idx = geo.index;
  const count = idx ? idx.count : p.count;
  // A negative determinant mirrors the triangle: keep the winding facing out.
  const flip = m.determinant() < 0;
  for (let i = 0; i < count; i += 3) {
    const a = idx ? idx.getX(i) : i, b = idx ? idx.getX(i + 1) : i + 1, cc = idx ? idx.getX(i + 2) : i + 2;
    if (flip) out.i.push(base + a, base + cc, base + b); else out.i.push(base + a, base + b, base + cc);
  }
}
function toMesh(buf, material, name) {
  const g = new T.BufferGeometry();
  g.setAttribute('position', new T.Float32BufferAttribute(buf.p, 3));
  g.setAttribute('normal', new T.Float32BufferAttribute(buf.n, 3));
  // Colours as normalised bytes (a quarter of the floats' size; glTF allows UNSIGNED_BYTE COLOR_0).
  const bytes = new Uint8Array(buf.c.length);
  for (let i = 0; i < buf.c.length; i++) bytes[i] = Math.max(0, Math.min(255, Math.round(Math.pow(Math.min(1, buf.c[i]), 1) * 255)));
  g.setAttribute('color', new T.BufferAttribute(bytes, 3, true));
  if (material.map) g.setAttribute('uv', new T.Float32BufferAttribute(buf.uv, 2));
  g.setIndex(buf.i);
  const mat = material.clone(); mat.vertexColors = true;
  const mesh = new T.Mesh(g, mat); mesh.name = name;
  return mesh;
}
const newBuf = () => ({p: [], n: [], c: [], uv: [], i: []});
const materialName = m => (m.type === 'MeshBasicMaterial' ? 'unlit' : 'lit') + (m.transparent ? '_alpha' : '') + (m.map ? '_tex' : '') + '_' + m.uuid.slice(0, 6);

/**
 * Flattens everything visible under `root` into meshes grouped by (bin, material); `binOf(x, y, z)` names
 * the bin of a piece by its centre (null: one bin). `frame` (Matrix4) re-expresses the result in a local frame.
 */
function flatten(root, binOf, frame = null, shared = null) {
  root.updateMatrixWorld(true);
  const inv = frame ? frame.clone().invert() : new T.Matrix4();
  const bins = new Map(), keep = [];
  const add = (bin, mat, geo, m, col) => {
    const key = bin + '|' + mat.uuid;
    if (!bins.has(key)) bins.set(key, {bin, mat, buf: newBuf()});
    bakeInstance(geo, m, col, bins.get(key).buf);
  };
  const white = new T.Color(1, 1, 1), tmp = new T.Matrix4(), centre = new T.Vector3();
  root.traverseVisible(o => {
    if (o.isSprite || o.isLight || o.isLine || o.isPoints) return;
    if (o.isInstancedMesh) {
      const mats = [o.material].flat();
      // `shared` (the download diet): a piece repeated SHARE_MIN times or more is kept once as a prototype
      // plus its placements; stage.gd bakes the same chunk meshes from them when the floor loads.
      if (shared && o.count >= SHARE_MIN) {
        const key = o.geometry.uuid + '|' + mats[0].uuid;
        if (!shared.protos.has(key)) {
          const buf = newBuf();
          bakeInstance(o.geometry, new T.Matrix4(), white, buf);
          const mesh = toMesh(buf, mats[0], 'proto_' + shared.protos.size);
          mesh.userData.material = materialName(mats[0]);
          shared.protos.set(key, mesh);
        }
        const proto = shared.protos.get(key).name, mat = materialName(mats[0]);
        for (let j = 0; j < o.count; j++) {
          o.getMatrixAt(j, tmp); tmp.premultiply(o.matrixWorld).premultiply(inv);
          centre.setFromMatrixPosition(tmp);
          const col = o.instanceColor ? new T.Color().fromBufferAttribute(o.instanceColor, j) : white;
          const bin = binOf ? binOf(centre.x, centre.y, centre.z) : 'all';
          shared.list.push([proto, String(bin), mat, Array.from(tmp.elements).map(v => +v.toFixed(5)), [col.r, col.g, col.b].map(v => +v.toFixed(4))]);
        }
        return;
      }
      for (let j = 0; j < o.count; j++) {
        o.getMatrixAt(j, tmp); tmp.premultiply(o.matrixWorld).premultiply(inv);
        centre.setFromMatrixPosition(tmp);
        const col = o.instanceColor ? new T.Color().fromBufferAttribute(o.instanceColor, j) : white;
        add(binOf ? binOf(centre.x, centre.y, centre.z) : 'all', mats[0], o.geometry, tmp, col);
      }
    } else if (o.isMesh) {
      const m = o.matrixWorld.clone().premultiply(inv);
      const geo = o.geometry.index || o.geometry.attributes.position.count < 200000 ? o.geometry : o.geometry;
      const mat = [o.material].flat()[0];
      if (o.geometry.groups && o.geometry.groups.length > 1) { keep.push([o, m]); return; }
      o.geometry.computeBoundingSphere();
      centre.copy(o.geometry.boundingSphere.center).applyMatrix4(m);
      add(binOf && o.geometry.boundingSphere.radius < CHUNK ? binOf(centre.x, centre.y, centre.z) : 'wide', mat, geo, m, white);
    }
  });
  const out = new T.Group();
  for (const {bin, mat, buf} of bins.values()) {
    if (!buf.i.length) continue;
    let g = out.getObjectByName(String(bin));
    if (!g) { g = new T.Group(); g.name = String(bin); out.add(g); }
    g.add(toMesh(buf, mat, materialName(mat)));
  }
  for (const [o, m] of keep) { const c = o.clone(); c.matrixAutoUpdate = false; c.matrix.copy(m); c.name = 'multi_' + o.name; out.add(c); }
  return out;
}
const SHARE_MIN = 3;
/** The shared pieces of a flatten: their prototypes as a group named `protos`, and the placements as JSON. */
async function sharedParts(shared) {
  const g = new T.Group(); g.name = 'protos';
  for (const m of shared.protos.values()) g.add(m);
  return {protos: g, list: btoa(unescape(encodeURIComponent(JSON.stringify(shared.list))))};
}
const binFloor = (x, y, z) => (y < -0.02 ? 'reflect_' : 'chunk_') + chunkOf(x, z);

async function glb(object) {
  const exporter = new GLTFExporter();
  const scene = new T.Scene(); scene.add(object);
  const data = await exporter.parseAsync(scene, {binary: true, onlyVisible: true, maxTextureSize: 1024});
  const bytes = new Uint8Array(data); let s = '';
  for (let i = 0; i < bytes.length; i += 0x8000) s += String.fromCharCode.apply(null, bytes.subarray(i, i + 0x8000));
  return btoa(s);
}
function fakeRace(props, s = 0) {
  const riders = Array.from({length: 8}, (_, i) => ({id: i, slot: i, s: s - i * 2.2, x: i % 2 ? 1.05 : -1.05, v: 0, y: 0, lap: 1, rank: i + 1, human: i === 0, drifting: false}));
  return {riders, time: 0, props, debris: []};
}

globalThis.exportParts = async () => {
  const out = {};
  const only = globalThis.__only || '';
  // 1. The floor: shell, finishes, glass, lighting fixtures, archives and the skyline.
  if (!only || only.includes('floor')) {
    const scene = new T.Scene();
    const update = createWorld(T, scene, LOW);
    createProps(T, scene, LOW);
    const sky = createWarsaw(T, scene, LOW);
    const race = fakeRace([]);
    update(0, race.riders, 'race', 0);
    const cam = new T.PerspectiveCamera(53, 16 / 9, .035, 225); cam.position.set(0, 1.4, 3);
    sky(cam, 'race', 0, 16 / 9);
    // The moving pieces (the boardroom's sliding glass door and its lamp, the director and the speaker, the
    // atrium sculpture, the revolving planter, the flickering board, the two jammed paper stacks): each in
    // its own frame under a node of its name, for stage.gd to move.
    const dyn = new T.Group();
    scene.updateMatrixWorld(true);
    for (const [name, o] of Object.entries(globalThis.__dyn || {})) {
      if (!o) continue;
      const holder = new T.Group(); holder.name = name;
      o.matrixWorld.decompose(holder.position, holder.quaternion, holder.scale);
      const was = o.visible; o.visible = true;
      const flat = flatten(o, null, o.matrixWorld.clone());
      o.visible = was;
      holder.add(flat); dyn.add(holder);
      o.removeFromParent();
    }
    out.dynamic = await glb(dyn);
    const floor = new T.Group(), city = new T.Group();
    for (const c of [...scene.children]) {
      if (/warsaw|city|skyline|sky/i.test(c.name)) city.add(c); else floor.add(c);
    }
    const fshared = {protos: new Map(), list: []};
    const fflat = flatten(floor, binFloor, null, fshared);
    const fparts = await sharedParts(fshared);
    fflat.add(fparts.protos);
    out.floor = await glb(fflat);
    out.floor_inst = fparts.list;
    console.log('floor shared', fshared.protos.size, 'prototypes,', fshared.list.length, 'placements');
    out.city = await glb(flatten(city, null));
    console.log('floor children', floor.children.map(c => c.name).join(', '), '| city', city.children.map(c => c.name).join(', '));
  }
  // 2. The office: desks, people, screens and plants (without the furniture the race can strike).
  if (!only || only.includes('office')) {
    globalThis.__exportAll = true;
    const scene = new T.Scene();
    const update = createOffice(T, scene, LOW);
    update(fakeRace([]), 'race', 0, 0);
    const shared = {protos: new Map(), list: []};
    const flat = flatten(scene, binFloor, null, shared);
    const parts = await sharedParts(shared);
    flat.add(parts.protos);
    out.office = await glb(flat);
    out.office_inst = parts.list;
    console.log('office shared', shared.protos.size, 'prototypes,', shared.list.length, 'placements');
    // 3. The 24 bodies of office-layout.js, each in its own frame (at(s, x) with yaw + body yaw).
    globalThis.__exportAll = false;
    const props = new T.Group();
    // One office for every pass, so its printed textures are created (and exported) once.
    const s2 = new T.Scene(), up = createOffice(T, s2, LOW);
    const snapshot = () => {
      const copy = [];
      s2.traverse(o => { if (o.isInstancedMesh) { const c = new T.InstancedMesh(o.geometry, o.material, Math.max(1, o.count));
        for (let j = 0; j < o.count; j++) { const m = new T.Matrix4(); o.getMatrixAt(j, m); c.setMatrixAt(j, m);
          if (o.instanceColor) c.setColorAt(j, new T.Color().fromBufferAttribute(o.instanceColor, j)); }
        c.count = o.count; copy.push(c); } });
      const g = new T.Scene(); for (const c of copy) g.add(c); return g;
    };
    for (const p of LAYOUT) {
      const body = {...p, vs: 0, vx: 0, vy: 0, y: 0, spin: 0, roll: 0, pitch: 0, flip: false, impact: 0, power: 0, seed: 0, sleep: true};
      up(fakeRace([], p.s - 2), 'race', 0, 0);
      const empty = snapshot();
      up(fakeRace([body], p.s - 2), 'race', 0, 0);
      const full = snapshot();
      const a = at(p.s, p.x);
      const frame = new T.Matrix4().makeRotationY(a.yaw + p.yaw).setPosition(a.x, 0, a.z);
      const g = flatten(subtract(full, empty), null, frame); g.name = 'prop_' + p.id;
      props.add(g);
    }
    out.props = await glb(props);
  }
  // 5. The lift lobby where the menu stands: the room flattened, its two lift doors apart (doorL, doorR).
  if (!only || only.includes('lobby')) {
    lobby(T, {scene: {environment: null}, low: LOW, model: () => ({root: new T.Group(), update() {}, empty() {}})});
    const {scene, doors} = globalThis.__lobby;
    const room = new T.Group(); room.name = 'lobby';
    doors.forEach((d, i) => {
      const holder = new T.Group(); holder.name = i ? 'doorR' : 'doorL';
      holder.position.copy(d.position); d.removeFromParent();
      d.position.set(0, 0, 0); holder.add(d); room.add(holder);
    });
    room.add(flatten(scene, null));
    out.lobby = await glb(room);
  }
  // 4. The riders: each of the ten employees on the stock chair, and the six chairs empty.
  if (!only || only.includes('rider')) for (let id = 0; id < 10; id++) {
    const m = createRider(T, id, 0, LOW, []);
    m.root.name = 'rider_' + id;
    // The distant stand-in is hidden until the rig needs it; the exporter skips hidden nodes, so show it here.
    m.root.getObjectByName('proxy').visible = true;
    out['rider_' + id] = await glb(deinstance(m.root));
  }
  if (!only || only.includes('chair')) for (let chair = 0; chair < 6; chair++) {
    const m = createRider(T, 8, chair, LOW, []);
    m.empty(true);
    m.root.name = 'chair_' + chair;
    out['chair_' + chair] = await glb(deinstance(m.root));
  }
  return out;
};

/** Replaces each InstancedMesh under `root` by one plain mesh in the same parent frame (Godot's glTF import has
 * no EXT_mesh_gpu_instancing), keeping every joint of a rider in place. */
function deinstance(root) {
  const list = [];
  root.traverse(o => { if (o.isInstancedMesh) list.push(o); });
  const white = new T.Color(1, 1, 1), m = new T.Matrix4();
  // The five casters keep their joints (pivot<i>, its wheel spin<i>): each gets its own copy of the batched
  // caster, so the rig can swivel and roll them. The batch's matrices equal those joints' frames.
  const pivots = list.find(o => o.name === 'caster_pivot'), wheels = list.find(o => o.name === 'caster_spin');
  if (pivots && wheels) {
    for (let j = 0; j < pivots.count; j++) {
      const pivot = root.getObjectByName('pivot' + j), spin = root.getObjectByName('spin' + j);
      pivot.add(toMesh(bakeLocal(pivots.geometry), [pivots.material].flat()[0], 'pivot_mesh'));
      spin.add(toMesh(bakeLocal(wheels.geometry), [wheels.material].flat()[0], 'spin_mesh'));
    }
    pivots.removeFromParent(); wheels.removeFromParent();
    list.splice(list.indexOf(pivots), 1); list.splice(list.indexOf(wheels), 1);
  }
  for (const o of list) {
    const buf = newBuf();
    for (let j = 0; j < o.count; j++) {
      o.getMatrixAt(j, m);
      bakeInstance(o.geometry, m, o.instanceColor ? new T.Color().fromBufferAttribute(o.instanceColor, j) : white, buf);
    }
    const mesh = toMesh(buf, [o.material].flat()[0], o.name || 'instances');
    mesh.position.copy(o.position); mesh.quaternion.copy(o.quaternion); mesh.scale.copy(o.scale);
    mesh.visible = o.visible;
    o.parent.add(mesh); o.removeFromParent();
  }
  return root;
}

/** A geometry as a plain buffer in its own frame. */
function bakeLocal(geo) {
  const buf = newBuf();
  bakeInstance(geo, new T.Matrix4(), new T.Color(1, 1, 1), buf);
  return buf;
}

/** The instances drawn in scene `a` but not in `b` (same batches in the same order), as a new group. */
function subtract(a, b) {
  const la = [], lb = [];
  a.traverse(o => { if (o.isInstancedMesh) la.push(o); });
  b.traverse(o => { if (o.isInstancedMesh) lb.push(o); });
  const g = new T.Group(), m = new T.Matrix4(), n = new T.Matrix4();
  la.forEach((o, k) => {
    const other = lb[k], seen = new Set();
    for (let j = 0; j < other.count; j++) { other.getMatrixAt(j, n); seen.add(n.elements.map(e => e.toFixed(5)).join()); }
    const keep = [];
    for (let j = 0; j < o.count; j++) { o.getMatrixAt(j, m); if (!seen.has(m.elements.map(e => e.toFixed(5)).join())) keep.push(j); }
    if (!keep.length) return;
    const c = new T.InstancedMesh(o.geometry, o.material, keep.length);
    keep.forEach((j, i) => {
      o.getMatrixAt(j, m); c.setMatrixAt(i, m);
      if (o.instanceColor) c.setColorAt(i, new T.Color().fromBufferAttribute(o.instanceColor, j));
    });
    c.count = keep.length;
    g.add(c);
  });
  return g;
}
