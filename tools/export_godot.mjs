// Exports map, tables, layout, roads and models from the Electron game into godot/data. Usage: node tools/export_godot.mjs
import { chromium } from 'playwright-core';
import fs from 'node:fs'; import path from 'node:path'; import zlib from 'node:zlib';
import { fileURLToPath, pathToFileURL } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), out = path.join(root, 'godot/data');
let browser; for (const channel of ['chrome', 'msedge']) try { browser = await chromium.launch({ channel, args: ['--use-angle=d3d11'] }); break; } catch (e) { var err = e; } if (!browser) throw err;
const page = await browser.newPage(); await page.goto(pathToFileURL(path.join(root, 'src/index.html')).href); await page.waitForFunction(() => window.__game && __game.ready, null, { timeout: 60000 });
const D = await page.evaluate(() => {
  const pick = o => JSON.parse(JSON.stringify(o));
  // models: one merged mesh per moving part, triangles flipped to Godot's clockwise winding, alpha 0 marks team colour
  const b64 = a => { const b = new Uint8Array(new Float32Array(a).buffer); let s = ''; for (let i = 0; i < b.length; i += 32768) s += String.fromCharCode(...b.subarray(i, i + 32768)); return btoa(s); };
  const conv = m => { const g = m.g; g.updateMatrixWorld(true); const named = [['body', g]]; for (const k of ['turret', 'pivot', 'rotor', 'tr', 'dish']) if (m[k]) named.push([k, m[k]]);
    const own = o => { for (let p = o; p; p = p.parent) { const n = named.find(x => x[1] === p); if (n) return n; } return named[0]; }, nodes = named.map(([name, o]) => { const par = o === g ? null : own(o.parent); const rel = par ? par[1].matrixWorld.clone().invert().multiply(o.matrixWorld) : new THREE.Matrix4(); return { name, parent: par ? par[0] : null, m: rel.elements.slice(), v: [], n: [], c: [], o }; });
    g.traverse(o => { if (!o.isMesh) return; const N = nodes.find(n => n.o === own(o)[1]), mm = N.o.matrixWorld.clone().invert().multiply(o.matrixWorld), nm = new THREE.Matrix3().getNormalMatrix(mm); const ge = o.geometry.index ? o.geometry.toNonIndexed() : o.geometry, P = ge.attributes.position, Q = ge.attributes.normal, col = o.material.color, hex = col.getHex(), acc = hex === TEAM[0].col ? 0 : 1, v = new THREE.Vector3();
      for (let i = 0; i < P.count; i += 3) for (const k of [0, 2, 1]) { v.fromBufferAttribute(P, i + k).applyMatrix4(mm); N.v.push(v.x, v.y, v.z); v.fromBufferAttribute(Q, i + k).applyMatrix3(nm).normalize(); N.n.push(v.x, v.y, v.z); N.c.push(col.r, col.g, col.b, acc); } });
    const mz = (m.mz || []).map(o => { const n = own(o), p = new THREE.Vector3().setFromMatrixPosition(o.matrixWorld).applyMatrix4(n[1].matrixWorld.clone().invert()); return { node: n[0], p: p.toArray() }; });
    return { maxE: m.maxE || 1.2, mz, nodes: nodes.map(n => ({ name: n.name, parent: n.parent, m: n.m, v: b64(n.v), n: b64(n.n), c: b64(n.c) })) }; };
  const models = {}, fac = {};
  for (const f in FAC) { TEAM[0].fac = f; TEAM[1].fac = f === 'us' ? 'cn' : 'us'; models[f] = {}; for (const t of [...ORDER, 'tel']) models[f][t] = conv(buildUnit(t, 0)); for (const t in SDEF) models[f][t] = conv(SBUILD[t](0)); fac[f] = pick({ n: FAC[f].n, adj: FAC[f].adj, cruise: FAC[f].cruise, def: FAC[f].def, sdef: FAC[f].sdef }); }
  // land cover: forest and town density on a 200 m grid
  const cw = Math.floor(2 * HX / 200) + 1, ch = Math.floor(2 * HZ / 200) + 1, cov = new Uint8Array(cw * ch * 2);
  for (let z = 0; z < ch; z++) for (let x = 0; x < cw; x++) { const wx = -HX + x * 200, wz = -HZ + z * 200, h = hRaw(wx, wz), i = (z * cw + x) * 2; if (h > 1.5) { const sl = (Math.abs(hRaw(wx + 100, wz) - hRaw(wx - 100, wz)) + Math.abs(hRaw(wx, wz + 100) - hRaw(wx, wz - 100))) / 200; cov[i] = forestAt(wx, wz, h, sl) * 255; cov[i + 1] = urbanAt(wx, wz) * 255; } }
  let s = ''; for (let i = 0; i < cov.length; i += 32768) s += String.fromCharCode(...cov.subarray(i, i + 32768));
  let c = ''; for (let i = 0; i < CODE.length; i += 32768) c += String.fromCharCode(...CODE.subarray(i, i + 32768));
  return { models, cov: btoa(s), code: btoa(c), map: mapImg.toDataURL('image/png').split(',')[1], zones: ZONES.map(Z => ({ x: Z.x, z: Z.z, r: Math.max(Z.hw, Z.hd) + Z.f, h: Z.h, base: Z.base ? 1 : 0 })),
    meta: { hx: HX, hz: HZ, w: MW, h: MH, cell: MC, hq: MHQ, lw: LW, lh: LH, lcell: LC, cw, ch, W: pick(W), DMUL, FAC: fac, ORDER, MIX, NEED, COST, VIS, DEFENCE, FLAGS: FLAGS.map(f => ({ n: f.n, x: f.x, z: f.z, side: f.side })), SITES, SEA: SEA_PTS.filter((p, i) => i % 3 === 0).map(p => [p.x, p.z, p.side === 'th' ? 0 : p.side === 'kh' ? 1 : 2]), TOWNS: TOWNS.map(t => ({ n: t.n, x: t.x, z: t.z, r: t.r })) } };
});
await browser.close();
// heights: uint16 = quarter metres + 32768, zones flattened into the grid
const win = {}; new Function('window', fs.readFileSync(path.join(root, 'src/data/map.js'), 'utf8'))(win); new Function('window', fs.readFileSync(path.join(root, 'src/data/roads.js'), 'utf8'))(win);
const M = win.SF_MAP.meta, raw = zlib.inflateSync(Buffer.from(win.SF_MAP.h, 'base64')), d = new Int16Array(raw.buffer, raw.byteOffset, M.w * M.h), H = new Uint16Array(M.w * M.h);
for (let z = 0; z < M.h; z++) { let a = 0; for (let x = 0; x < M.w; x++) { a += d[z * M.w + x]; H[z * M.w + x] = a + 32768; } }
for (const Z of D.zones) { const r = Math.max(110, Z.base ? Z.r + 40 : 110); for (let gz = Math.floor((Z.z - r + M.halfZ) / M.cell); gz <= (Z.z + r + M.halfZ) / M.cell; gz++) for (let gx = Math.floor((Z.x - r + M.halfX) / M.cell); gx <= (Z.x + r + M.halfX) / M.cell; gx++) { const q = H[gz * M.w + gx]; if (q >= 32768 + 2) H[gz * M.w + gx] = Math.round(Z.h / M.hq) + 32768; } }
const put = (n, b) => { fs.writeFileSync(path.join(out, n), b); return `${n} ${(b.length / 1e6).toFixed(1)} MB`; };
const log = [put('height.bin', zlib.deflateSync(Buffer.from(H.buffer), { level: 6 })), put('cover.bin', zlib.deflateSync(Buffer.from(D.cov, 'base64'))), put('code.bin', zlib.deflateSync(Buffer.from(D.code, 'base64'))), put('map.bin', Buffer.from(D.map, 'base64')),
  fs.copyFileSync(path.join(root, 'src/vendor/fonts/LICENSE-OFL.txt'), path.join(out, 'font-licence.txt')), put('roads.json', JSON.stringify(win.SF_ROADS)), put('models.json', JSON.stringify(D.models)), put('meta.json', JSON.stringify(D.meta))];
console.log(log.join('\n'));
