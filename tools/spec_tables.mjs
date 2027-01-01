// Writes the weapon tables of README.md from the exported data (godot/data/meta.json), between the two "weapons" marks. Usage: node tools/spec_tables.mjs
// Run it after tools/export_godot.mjs, or the README shows old numbers.
import { defences, secs } from './def_list.mjs'; import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), M = JSON.parse(fs.readFileSync(path.join(root, 'godot/data/meta.json'), 'utf8')), W = M.W, L = { us: 'US', cn: 'China', ru: 'Russia', th: 'Thailand', kh: 'Cambodia' }, BOMB = 250; // m/s a falling bomb has
const used = {}, by = (k, f, n) => { if (W[k]) ((used[k] ??= {})[f] ??= new Set()).add(n); };
for (const f in M.FAC) {
  const F = M.FAC[f]; for (const g of ['def', 'odef']) for (const t in F[g]) for (const k of [...F[g][t].w || [], F[g][t].ram]) by(k, F[g][t].side || f, F[g][t].n);
  for (const t in F.sdef) for (const k of F.sdef[t].w || []) by(k, f, F.sdef[t].n);
  for (const k of (M.ADDON || {})[f] || []) by(k, f, 'add-on for trucks and carriers');
  if ((M.SMART || {})[f]) by(M.SMART[f], f, 'modern howitzers, add-on');
  if (F.cruise) by(F.cruise, f, 'Cruise salvo (V)');
  for (const t in M.LOADS.sets[f] || {}) { const old = t.endsWith('_old'), d = (old ? F.odef : F.def)[t.replace('_old', '')]; for (const s of Object.values(M.LOADS.sets[f][t])) for (const q of s) by(q[0], f, d.n); }
}
const num = (n, d = 0) => +(+n).toFixed(d), km = m => m >= 1000 ? `${num(m / 1000, 1)} km` : `${m} m`, who = k => Object.entries(used[k] || {}).map(([f, s]) => `${L[f]}: ${[...s].join(', ')}`).join('; ');
const vel = w => w.k === 'bomb' ? BOMB : w.spd, degs = w => Math.max(1, Math.round(w.gl * 562 / vel(w)));
const aim = w => aims(w) + (w.amm ? ', also at missiles' : '') + (w.stl < 1 ? `, seen from ${Math.round(w.stl * 100)}%` : ''), aims = w => w.arm ? 'Homes on radars' : w.lock === 'air' ? (w.ir ? 'Heat (infrared)' : w.gr ? 'Radar on the ground, to the end' : w.act ? 'Radar on the ground, then its own' : 'Radar') : w.lock === 'ground' ? (w.anti ? 'Locks ships' : 'Locks ground targets') : w.guide === 'point' ? (w.anti ? 'Flies to the point you aim at, ships and buildings' : w.jink ? 'Flies to the point you aim at, dodges interceptors' : 'Flies to the point you aim at') : w.smart ? 'Follows an enemy your side sees' : w.indirect ? 'Arcs over hills' : 'Unguided';
const G = [
  ['Air-to-air and surface-to-air missiles', w => w.k === 'missile' && w.lock === 'air', 1], ['Anti-tank, air-to-ground and anti-ship missiles', w => w.k === 'missile' && w.lock === 'ground', 1],
  ['Cruise missiles, ballistic missiles and guided rockets', w => w.k === 'missile' && !w.lock, 1], ['Bombs', w => w.k === 'bomb', 1], ['Drones', w => w.k === 'drone' || w.k === 'charge', 0], ['Tank guns and artillery', w => w.k === 'shell', 0], ['Unguided rockets', w => w.k === 'rocket', 0], ['Machine guns and cannons', w => w.k === 'bullet', 0], ['Orbital strike', w => w.k === 'rod', 0]];
