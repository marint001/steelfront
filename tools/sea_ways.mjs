// The net of sea ways for godot/scripts/navy.gd: node tools/sea_ways.mjs reads godot/data (height.bin, code.bin, meta.json) and writes godot/data/ways.bin. The export calls it too.
// The shortest way around coasts and islands only turns at their corners. So this lists every corner of the deep water (cells of 250 m) and which corners see each other;
// the game only has to join the start and the end to them. Twice: for destroyers and boats, and for aircraft carriers, which need deeper water.
// ways.bin (deflate): int32 [corners, links] for both, then for both: a byte for every cell (cells to the nearest place that is too shallow, 0 = too shallow itself),
// int32 cell of every corner, int32 first link of every corner and one more, uint16 links. Every part is filled up to 4 bytes.
import fs from 'node:fs'; import path from 'node:path'; import zlib from 'node:zlib'; import { fileURLToPath } from 'node:url';
const C = 250, SHIP = -6.5, CV = -10; // height of the ground a destroyer needs, 100 m around as well, and a carrier, 200 m around. Cells of 500 m close the channel north of Koh Chang

export function room(ok, w, h) { // cells to the nearest one that is not free, diagonal steps count as one
  const D = new Uint8Array(w * h); const at = (i, j) => i < 0 || j < 0 || i >= w || j >= h ? 0 : D[j * w + i];
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) D[j * w + i] = ok[j * w + i] ? Math.min(255, 1 + Math.min(at(i - 1, j), at(i, j - 1), at(i - 1, j - 1), at(i + 1, j - 1))) : 0;
  for (let j = h - 1; j >= 0; j--) for (let i = w - 1; i >= 0; i--) if (D[j * w + i]) D[j * w + i] = Math.min(D[j * w + i], 1 + Math.min(at(i + 1, j), at(i, j + 1), at(i + 1, j + 1), at(i - 1, j + 1)));
  return D; }
export function clear(D, w, h, ax, az, bx, bz, fine = 100) { // a straight line over deep water? In metres from the corner of the grid. The same as free_way in navy.gd, but the links are looked at every 10 m
  const l = Math.hypot(bx - ax, bz - az); let s = 0;
  while (true) { const t = l > 0 ? s / l : 0, i = Math.floor((ax + (bx - ax) * t) / C), j = Math.floor((az + (bz - az) * t) / C), d = i < 0 || j < 0 || i >= w || j >= h ? 0 : D[j * w + i];
    if (!d) return false; if (s >= l) return true; s = Math.min(l, s + Math.max(fine, (d - 1) * C)); } }
function biggest(ok, w, h) { // only the water that hangs together with the biggest part
  const seen = new Int32Array(w * h); let n = 0, best = 0, most = 0;
  for (let s = 0; s < ok.length; s++) if (ok[s] && !seen[s]) { const Q = [s]; let c = 0; seen[s] = ++n; while (Q.length) { const a = Q.pop(), i = a % w; c++; for (const e of [i < w - 1 ? a + 1 : -1, i ? a - 1 : -1, a + w, a - w]) if (e >= 0 && e < ok.length && ok[e] && !seen[e]) { seen[e] = n; Q.push(e); } } if (c > most) { most = c; best = n; } }
  return ok.map((v, i) => v && seen[i] === best ? 1 : 0); }
function net(ok, w, h) {
  const D = room(ok, w, h), at = (i, j) => i >= 0 && j >= 0 && i < w && j < h && ok[j * w + i] === 1, N = [], S = [];
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { if (!at(i, j)) continue; const q = [[1, 1], [1, -1], [-1, 1], [-1, -1]].filter(([a, b]) => !at(i + a, j + b) && at(i + a, j) && at(i, j + b)); if (q.length) { N.push(j * w + i); S.push(q); } }
  const m = c => (c + .5) * C, turn = (k, dx, dz) => S[k].some(([a, b]) => dx * a * dz * b <= 0), first = [0], to = []; // a way only turns where the line passes by the corner
  const L = N.map(() => []);
  for (let a = 0; a < N.length; a++) for (let b = a + 1; b < N.length; b++) { const ax = N[a] % w, az = Math.floor(N[a] / w), bx = N[b] % w, bz = Math.floor(N[b] / w), dx = bx - ax, dz = bz - az; if (turn(a, dx, dz) && turn(b, dx, dz) && clear(D, w, h, m(ax), m(az), m(bx), m(bz), 10)) { L[a].push(b); L[b].push(a); } }
  for (const l of L) { to.push(...l); first.push(to.length); }
  return { D, N, first, to }; }
export function seaWays(heights, meta, code) {
  const S = meta.SEAG, n = 500 / C, w = S.w * n, h = S.h * n, hw = meta.w, hh = meta.h, cell = meta.cell, q = C / cell;
  const deep = (rim, most) => { // cells inside the map where every height, also of the ground around, is low enough
    const ok = new Uint8Array(w * h), lim = most / meta.hq + 32768, r = rim / cell;
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const x = S.x + i * C + meta.hx, z = S.z + j * C + meta.hz; if (!(code[Math.floor(z / meta.lcell) * meta.lw + Math.floor(x / meta.lcell)] & 16)) continue;
      const x0 = Math.floor(x / cell - r), x1 = Math.ceil(x / cell + q + r), z0 = Math.floor(z / cell - r), z1 = Math.ceil(z / cell + q + r); let good = 1;
      for (let b = z0; b <= z1 && good; b++) for (let a = x0; a <= x1; a++) if (heights[Math.min(hh - 1, Math.max(0, b)) * hw + Math.min(hw - 1, Math.max(0, a))] > lim) { good = 0; break; } ok[j * w + i] = good; }
    return biggest(ok, w, h); };
  const G = [net(deep(100, SHIP), w, h), net(deep(200, CV), w, h)], pad = b => Buffer.concat([b, Buffer.alloc((4 - b.length % 4) % 4)]), i32 = a => Buffer.from(Int32Array.from(a).buffer);
  console.log(`sea ways: ${G.map(g => `${g.N.length} corners, ${g.to.length} links, ${g.D.reduce((s, v) => s + (v > 0), 0)} cells`).join('; carriers ')}`);
  return zlib.deflateSync(Buffer.concat([i32(G.flatMap(g => [g.N.length, g.to.length])), ...G.flatMap(g => [pad(Buffer.from(g.D)), i32(g.N), i32(g.first), pad(Buffer.from(Uint16Array.from(g.to).buffer))])]), { level: 9 }); }
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const dir = path.join(path.dirname(fileURLToPath(import.meta.url)), '../godot/data'), rd = n => fs.readFileSync(path.join(dir, n)), H = zlib.inflateSync(rd('height.bin')), t = Date.now();
  const out = seaWays(new Uint16Array(H.buffer, H.byteOffset, H.length / 2), JSON.parse(rd('meta.json')), zlib.inflateSync(rd('code.bin'))); fs.writeFileSync(path.join(dir, 'ways.bin'), out); console.log(`ways.bin ${(out.length / 1e3).toFixed(0)} kB, ${Date.now() - t} ms`); }
