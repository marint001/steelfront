// Writes the weapon tables of README.md from the exported data (godot/data/meta.json), between the two "weapons" marks. Usage: node tools/spec_tables.mjs
// Run it after tools/export_godot.mjs, or the README shows old numbers.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), M = JSON.parse(fs.readFileSync(path.join(root, 'godot/data/meta.json'), 'utf8')), W = M.W, L = { us: 'US', cn: 'China', ru: 'Russia' }, BOMB = 250; // m/s a falling bomb has
const used = {}, by = (k, f, n) => { if (W[k]) ((used[k] ??= {})[f] ??= new Set()).add(n); };
for (const f in M.FAC) {
  const F = M.FAC[f]; for (const g of ['def', 'odef']) for (const t in F[g]) for (const k of F[g][t].w || []) by(k, f, F[g][t].n);
  for (const t in F.sdef) for (const k of F.sdef[t].w || []) by(k, f, F.sdef[t].n);
  if (F.cruise) by(F.cruise, f, 'Cruise salvo (V)');
  for (const t in M.LOADS.sets[f] || {}) { const old = t.endsWith('_old'), d = (old ? F.odef : F.def)[t.replace('_old', '')]; for (const s of Object.values(M.LOADS.sets[f][t])) for (const q of s) by(q[0], f, d.n); }
}
by('rod', 'us', 'Orbital strike (Z), every side');
const num = (n, d = 0) => +(+n).toFixed(d), km = m => m >= 1000 ? `${num(m / 1000, 1)} km` : `${m} m`, who = k => Object.entries(used[k] || {}).map(([f, s]) => `${L[f]}: ${[...s].join(', ')}`).join('; ');
const vel = w => w.k === 'bomb' ? BOMB : w.spd, gs = w => w.turn ? Math.round(w.turn * vel(w) / 9.81) : 0;
const aim = w => w.arm ? 'Homes on radars' : w.lock === 'air' ? 'Locks aircraft' : w.lock === 'ground' ? (w.anti ? 'Locks ships and buildings' : 'Locks ground targets') : w.guide === 'point' ? (w.anti ? 'Flies to the point you aim at, ships and buildings' : 'Flies to the point you aim at') : w.indirect ? 'Arcs over hills' : 'Unguided';
const G = [
  ['Air-to-air and surface-to-air missiles', w => w.k === 'missile' && w.lock === 'air', 1], ['Anti-tank, air-to-ground and anti-ship missiles', w => w.k === 'missile' && w.lock === 'ground', 1],
  ['Cruise missiles, ballistic missiles and guided rockets', w => w.k === 'missile' && !w.lock, 1], ['Bombs', w => w.k === 'bomb', 1], ['Drones', w => w.k === 'drone', 0], ['Tank guns and artillery', w => w.k === 'shell', 0], ['Unguided rockets', w => w.k === 'rocket', 0], ['Machine guns and cannons', w => w.k === 'bullet', 0], ['Orbital strike', w => w.k === 'rod', 0]];
const out = []; let left = Object.keys(W).filter(k => used[k]);
for (const [title, is, turns] of G) {
  const K = left.filter(k => is(W[k])); left = left.filter(k => !K.includes(k)); if (!K.length) continue; K.sort((a, b) => (W[b].rng || 0) - (W[a].rng || 0) || W[b].dmg - W[a].dmg);
  const bomb = title === 'Bombs'; out.push(`### ${title}`, '', turns ? `| Weapon | Range | ${bomb ? '' : 'Top speed | '}Damage | Blast radius | Turn rate | Turn in G | Aiming | Magazine, reload | Used by |` : '| Weapon | Range | Speed | Damage | Blast radius | Aiming | Magazine, reload | Used by |', turns ? `|---|---|---|---|---|---|---|---|---${bomb ? '' : '|---'}|` : '|---|---|---|---|---|---|---|---|');
  for (const k of K) {
    const w = W[k], sp = w.spd ? `${num(w.spd * 3.6)} km/h` : '–', mag = `${w.mag || 1}${w.rel ? `, ${num(w.rel, 1)} s` : w.rof ? `, one every ${num(w.rof, 1)} s` : ''}`, bl = w.splash ? `${w.splash} m` : '–';
    const c = turns ? [w.n, w.rng ? km(w.rng) : '–', ...(bomb ? [] : [sp]), w.dmg, bl, w.turn && (w.lock || w.guide) ? `${Math.round(w.turn * 57.3)}°/s` : '–', w.turn && (w.lock || w.guide) ? `${gs(w)} G` : 'falls free', aim(w), mag, who(k)] : [w.n, w.rng ? km(w.rng) : '–', sp, w.dmg, bl, w.k === 'drone' ? (/fiber/i.test(k) ? 'Flown by hand on a cable' : k.startsWith('kam') ? 'Flies to the point you aim at' : 'Flown by hand') : aim(w), mag, who(k)];
    out.push('| ' + c.join(' | ') + ' |');
  }
  out.push('');
}
if (left.length) throw new Error('no table for ' + left);
out.push('### Aircraft', '', '| Aircraft | Country | Health | Top speed | Turn rate | Turn in G | Own radar sees aircraft | Others see it |', '|---|---|---|---|---|---|---|---|');
for (const f in M.FAC) for (const g of ['def', 'odef']) for (const t of ['jet', 'bomber']) { const d = M.FAC[f][g][t]; if (d) out.push(`| ${d.n} | ${L[f]} | ${d.hp} | ${num((d.maxSpd || d.spd) * 3.6)} km/h | ${Math.round(d.turnR * 57.3)}°/s | ${Math.round(d.turnR * d.spd / 9.81)} G | ${km(d.air || 25000)} | from ${Math.round((d.stealth || 1) * 100)}% of the normal distance |`); }
const file = path.join(root, 'README.md'); let t = fs.readFileSync(file, 'utf8'); const nl = t.includes('\r\n') ? '\r\n' : '\n', a = '<!-- weapons:start, made by tools/spec_tables.mjs -->', b = '<!-- weapons:end -->', i = t.indexOf(a), j = t.indexOf(b); if (i < 0 || j < 0) throw new Error('marks missing in README.md');
fs.writeFileSync(file, t.slice(0, i + a.length) + nl + nl + out.join(nl) + nl + nl + t.slice(j)); console.log(`${Object.keys(W).filter(k => used[k]).length} weapons, not used by anybody: ${Object.keys(W).filter(k => !used[k]).join(' ')}`);