// A table that also lines up as plain text: every column as wide as its longest cell, numbers to the right
const table = (head, rows) => { const T = [head, ...rows].map(r => r.map(String)), n = head.map((_, i) => Math.max(...T.map(r => r[i].length))), right = head.map((_, i) => rows.every(r => /^([\d–]|glides|none|all the way)/.test(String(r[i]))) && rows.some(r => /^\d/.test(String(r[i])))); const line = r => '| ' + r.map((c, i) => right[i] ? c.padStart(n[i]) : c.padEnd(n[i])).join(' | ') + ' |'; return [line(T[0]), '|' + n.map((k, i) => right[i] ? '-'.repeat(k + 1) + ':' : '-'.repeat(k + 2)).join('|') + '|', ...T.slice(1).map(line)]; };
const out = []; let left = Object.keys(W).filter(k => used[k]);
for (const [title, is, turns] of G) {
  const K = left.filter(k => is(W[k])); left = left.filter(k => !K.includes(k)); if (!K.length) continue; K.sort((a, b) => (W[b].rng || 0) - (W[a].rng || 0) || W[b].dmg - W[a].dmg);
  out.push(`### ${title}`, ''); const bomb = title === 'Bombs', arty = title.startsWith('Cruise'), head = ['Weapon', 'Range', ...(bomb ? [] : [turns ? 'Top speed' : 'Speed']), 'Damage', 'Blast radius', ...(turns ? ['Max turn', 'Turn rate', ...(bomb ? [] : ['Motor burns'])] : []), 'Aiming', 'Magazine', 'Reload', 'Used by'], rows = [];
  for (const k of K) {
    const w = W[k], sp = w.spd ? `${num(w.spd * 3.6)} km/h` : '–', steer = w.gl > 0, drone = w.k === 'drone';
    rows.push([w.n, w.rng ? km(w.rng) : '–', ...(bomb ? [] : [sp]), w.dmg, w.splash ? `${w.splash} m` : '–', ...(turns ? [steer ? `${w.gl} G` : 'none', steer ? `${degs(w)}°/s` : '–', ...(bomb ? [] : [w.glide ? 'glides' : w.burn ? `${w.burn} s` : 'all the way'])] : []),
      drone ? (/fiber/i.test(k) ? 'Flown by hand on a cable' : k.startsWith('kam') ? 'Flies to the point you aim at' : 'Flown by hand') : arty && !steer ? 'Unguided, spreads out' : aim(w), w.mag || 1, w.rel ? `${num(w.rel, 1)} s` : w.rof ? `${num(w.rof, 1)} s` : '–', who(k)]);
  }
  out.push(...table(head, rows));
  out.push('');
}
if (left.length) throw new Error('no table for ' + left);
const air = []; for (const f in M.FAC) for (const t of ['jet', 'lfgt', 'hfgt', 'cas', 'bomber', 'sbomb', 'awacs', 'aew', 'cargo', 'f22', 'f18', 'sr71']) for (const g of ['def', 'odef']) { const d = M.FAC[f][g][t]; if (d && (d.only || f) === f) air.push([d.n, L[f], g === 'def' ? 'Modern' : 'Cold War', d.hp, `${num((d.maxSpd ? d.maxSpd * (t === 'awacs' || t === 'aew' || t === 'cargo' ? 1 : 1.15) : d.spd) * 3.6)} km/h`, d.fly && d.fly.mach ? `Mach ${d.fly.mach}` : '–', d.g ? `${d.g} G` : '–', d.g ? `${Math.round(d.g * 562 / (d.fly ? d.fly.cor : d.spd * .7))}°/s` : '–', km(d.air || 25000), `${Math.round((d.stealth || 1) * 100)}%`, d.ew ? `${Math.round(d.ew * 100)}%` : '–', d.tail ? 'yes' : '–']); }
out.push('### Aircraft', '', '"Top speed" is near the ground, "High up" what a plane reaches above 9 to 11 km with the afterburner. "Seen from" is the distance at which others notice it: 40% means only at 40% of the normal distance. "Jams" is the chance to break the lock of a radar missile.', '', ...table(['Aircraft', 'Country', 'Time', 'Health', 'Top speed', 'High up', 'Max turn', 'Turn rate', 'Own radar', 'Seen from', 'Jams', 'Tail gun'], air));
const fl = []; for (const f in M.FAC) for (const t of ['jet', 'lfgt', 'hfgt', 'cas', 'bomber', 'sbomb', 'awacs', 'aew', 'cargo', 'f22', 'f18', 'sr71', 'heli', 'uh60', 'ch47']) for (const g of ['def', 'odef']) { const d = M.FAC[f][g][t]; if (d && d.fly && (d.only || f) === f) fl.push([d.n, d.fly.tw ? d.fly.tw.toFixed(2) : '–', d.fly.tw ? d.fly.dry < 1 ? 'yes' : 'no' : '–', d.fly.sus ? `${d.fly.sus} G` : '–', d.fly.pro, d.fly.con]); }
out.push('### What each aircraft is good and bad at', '', '"Power" is the thrust of the engines divided by the weight of the plane: above 1 it can climb straight up. "Holds" is the turn it can keep without losing speed. The numbers follow published figures; those of Chinese and new Russian planes are estimates.', '', ...table(['Aircraft', 'Power', 'Afterburner', 'Holds', 'Strong', 'Weak'], fl));
// every defence of a base or a flag
{ const DL = defences(M, root), say = s => s.replace(/\{(\w+)\}/g, '$1'), rows = [], more = [];
  for (const i in DL.us) for (const f in DL) { const d = DL[f][i], shoots = d.arms.length, tech = d.own ? '–' : d.tech ? `${d.tcost} supply, ${secs(d.tsecs)}` : 'none';
    const tail = [d.hp, d.own ? 'part of the base' : d.cost, d.own ? '–' : `${d.base} / ${d.flag}`, tech, d.own ? '–' : secs(d.build), secs(d.fix)];
    if (shoots) d.arms.forEach((a, k) => rows.push([k ? `${d.n}: ${a.n}` : d.n, L[f], a.at.replace(/\{(\w+)\}/g, '$1'), a.reach, a.ammo, a.load, a.dmg, ...(k ? tail.map(() => '') : tail)]));
    else if (!more.some(r => r[0] === d.n)) { const C = Object.keys(DL).filter(q => DL[q][i].n === d.n); more.push([d.n, C.length === 3 ? 'all' : C.map(q => L[q]).join(', '), say(d.what), ...tail]); } }
  const T = ['Health', 'Supply', 'Limit base / flag', 'Research', 'Build', 'Repair'];
  out.push('### Defences and buildings of bases and flags', '', 'In the game the same list is in How to play (`F1`), page "All defences". Supply and research are the prices of a normal match: bigger armies and stronger countries pay more. "Repair" is the longest time, for one that is almost destroyed; bought defences wait 15 s after the last hit, base buildings 30 s. Below half its health a building stops working, above 65% it works again. City defence has no limit on air defences. Ammunition fills up again for nothing.', '',
    ...table(['Defence', 'Country', 'Shoots at', 'Range', 'Ammunition', 'Reload', 'Damage', ...T], rows), '', ...table(['Building', 'Country', 'What it does', ...T], more), ''); }
