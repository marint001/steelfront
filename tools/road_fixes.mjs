// Corrections of the road map, src/data/road_fixes.json. src/data/roads.js is generated and stays as it is; export_godot.mjs applies this list to it.
// The game does the same with the corrections made in the road editor of the Sandbox (godot/scripts/roads.gd): change both together.
//   {id, op: "link", cls, p: [x, z, x, z, ...]}  a new road. An end within SNAP of another road joins it there. Without cls, and always when the editor made it (id own...), it is as wide as the widest road it joins
//   {id, op: "cut", p: [x, z]}                   takes away the road that runs through p, from one junction to the next
//   {id, op: "round", p: [x, z]}                 makes the sharp bend at p rounder
// Usage: node tools/road_fixes.mjs --find     looks for gaps in roads.js and asks OpenStreetMap for the smaller road that closes each one
//        node tools/road_fixes.mjs --take     takes over what the owner changed in the game (road_fixes.json in the folder of the saved games)
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), FILE = path.join(root, 'src/data/road_fixes.json');
export const SNAP = 60, BEND = 90, EDGE = 1; // metres
export const load = () => fs.existsSync(FILE) ? JSON.parse(fs.readFileSync(FILE, 'utf8')) : [];
const hyp = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]), length = P => P.reduce((s, q, i) => i ? s + hyp(q, P[i - 1]) : 0, 0);
export const line = (R, E) => { let [x, z] = R.nodes[E[0]]; const P = [[x, z]]; for (let i = 0; i < E[4].length; i += 2) P.push([x += E[4][i], z += E[4][i + 1]]); P.push(R.nodes[E[1]].slice(0, 2)); return P; };
export const edge = (a, b, cls, P) => { const d = []; for (let i = 1; i < P.length - 1; i++) d.push(P[i][0] - P[i - 1][0], P[i][1] - P[i - 1][1]); return [a, b, cls, Math.round(length(P)), d]; };
// closest place on a road: {k: edge, i: point after it, p, d, P: the whole line}
export function nearest(R, x, z, skip = () => false) {
  let b = null; R.edges.forEach((E, k) => { if (skip(k)) return; const P = line(R, E); for (let i = 1; i < P.length; i++) { const [ax, az] = P[i - 1], dx = P[i][0] - ax, dz = P[i][1] - az, t = Math.max(0, Math.min(1, ((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz || 1))), p = [ax + dx * t, az + dz * t], d = Math.hypot(p[0] - x, p[1] - z); if (!b || d < b.d) b = { k, i, p, d, P }; } }); return b; }
// the junction at a place: an existing one, a new one that cuts a road in two, or the end of a road that leads nowhere
function join(R, p, no = -1) { // no: the other end of the new road
  let n = -1, bd = SNAP; R.nodes.forEach((q, i) => { const d = hyp(q, p); if (i !== no && d < bd && R.edges.some(E => E[0] === i || E[1] === i)) { bd = d; n = i; } });
  const b = nearest(R, ...p); if (n >= 0 && bd <= (b ? b.d : 1e9) + 20) return n;
  const q = (b && b.d < SNAP ? b.p : p).map(Math.round), at = R.nodes.push(q) - 1; if (!b || b.d >= SNAP) return at;
  const E = R.edges[b.k]; R.edges[b.k] = edge(E[0], at, E[2], [...b.P.slice(0, b.i), q]); R.edges.push(edge(at, E[1], E[2], [q, ...b.P.slice(b.i)])); return at; }
export function curve(a, m, b, r) { // from a over the corner m to b: [points before the middle, middle, points after]
  const A = Math.min(r, hyp(a, m) * .48), B = Math.min(r, hyp(b, m) * .48), s = [m[0] + (a[0] - m[0]) * A / (hyp(a, m) || 1), m[1] + (a[1] - m[1]) * A / (hyp(a, m) || 1)], e = [m[0] + (b[0] - m[0]) * B / (hyp(b, m) || 1), m[1] + (b[1] - m[1]) * B / (hyp(b, m) || 1)];
  const at = t => [0, 1].map(i => Math.round(s[i] * (1 - t) ** 2 + m[i] * 2 * t * (1 - t) + e[i] * t * t)); return [[0, .17, .33].map(at), at(.5), [.67, .83, 1].map(at)]; }
export function apply(R, fixes) {
  const bad = [];
  for (const f of fixes) {
    if (f.op === 'link') { const P = []; for (let i = 0; i < f.p.length; i += 2) P.push([f.p[i], f.p[i + 1]]); const a = join(R, P[0]), b = join(R, P.at(-1), a); if (a === b) { bad.push(f); continue; } P[0] = R.nodes[a].slice(0, 2); P[P.length - 1] = R.nodes[b].slice(0, 2); const wide = Math.min(9, ...R.edges.filter(E => E[0] === a || E[1] === a || E[0] === b || E[1] === b).map(E => E[2])); R.edges.push(edge(a, b, f.cls === undefined || String(f.id).startsWith('own') ? (wide < 9 ? wide : 1) : f.cls, P)); }
    else if (f.op === 'cut') { const b = nearest(R, ...f.p); if (!b || b.d > SNAP) bad.push(f); else R.edges.splice(b.k, 1); }
    else if (f.op === 'round') {
      let n = -1, bd = SNAP; R.nodes.forEach((q, i) => { const d = hyp(q, f.p); if (d < bd) { bd = d; n = i; } }); let v = null; R.edges.forEach((E, k) => line(R, E).forEach((q, i, P) => { if (i && i < P.length - 1) { const d = hyp(q, f.p); if (d < bd) { bd = d; v = { k, i, P }; } } }));
      if (v) { const E = R.edges[v.k], c = curve(v.P[v.i - 1], v.P[v.i], v.P[v.i + 1], BEND); R.edges[v.k] = edge(E[0], E[1], E[2], [...v.P.slice(0, v.i), ...c[0], c[1], ...c[2], ...v.P.slice(v.i + 1)]); continue; }
      const L = R.edges.map((E, k) => k).filter(k => R.edges[k][0] === n || R.edges[k][1] === n); if (n < 0 || L.length !== 2 || L.some(k => R.edges[k][0] === R.edges[k][1])) { bad.push(f); continue; }
      const W = L.map(k => { const P = line(R, R.edges[k]); return R.edges[k][1] === n ? P : P.reverse(); }), c = curve(W[0].at(-2), W[0].at(-1), W[1].at(-2), BEND), side = [c[0], [...c[2]].reverse()]; R.nodes[n] = c[1];
      L.forEach((k, j) => { const E = R.edges[k], P = [...W[j].slice(0, -1), ...side[j], c[1]]; R.edges[k] = E[1] === n ? edge(E[0], n, E[2], P) : edge(n, E[1], E[2], P.reverse()); }); }
  }
  return bad; }

// ---------------- looking for gaps ----------------
export function gaps(R, most = 2500) { // dead ends with another road close by that is far away on the road: [{n, at, d, r}]
  const L = R.edges.map(E => line(R, E)), T = L.map(length), adj = R.nodes.map(() => []); R.edges.forEach((E, k) => { adj[E[0]].push(k); adj[E[1]].push(k); }); const out = [];
  adj.forEach((a, n) => { if (a.length !== 1) return; const [x, z] = R.nodes[n], g = new Map([[n, 0]]), Q = [[0, n]];
    while (Q.length) { let b = 0; for (let i = 1; i < Q.length; i++) if (Q[i][0] < Q[b][0]) b = i; const [d, m] = Q.splice(b, 1)[0]; if (d > g.get(m) || d > 40000) continue; for (const k of adj[m]) { const o = R.edges[k][0] === m ? R.edges[k][1] : R.edges[k][0], c = d + T[k]; if (c < (g.get(o) ?? 1e18)) { g.set(o, c); Q.push([c, o]); } } }
    let b = null; L.forEach((P, k) => { if (k === a[0]) return; let s = 0; for (let i = 1; i < P.length; i++) { const [ax, az] = P[i - 1], dx = P[i][0] - ax, dz = P[i][1] - az, l = Math.hypot(dx, dz) || 1e-6, t = Math.max(0, Math.min(1, ((x - ax) * dx + (z - az) * dz) / l / l)), p = [ax + dx * t, az + dz * t], d = hyp(p, [x, z]);
      if (d < most) { const E = R.edges[k], r = Math.min((g.get(E[0]) ?? 1e6) + s + l * t, (g.get(E[1]) ?? 1e6) + T[k] - s - l * t); if (r > d * 4 + 1500 && (!b || d < b.d)) b = { n, at: [x, z], to: p, cls: R.edges[a[0]][2], d, r, g }; } s += l; } }); if (b) out.push(b); });
  return out.sort((a, b) => a.d - b.d); }
function simplify(P, tol) { if (P.length < 3) return P; let bi = 0, bd = tol; const a = P[0], b = P.at(-1), dx = b[0] - a[0], dz = b[1] - a[1], l = dx * dx + dz * dz || 1e-9; for (let i = 1; i < P.length - 1; i++) { const t = Math.max(0, Math.min(1, ((P[i][0] - a[0]) * dx + (P[i][1] - a[1]) * dz) / l)), d = Math.hypot(P[i][0] - a[0] - dx * t, P[i][1] - a[1] - dz * t); if (d > bd) { bd = d; bi = i; } } return bi ? [...simplify(P.slice(0, bi + 1), tol).slice(0, -1), ...simplify(P.slice(bi), tol)] : [a, b]; }
export const roads = () => { const w = {}; new Function('window', fs.readFileSync(path.join(root, 'src/data/roads.js'), 'utf8'))(w); return w.SF_ROADS; };
async function ask(G, geo) { // all drivable roads around the gaps, in game metres
  const cache = path.join(root, 'tools/.cache/road_gaps.json'); if (fs.existsSync(cache)) return JSON.parse(fs.readFileSync(cache, 'utf8'));
  const box = g => { const m = 350 + g.d * .7, x0 = Math.min(g.at[0], g.to[0]) - m, x1 = Math.max(g.at[0], g.to[0]) + m, z0 = Math.min(g.at[1], g.to[1]) - m, z1 = Math.max(g.at[1], g.to[1]) + m, a = geo.back(x0, z1), b = geo.back(x1, z0); return [a[0], a[1], b[0], b[1]].map(v => v.toFixed(5)).join(','); };
  const W = new Map(); for (let i = 0; i < G.length; i += 15) { const q = '[out:json][timeout:120];(' + G.slice(i, i + 15).map(g => `way["highway"~"^(motorway|trunk|primary|secondary|tertiary|unclassified|residential|living_street|service|road|motorway_link|trunk_link|primary_link|secondary_link|tertiary_link)$"](${box(g)});`).join('') + ');out body geom qt;'; let d = null, err;
    for (let k = 0; k < 5 && !d; k++) try { const r = await fetch(['https://overpass-api.de/api/interpreter', 'https://overpass.kumi.systems/api/interpreter'][k % 2], { method: 'POST', headers: { 'User-Agent': 'map-tool/1.0', 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'data=' + encodeURIComponent(q), signal: AbortSignal.timeout(150000) }); if (!r.ok) throw new Error('HTTP ' + r.status); d = await r.json(); } catch (e) { err = e; await new Promise(s => setTimeout(s, 4000 + 6000 * k)); }
    if (!d) throw err; for (const w of d.elements) W.set(w.id, { n: w.nodes, h: w.tags.highway, p: w.geometry.map(g => geo.to(g.lat, g.lon)) }); console.log(`OpenStreetMap ${Math.min(G.length, i + 15)}/${G.length}: ${W.size} roads`); }
  const L = [...W.values()]; fs.mkdirSync(path.dirname(cache), { recursive: true }); fs.writeFileSync(cache, JSON.stringify(L)); return L; }
async function find() {
  const head = fs.readFileSync(path.join(root, 'src/data/map.js'), 'utf8').slice(0, 3000), M = JSON.parse(head.match(/"meta":(\{[^}]*\})/)[1]), geo = { to: (la, lo) => [(lo - M.lon0) * M.mx, (M.lat0 - la) * M.mz], back: (x, z) => [M.lat0 - z / M.mz, M.lon0 + x / M.mx] };
  const own = load(), R = roads(); apply(R, own); let G = gaps(R); const all = G.length, ways = await ask(G, geo), at = new Map(), adj = new Map(); const num = [];
  const via = (a, b, l, h) => { (adj.get(a) || adj.set(a, []).get(a)).push([b, l, h]); }; for (const w of ways) for (let i = 0; i < w.n.length; i++) { at.set(w.n[i], w.p[i]); if (i) { const l = hyp(w.p[i], w.p[i - 1]); via(w.n[i], w.n[i - 1], l, w.h); via(w.n[i - 1], w.n[i], l, w.h); } }
  const byroad = (g, h) => { const E = R.edges[h.k], s = length([...h.P.slice(0, h.i), h.p]); return Math.min((g.g.get(E[0]) ?? 1e6) + s, (g.g.get(E[1]) ?? 1e6) + length(h.P) - s); }, slow = { service: 1.6, residential: 1.15, living_street: 1.3 }, fixes = [], open = [];
  for (let g; (g = G.shift());) { // the shortest real way from the dead end to a road that is far away on the game's roads
    let s = null, sd = 40; for (const [n, p] of at) { const d = hyp(p, g.at); if (d < sd) { sd = d; s = n; } }
    let best = null; const cost = new Map(), prev = new Map(), far = new Map(); { const k = R.edges.findIndex(E => E[0] === g.n || E[1] === g.n); far.own = k; }
    if (s !== null) { cost.set(s, 0); const Q = [[0, s]], done = new Set(), B = R.edges.map((E, k) => [k, line(R, E)]).filter(([k, P]) => k !== far.own && P.some((q, i) => i && Math.min(q[0], P[i - 1][0]) < g.at[0] + 4000 && Math.max(q[0], P[i - 1][0]) > g.at[0] - 4000 && Math.min(q[1], P[i - 1][1]) < g.at[1] + 4000 && Math.max(q[1], P[i - 1][1]) > g.at[1] - 4000)).map(q => q[0]), near = new Set(B);
      while (Q.length) { let b = 0; for (let i = 1; i < Q.length; i++) if (Q[i][0] < Q[b][0]) b = i; const [c, n] = Q.splice(b, 1)[0]; if (done.has(n)) continue; done.add(n); if (c > g.d * 2.5 + 400) break;
        const hit = nearest(R, ...at.get(n), k => !near.has(k)); if (hit && hit.d < 12 && byroad(g, hit) > c * 2 + 700) { const P = []; for (let q = n; q !== undefined; q = prev.get(q)) P.push(at.get(q)); P.reverse(); best = { P: [g.at, ...P.slice(1, -1), hit.p], l: length([g.at, ...P.slice(1), hit.p]) }; break; }
        for (const [m, l, h] of adj.get(n) || []) { const v = c + l * (slow[h] || 1); if (v < (cost.get(m) ?? 1e18)) { cost.set(m, v); prev.set(m, n); Q.push([v, m]); } } } }
    if (g.d <= 30 && (!best || best.l > g.d * 4)) best = { P: [g.at, g.to], l: g.d, guess: true }; // the two carriageways of one road
    if (!best) { open.push(g); continue; }
    const f = { id: 'gap' + g.at.map(Math.round).join('_'), op: 'link', cls: g.cls, p: simplify(best.P, 9).flat().map(Math.round) };
    const bad = apply(R, [f]); if (bad.length) { open.push(g); continue; } fixes.push(f); console.log(`${Math.round(g.d)} m gap at ${g.at}: ${Math.round(best.l)} m of road, ${f.p.length / 2} points${best.guess ? ', straight' : ''}`); G = gaps(R).filter(q => !open.some(o => o.n === q.n)); }
  fs.writeFileSync(FILE, '[\n' + [...own, ...fixes].map(f => JSON.stringify(f)).join(',\n') + '\n]\n'); console.log(`${all} gaps: ${fixes.length} corrections, ${open.length} without a road in OpenStreetMap:`); for (const g of open) console.log(`  ${Math.round(g.d)} m at ${g.at}`); }
export const user = () => path.join(process.env.APPDATA || path.join(process.env.HOME || '', process.platform === 'darwin' ? 'Library/Application Support' : '.local/share'), process.platform === 'linux' ? 'godot' : 'Godot', 'app_userdata/Steel Front/road_fixes.json');
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  if (process.argv.includes('--find')) await find();
  else if (process.argv.includes('--take')) { const f = user(); if (!fs.existsSync(f)) { console.log('Nothing changed in the game: ' + f); process.exit(); } const L = load(), have = new Set(L.map(q => q.id)), N = JSON.parse(fs.readFileSync(f, 'utf8')).filter(q => !have.has(q.id)); fs.writeFileSync(FILE, '[\n' + [...L, ...N].map(q => JSON.stringify(q)).join(',\n') + '\n]\n'); console.log(`${N.length} corrections taken over. Export again with node tools/export_godot.mjs`); }
  else console.log('Usage: node tools/road_fixes.mjs --find | --take'); }
