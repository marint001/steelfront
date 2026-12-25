// Cuts the rivers of src/data/rivers.js into the height grid and turns the places where roads cross them into bridges. Used by export_godot.mjs.
// H: Uint16 quarter metres + 32768. Returns { riv: [{ n, p: [x, z, half width, water level, ...] }], br: [{ e, s0, s1, a: [x, z], b: [x, z], r }] }, roads.edges are changed in place
const STEP = 60;      // metres between river points
const MINR = 72;      // the grid has a height every 100 m: narrower channels would have gaps
const LOW = 2.2;      // the water is this far below the lowest ground beside it
const CUT = 9;        // at most this much deeper than that
const DEEP = 6;       // metres of water in the middle
const SKIN = 60;      // the water sheet reaches this far into the banks, where the ground hides it
export function carve(H, M, rivers, roads, zones) {
  const node = (gx, gz) => (H[Math.min(M.h - 1, Math.max(0, gz)) * M.w + Math.min(M.w - 1, Math.max(0, gx))] - 32768) * M.hq;
  const hAt = (x, z) => { const fx = Math.min(M.w - 1.001, Math.max(0, (x + M.halfX) / M.cell)), fz = Math.min(M.h - 1.001, Math.max(0, (z + M.halfZ) / M.cell)), ix = fx | 0, iz = fz | 0, u = fx - ix, v = fz - iz; return (node(ix, iz) * (1 - u) + node(ix + 1, iz) * u) * (1 - v) + (node(ix, iz + 1) * (1 - u) + node(ix + 1, iz + 1) * u) * v; };
  const near = (x, z, r, f) => { for (let gz = Math.ceil((z - r + M.halfZ) / M.cell); gz <= (z + r + M.halfZ) / M.cell; gz++) for (let gx = Math.ceil((x - r + M.halfX) / M.cell); gx <= (x + r + M.halfX) / M.cell; gx++) { if (gx < 0 || gz < 0 || gx >= M.w || gz >= M.h) continue; const d = Math.hypot(gx * M.cell - M.halfX - x, gz * M.cell - M.halfZ - z); if (d <= r) f(gx, gz, d); } };
  // even points along rounded lines
  const R = rivers.map(r => { let P = []; for (let i = 0; i < r.p.length; i += 3) P.push([r.p[i], r.p[i + 1], r.p[i + 2]]); for (let k = 0; k < 2; k++) { const Q = [P[0]]; for (let i = 1; i < P.length; i++) { const a = P[i - 1], b = P[i]; Q.push(a.map((v, j) => v * .75 + b[j] * .25), a.map((v, j) => v * .25 + b[j] * .75)); } Q.push(P.at(-1)); P = Q; }
    const out = [P[0]]; let need = STEP; for (let i = 1; i < P.length; i++) { let [ax, az] = P[i - 1]; const [bx, bz, bw] = P[i]; let L = Math.hypot(bx - ax, bz - az); const T = L, w0 = P[i - 1][2]; while (L >= need) { const t = need / L; ax += (bx - ax) * t; az += (bz - az) * t; L -= need; need = STEP; out.push([ax, az, w0 + (bw - w0) * (1 - L / T)]); } need -= L; }
    return { n: r.n, P: out.filter(q => Math.abs(q[0]) < M.halfX && Math.abs(q[1]) < M.halfZ).map(q => ({ x: q[0], z: q[1], r: Math.max(MINR, q[2] / 2), l: 0 })) }; }).filter(r => r.P.length > 20);
  R.sort((a, b) => b.P.reduce((m, q) => Math.max(m, q.r), 0) * 1e6 + b.P.length - a.P.reduce((m, q) => Math.max(m, q.r), 0) * 1e6 - a.P.length);
  const C = 250, hash = new Map(), key = (x, z) => Math.floor(x / C) * 100000 + Math.floor(z / C), put = (q, ri) => { const k = key(q.x, q.z); (hash.get(k) || hash.set(k, []).get(k)).push([q, ri]); };
  const river = (x, z, r, no = -1) => { let b = null, bd = r, n = Math.ceil(r / C); for (let i = -n; i <= n; i++) for (let j = -n; j <= n; j++) for (const [q, ri] of hash.get(key(x + i * C, z + j * C)) || []) { const d = Math.hypot(q.x - x, q.z - z); if (d < bd && ri !== no) { bd = d; b = { q, d, ri }; } } return b; };
  // water levels: below the lowest ground beside the river, never rising downstream, meeting the river it flows into
  R.forEach((r, ri) => { const P = r.P, first = river(P[0].x, P[0].z, 260), last = river(P.at(-1).x, P.at(-1).z, 260);
    for (const q of P) { let m = hAt(q.x, q.z); if (m > 0) near(q.x, q.z, q.r + 115, (gx, gz) => { const h = node(gx, gz); if (h > -.6) m = Math.min(m, h); }); q.m = Math.max(0, m - LOW); }
    P.forEach((q, i) => { const L = P.slice(Math.max(0, i - 6), i + 7).map(o => o.m).sort((a, b) => a - b); q.l = L[L.length >> 1]; }); // a hole in the height data is not the river
    let l = first ? first.q.l : 1e9; for (const q of P) { l = Math.min(l, q.l); q.l = l; }
    if (last) { const l0 = last.q.l; for (let i = P.length - 1, d = 0; i >= 0; i--, d += STEP) P[i].l = Math.max(l0, Math.min(P[i].l, l0 + d * .005)); }
    for (const q of P) q.l = Math.min(q.m, Math.max(q.l, q.m - CUT)); for (let k = 0; k < 6; k++) for (let i = 1; i < P.length - 1; i++) P[i].l = Math.min(P[i].m, (P[i - 1].l + P[i].l * 2 + P[i + 1].l) / 4); // no canyons where the height data rises downstream
    for (const q of P) put(q, ri); });
  // ground that stays dry: bases, towns with a flag, road junctions, roads that follow the river instead of crossing it
  const dry = new Uint8Array(M.w * M.h), keep = (x, z, r) => near(x, z, r, (gx, gz) => { dry[gz * M.w + gx] = 1; });
  for (const Z of zones) for (let gz = Math.ceil((Z.z - Z.hd - Z.f - 30 + M.halfZ) / M.cell); gz <= (Z.z + Z.hd + Z.f + 30 + M.halfZ) / M.cell; gz++) for (let gx = Math.ceil((Z.x - Z.hw - Z.f - 30 + M.halfX) / M.cell); gx <= (Z.x + Z.hw + Z.f + 30 + M.halfX) / M.cell; gx++) dry[gz * M.w + gx] = 1;
  const line = E => { const a = roads.nodes[E[0]]; let x = a[0], z = a[1]; const P = [[x, z]]; for (let i = 0; i < E[4].length; i += 2) P.push([x += E[4][i], z += E[4][i + 1]]); P.push(roads.nodes[E[1]].slice(0, 2)); return P; };
  const flow = (q, ri) => { const P = R[ri].P, i = P.indexOf(q), a = P[Math.max(0, i - 2)], b = P[Math.min(P.length - 1, i + 2)], L = Math.hypot(b.x - a.x, b.z - a.z) || 1; return [(b.x - a.x) / L, (b.z - a.z) / L]; };
  const LINES = roads.edges.map(line), walk = (P, f) => { let s = 0; for (let i = 1; i < P.length; i++) { const [ax, az] = P[i - 1], dx = P[i][0] - ax, dz = P[i][1] - az, L = Math.hypot(dx, dz) || 1e-6; for (let t = (10 - s % 10) % 10; t < L; t += 10) f(ax + dx * t / L, az + dz * t / L, s + t, dx / L, dz / L); s += L; } return s; };
  for (const n of roads.nodes) if (river(n[0], n[1], 170)) keep(n[0], n[1], 95);
  let along = 0; for (const P of LINES) walk(P, (x, z, s, dx, dz) => { if (s % 30 > 9) return; const b = river(x, z, 210); if (!b || b.d > b.q.r + 100) return; const f = flow(b.q, b.ri); if (Math.abs(f[0] * dx + f[1] * dz) > .87) { keep(x, z, 90); along++; } });
  for (const r of R) for (const q of r.P) near(q.x, q.z, q.r, (gx, gz, d) => { const i = gz * M.w + gx; if (!dry[i]) H[i] = Math.min(H[i], Math.max(0, Math.round((q.l - DEEP * (1 - d / (q.r * 1.7))) / M.hq) + 32768)); });
  // bridges
  const wet = (x, z) => { const b = river(x, z, 260); return b && b.d < b.q.r + SKIN && hAt(x, z) < b.q.l + .4 ? b : null; }, br = [], long = [];
  roads.edges.forEach((E, k) => { const P = LINES[k], runs = []; let c = null; const L = walk(P, (x, z, s) => { const b = wet(x, z); if (b) { if (c && s - c.s1 < 70) { c.s1 = s; } else runs.push(c = { s0: s, s1: s, ri: b.ri }); } });
    if (!runs.length) return; const at = s => { let a = 0; for (let i = 1; i < P.length; i++) { const l = Math.hypot(P[i][0] - P[i - 1][0], P[i][1] - P[i - 1][1]); if (a + l >= s) { const t = (s - a) / (l || 1); return [P[i - 1][0] + (P[i][0] - P[i - 1][0]) * t, P[i - 1][1] + (P[i][1] - P[i - 1][1]) * t]; } a += l; } return P.at(-1); };
    const cum = [0]; for (let i = 1; i < P.length; i++) cum.push(cum[i - 1] + Math.hypot(P[i][0] - P[i - 1][0], P[i][1] - P[i - 1][1]));
    const Q = [P[0]]; let from = 0; // the road runs straight over a bridge
    for (const r of runs) { const h = s => hAt(...at(s)); let s0 = Math.max(1, r.s0 - 18), s1 = Math.min(L - 1, r.s1 + 18); for (let i = 0; i < 8 && s0 > 35 && Math.abs(h(s0) - h(s0 - 20)) > 1; i++) s0 -= 10; for (let i = 0; i < 8 && s1 < L - 35 && Math.abs(h(s1) - h(s1 + 20)) > 1; i++) s1 += 10; if (s0 < from) s0 = from + 1; const a = at(s0).map(Math.round), b = at(s1).map(Math.round), len = Math.hypot(b[0] - a[0], b[1] - a[1]); if (len > 700) long.push(Math.round(len)); if (len < 25) continue;
      for (let i = 1; i < P.length - 1; i++) if (cum[i] > from + 1 && cum[i] < s0 - 1) Q.push(P[i]); Q.push(a, b); from = s1; br.push({ e: k, i: Q.length - 2, a, b, r: r.ri }); }
    for (let i = 1; i < P.length - 1; i++) if (cum[i] > from + 1) Q.push(P[i]); Q.push(P.at(-1));
    const d = []; for (let i = 1; i < Q.length - 1; i++) d.push(Q[i][0] - Q[i - 1][0], Q[i][1] - Q[i - 1][1]); E[3] = Math.round(Q.reduce((s, q, i) => i ? s + Math.hypot(q[0] - Q[i - 1][0], q[1] - Q[i - 1][1]) : 0, 0)); E[4] = d; });
  const len = br.map(b => Math.hypot(b.a[0] - b.b[0], b.a[1] - b.b[1])).sort((a, b) => a - b);
  console.log(`rivers: ${R.length}, ${Math.round(R.reduce((s, r) => s + r.P.length, 0) * STEP / 1000)} km, ${br.length} bridges, median ${Math.round(len[len.length >> 1])} m, longest ${Math.round(len.at(-1) || 0)} m (${long.length} over 700 m), ${along} road points along a river kept dry`);
  // fewer points for the game: every second one is enough where the river is straight
  const riv = R.map(r => { const p = []; r.P.forEach((q, i) => { if (i && i < r.P.length - 1 && i % 2) { const a = r.P[i - 1], b = r.P[i + 1]; if (Math.abs((b.x - a.x) * (q.z - a.z) - (b.z - a.z) * (q.x - a.x)) / (Math.hypot(b.x - a.x, b.z - a.z) || 1) < 4) return; } p.push(Math.round(q.x), Math.round(q.z), Math.round(q.r + SKIN), Math.round(q.l * 100) / 100); }); return { n: (r.n.match(/[A-Za-z\u00c0-\u024f' .-]{3,}/) || [''])[0].trim(), p }; }); // names the game's font can write
 
  return { riv, br };
}