const file = path.join(root, 'README.md'); let t = fs.readFileSync(file, 'utf8'); const nl = t.includes('\r\n') ? '\r\n' : '\n', a = '<!-- weapons:start, made by tools/spec_tables.mjs -->', b = '<!-- weapons:end -->', i = t.indexOf(a), j = t.indexOf(b); if (i < 0 || j < 0) throw new Error('marks missing in README.md');
// the tables written by hand line up too
const tidy = s => s.replace(/(^\|.*\|$\n?)+/gm, m => { const L = m.trimEnd().split('\n').map(l => l.slice(1, -1).split('|').map(c => c.trim())), n = L[0].map((_, i) => Math.max(...L.filter((r, k) => k !== 1).map(r => (r[i] || '').length))); return L.map((r, k) => k === 1 ? '|' + n.map(q => '-'.repeat(q + 2)).join('|') + '|' : '| ' + r.map((c, i) => c.padEnd(n[i])).join(' | ') + ' |').join('\n') + (m.endsWith('\n') ? '\n' : ''); });
const clean = s => tidy(s.replace(/\r\n/g, '\n')).replace(/\n/g, nl);
fs.writeFileSync(file, clean(t.slice(0, i)) + a + nl + nl + out.join(nl) + nl + nl + clean(t.slice(j))); console.log(`${Object.keys(W).filter(k => used[k]).length} weapons, not used by anybody: ${Object.keys(W).filter(k => !used[k]).join(' ')}`);
