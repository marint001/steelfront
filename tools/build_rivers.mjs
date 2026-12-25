// Rivers from OpenStreetMap (ODbL) -> src/data/rivers.js. Usage: node tools/build_rivers.mjs   (downloads once, cache in tools/.cache)
// OSM draws rivers in the direction they flow. The length of everything that flows in from above says how big a river is; only the big ones are kept.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), cache = path.join(root, 'tools/.cache');
const win = {}; new Function('window', fs.readFileSync(path.join(root, 'src/data/map.js'), 'utf8'))(win); const M = win.SF_MAP.meta;
const SERVERS = ['https://overpass-api.de/api/interpreter', 'https://overpass.kumi.systems/api/interpreter'];
const MIN = 60, FRONT = +(process.argv[2] || 12), REACH = 40000;  // km of rivers that flow in: smaller ones are streams, easy to cross and not on the map
const TOL = 35;  // metres the drawn line may be off
const BIG = [[/mekong|tonl[eé] m[eé]kong/i, 700], [/tonl[eé] sap/i, 380], [/bassac/i, 340], [/^mun /i, 150]]; // widths of the best known rivers: much of their water comes from outside the map
const lat = z => M.lat0 - z / M.mz, lon = x => M.lon0 + x / M.mx, N = 3;
fs.mkdirSync(cache, { recursive: true });
async function box(i, k) {
  const f = path.join(cache, `rivers_${i}_${k}.json`); if (fs.existsSync(f)) return JSON.parse(fs.readFileSync(f, 'utf8'));
  const s = 2 * M.halfX / N, t = 2 * M.halfZ / N, b = [lat(-M.halfZ + (k + 1) * t), lon(-M.halfX + i * s), lat(-M.halfZ + k * t), lon(-M.halfX + (i + 1) * s)].map(v => v.toFixed(3)).join(',');
  for (let n = 0; n < 6; n++) {
    try {
      const r = await fetch(SERVERS[n % 2], { method: 'POST', headers: { 'User-Agent': 'steelfront-mapbuilder/1.0', 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'data=' + encodeURIComponent(`[out:json][timeout:170];way["waterway"~"^(river|canal)$"](${b});out body geom qt;`), signal: AbortSignal.timeout(180000) });
      if (!r.ok) throw new Error('HTTP ' + r.status); const d = await r.json(); if (d.remark) throw new Error(d.remark);
      fs.writeFileSync(f, JSON.stringify(d)); console.log(`box ${i} ${k}: ${d.elements.length} ways`); return d;
    } catch (e) { console.log(`box ${i} ${k}: ${e.message}, again`); await new Promise(r => setTimeout(r, 5000 + 8000 * n)); }
  }
  throw new Error('OpenStreetMap does not answer, try again later');
}
const ways = new Map(); for (let i = 0; i < N; i++) for (let k = 0; k < N; k++) for (const e of (await box(i, k)).elements) if (e.type === 'way' && e.tags.waterway === 'river' && !/culvert|yes/.test(e.tags.tunnel || '')) ways.set(e.id, e);
// graph: every shared node is a junction
const use = new Map(); for (const w of ways.values()) w.nodes.forEach((n, i) => use.set(n, (use.get(n) || 0) + (i === 0 || i === w.nodes.length - 1 ? 2 : 1)));
const E = [], at = new Map(), P = g => [(g.lon - M.lon0) * M.mx, (M.lat0 - g.lat) * M.mz];
for (const w of ways.values()) { let s = 0; for (let i = 1; i < w.nodes.length; i++) if (i === w.nodes.length - 1 || use.get(w.nodes[i]) > 1) { const p = w.geometry.slice(s, i + 1).map(P); let l = 0; for (let j = 1; j < p.length; j++) l += Math.hypot(p[j][0] - p[j - 1][0], p[j][1] - p[j - 1][1]); E.push({ a: w.nodes[s], b: w.nodes[i], p, l, n: w.tags['name:en'] || w.tags.int_name || w.tags.name || '', w: parseFloat(w.tags.width) || 0 }); s = i; } }
const into = new Map(), outof = new Map(); for (const e of E) { (into.get(e.b) || into.set(e.b, []).get(e.b)).push(e); (outof.get(e.a) || outof.set(e.a, []).get(e.a)).push(e); }
// what flows into each piece, shared between the arms where a river splits. Loops: a few rounds are enough
for (const e of E) e.up = 0; for (let r = 0; r < 400; r++) { let ch = 0; for (const e of E) { const I = into.get(e.a) || [], O = outof.get(e.a), v = Math.min(3e6, I.reduce((s, q) => s + q.up + q.l, 0) / O.length); if (Math.abs(v - e.up) > 1) { e.up = v; ch++; } } if (!ch) break; }
console.log(`${ways.size} ways, ${E.length} pieces, ${Math.round(E.reduce((s, e) => s + e.l, 0) / 1000)} km`);
// near the flags smaller rivers count too: that is where armies have to cross them
const FL = JSON.parse(fs.readFileSync(path.join(root, 'godot/data/meta.json'), 'utf8')).FLAGS, front = e => e.p.some(q => FL.some(f => Math.hypot(f.x - q[0], f.z - q[1]) < REACH));
let K = E.filter(e => (e.up + e.l) / 1000 > (front(e) ? FRONT : MIN));
// join pieces into long lines
const kin = new Map(), kout = new Map(); for (const e of K) { kin.set(e.b, [...(kin.get(e.b) || []), e]); kout.set(e.a, [...(kout.get(e.a) || []), e]); }
const done = new Set(), L = [];
for (const e of [...K].sort((a, b) => b.up - a.up)) { if (done.has(e)) continue; const c = [e]; done.add(e);
  for (let q = e; ;) { const n = (kout.get(q.b) || []).filter(x => !done.has(x)).sort((a, b) => b.up - a.up)[0]; if (!n) break; c.push(n); done.add(n); q = n; }
  for (let q = e; ;) { const n = (kin.get(q.a) || []).filter(x => !done.has(x)).sort((a, b) => b.up - a.up)[0]; if (!n) break; c.unshift(n); done.add(n); q = n; }
  // a new line where the name changes, short pieces without a name belong to the one before
  let s = 0, n = ''; const cut = []; c.forEach((e, i) => { if (!e.n || e.n === n) return; if (n) { cut.push(c.slice(s, i)); s = i; } n = e.n; }); cut.push(c.slice(s));
  for (let i = cut.length - 1; i > 0; i--) if (cut[i].reduce((t, e) => t + e.l, 0) < 6000) cut[i - 1].push(...cut.splice(i, 1)[0]); L.push(...cut); }
const simplify = (p, tol) => { const keep = p.map((_, i) => i === 0 || i === p.length - 1), st = [[0, p.length - 1]]; while (st.length) { const [a, b] = st.pop(); if (b - a < 2) continue; const [ax, az] = p[a], dx = p[b][0] - ax, dz = p[b][1] - az, l2 = dx * dx + dz * dz || 1e-9; let m = tol, k = -1; for (let i = a + 1; i < b; i++) { const t = Math.max(0, Math.min(1, ((p[i][0] - ax) * dx + (p[i][1] - az) * dz) / l2)), d = Math.hypot(p[i][0] - ax - dx * t, p[i][1] - az - dz * t); if (d > m) { m = d; k = i; } } if (k > 0) { keep[k] = true; st.push([a, k], [k, b]); } } return p.filter((_, i) => keep[i]); };
const out = [];
for (const c of L) { const len = c.reduce((s, e) => s + e.l, 0); if (len < 4000) continue; const pts = [], wd = []; for (const e of c) { const w = (BIG.find(b => b[0].test(e.n)) || [0, Math.min(320, Math.max(40, e.w || 5.2 * Math.sqrt((e.up + e.l) / 1000)))])[1]; for (const q of simplify(e.p, TOL).slice(pts.length ? 1 : 0)) { pts.push(q); wd.push(w); } }
  const nm = {}; for (const e of c) if (e.n) nm[e.n] = (nm[e.n] || 0) + e.l; const n = Object.entries(nm).sort((a, b) => b[1] - a[1])[0]; out.push({ n: n ? n[0] : '', km: Math.round(len / 1000), p: pts.flatMap((q, i) => [Math.round(q[0]), Math.round(q[1]), Math.round(wd[i])]) }); }
out.sort((a, b) => b.km - a.km); console.log(`${out.length} rivers, ${out.reduce((s, r) => s + r.km, 0)} km, ${out.reduce((s, r) => s + r.p.length / 3, 0)} points`); console.log(out.slice(0, 40).map(r => `${r.n || '?'} ${r.km} km ${r.p[2]}-${r.p.at(-1)} m`).join('\n'));
fs.writeFileSync(path.join(root, 'src/data/rivers.js'), '// Generated by tools/build_rivers.mjs. Rivers (c) OpenStreetMap contributors, ODbL. n: name, p: [x, z, width, ...] downstream, metres\nwindow.SF_RIVERS=' + JSON.stringify(out) + ';\n');
