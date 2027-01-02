// The complete list of base and flag defences, made from the exported tables: godot/data/meta.json `DEFS`. tools/export_godot.mjs calls it, tools/spec_tables.mjs
// writes the list into README.md and godot/scripts/howto.gd shows it (page "All defences"). Numbers come from the tables and from the constants in the Godot
// scripts, never from here; only the words for what something shoots at are written by hand (AT).
import fs from 'node:fs'; import path from 'node:path';
export const LAND = { us: 'US', cn: 'China', ru: 'Russia' };
const AT = { // [what its own weapon is used against, what its automatic defence (src/js/shield.js) is used against]
  aaa: ['Aircraft, helicopters, drones, also soldiers and vehicles in sight. Not missiles'],
  ciws: [, 'Missiles, bombs, rockets, shells, drones, sea drones, aircraft, boats'],
  msl: ['Aircraft, helicopters, large drones'], pd: ['Aircraft, helicopters, large drones', 'Missiles, cruise missiles, bombs, large drones'],
  sam: ['Aircraft, helicopters, large drones', 'Missiles, cruise missiles, ballistic missiles, bombs, large drones'], abm: [, 'Ballistic missiles only'],
  mgp: ['Soldiers, trucks, carriers, helicopters and drones in sight, slow against tanks'], atgm: ['Tanks, carriers, trucks and boats in sight, not soldiers'],
  atgun: ['Tanks, carriers, trucks and boats in sight'],
  mort: ['Soldiers and vehicles your side sees, over hills'], rkp: ['Ground forces your side sees, over hills'], silo: ['Buildings and any place, aimed with {F2} or fired by the AI'] };
const BASE = { // the buildings of a base: what they are for
  hq: 'With it the engineers of the base work at full speed, without it repairs take twice as long', depot: 'Tanks, trucks and artillery start, rearm and are repaired here', air: 'Aircraft and transport planes start, land and rearm here. Three craters close the runway',
  radar: 'Finds aircraft within {see}, cruise missiles within {cruise}, ballistic missiles within {ball}', port: 'Ships and boats start here. Four craters close the quay' };
const secs = s => s < 100 ? `${s < 10 ? +s.toFixed(1) : Math.round(s)} s` : s % 60 ? `${Math.floor(s / 60)} min ${Math.round(s % 60)} s` : `${s / 60} min`, km = m => m >= 1000 ? `${+(m / 1000).toFixed(1)} km` : `${m} m`;
const pace = a => !a.every ? '' : a.every < .3 ? `, ${Math.round(6 / a.every) * 10} a minute` : `, a shot every ${secs(a.every)}`;
export { secs, km };
export function defences(M, root) {
  const gd = f => fs.readFileSync(path.join(root, 'godot/scripts', f), 'utf8'), rep = gd('repairs.gd'), tech = gd('tech.gd'), alarm = gd('alarm.gd'), forts = gd('forts.gd');
  const num = (s, re, w) => { const m = s.match(re); if (!m) throw new Error('def_list.mjs does not find ' + w); return m.slice(1).map(Number); };
  const [PART] = num(rep, /const PART := ([\d.]+)/, 'PART in repairs.gd'), [FULL] = num(rep, /const FULL := ([\d.]+)/, 'FULL in repairs.gd'), [A0, A1] = num(forts, /const AGAIN := \[([\d.]+), ([\d.]+)\]/, 'AGAIN in forts.gd'), [LOSS] = num(forts, /const LOSS := ([\d.]+)/, 'LOSS in forts.gd'), reach = t => num(alarm, new RegExp(`REACH := \\{.*?\\b${t} = \\[([\\d.]+), ([\\d.]+), ([\\d.]+)\\]`), t + ' in REACH, alarm.gd');
  const out = {}, words = { bullet: 'rounds', shell: 'shell', missile: 'missiles' };
  for (const f in M.FAC) out[f] = [...Object.keys(BASE).map(t => [t, null]), ...Object.keys(M.FORT).map(t => [t, M.FORT[t]])].map(([ty, I]) => {
    const d = M.FAC[f].sdef[ty], S = ((M.SHIELD.who[ty] || {})[f]) || {}, arms = [];
    if (ty !== 'ciws') for (const k of d.w) { const w = M.W[k], many = w.scatter ? 'rockets' : words[w.k]; // its own weapon
      arms.push({ n: w.n, at: AT[ty][0], r: w.rng, near: w.near || 0, ammo: w.mag > 1 ? `${w.mag} ${many}` : `1 ${many.replace(/s$/, '')}`, load: w.rel || w.rof, every: w.mag > 1 ? w.rof : 0, dmg: `${w.dmg}${w.dt === 'at' ? ` (tanks ${Math.round(w.dmg * M.DMUL.at.armor)})` : ''}${w.splash > 2 ? `, blast ${w.splash} m` : ''}` }); }
    for (const [k] of S.guns || []) { const G = M.SHIELD.guns[k]; arms.push({ n: G.n, at: AT[ty][1], r: G.r, near: 0, ammo: `${G.secs} s of fire`, load: G.rel, every: 0, dmg: `stops a missile with ${Math.round(G.p * 100)}% a second, ${G.dps} a second to aircraft` }); }
    if (S.msl) { const A = S.msl; arms.push({ n: arms.length ? 'Against missiles' : 'Interceptors', at: AT[ty][1], r: A.r, near: 0, ammo: `${A.mag} interceptors`, load: A.rel, every: A.every, dmg: A.pk >= 1 ? 'stops nearly every one' : `stops it with ${Math.round(A.pk * 100)}% a shot, ${A.ch} targets at a time` }); }
    for (const a of arms) { a.load = secs(a.load) + pace(a); a.reach = (a.near >= 1000 ? `${km(a.near)} to ` : '') + km(a.r); }
    for (const a of arms) if (!a.at) throw new Error('def_list.mjs: AT has no words for ' + ty);
    const T = I && I.tech ? num(tech, new RegExp(`\\b${I.tech} = \\[(\\d+), (\\d+)`), I.tech + ' in TREE, tech.gd') : null, R = ty === 'radar' ? reach('radar') : [];
    const what = I ? (I.make ? 'City defence only. ' : '') + I.info : BASE[ty].replace('{see}', km(num(forts, /const SEE := \{.*?\bradar = ([\d.]+)/, 'radar in SEE, forts.gd')[0])).replace('{cruise}', km(R[0] || 0)).replace('{ball}', km(R[1] || 0));
    return { ty, n: d.n, what, arms, hp: d.hp, cost: I ? I.cost : 0, base: I ? (I.cap ? I.cap[0] : I.most) : 0, flag: I && (I.flag || I.make) && I.cap ? I.cap[1] : 0, tech: T ? I.tech : '', tcost: T ? T[0] : 0, tsecs: T ? T[1] : 0, build: I ? I.t : 0, fix: !I || I.make ? FULL : +Math.min(FULL, I.t * PART).toFixed(1), again: !I || ty === 'strip' ? 0 : Math.min(A1, Math.max(A0, I.t * LOSS)), own: !I, city: !!(I && I.make), r: I ? I.r : 0 };
  });
  return out;
}
