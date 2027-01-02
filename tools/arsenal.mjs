// How strong the US, Chinese and Russian version of the same role is, from the exported tables (godot/data/meta.json). The export writes the result
// as meta.POWER, godot/scripts/tech.gd turns it into the price of research, and tools/compare_arsenals.mjs prints it.
//
//   strength = fire ^ .5  x  health ^ .35  x  speed ^ .25  (x turning ^ .25 for jets, x seats ^ .25 for transports)
//   fire     = for every class of target the role fights (ROLE): its best weapon + a third of the others, weighted, summed
//   weapon   = damage per minute with reloading x damage factor for that class x reach (km) ^ .5 x aim
//   aim      = 1 guided, .6 bombs and rockets that fly free, (splash / scatter) ^ .5 for unguided rocket artillery
//
// The three countries are then divided by their average, so 1.00 is the average of the three and only differences between countries show.
export const ROLE = {
  inf: { armor: .5, soft: .4, struct: .1 }, tank: { armor: .6, soft: .25, struct: .15 }, spg: { armor: .35, soft: .4, struct: .25 }, mlrs: { armor: .3, soft: .3, struct: .4 },
  aa: { air: 1 }, hmv: { soft: 1 }, apc: { soft: 1 }, uh60: { soft: 1 }, heli: { armor: .6, soft: .3, struct: .1 }, jet: { air: .6, armor: .2, struct: .2 }, cas: { armor: .6, soft: .3, struct: .1 }, ch47: { soft: 1 }, f22: { air: .6, armor: .2, struct: .2 }, f18: { air: .5, armor: .25, struct: .25 }, sr71: {}, mc130: { struct: 1 }, lfgt: { air: .6, armor: .2, struct: .2 }, hfgt: { air: .6, armor: .2, struct: .2 }, sbomb: { struct: .6, armor: .2, ship: .2 }, bomber: { struct: .6, armor: .2, ship: .2 }, ship: { ship: .35, struct: .3, air: .35 },
  lcu: { soft: 1 }, rboat: { armor: .4, soft: .6 }, usv: {}, cargo: {}, awacs: {}, aew: {}, cv: {}, jam: { soft: 1 }, dradar: { soft: 1 }, fpv: { armor: 1 }, kam: { struct: 1 }, kamj: { struct: 1 }, snip: { soft: 1 }, scout: { soft: 1 }, dti: { struct: .5, armor: .5 }, d11a: { struct: .5, armor: .5 }, phl3: { struct: .5, armor: .5 }, rm70: { armor: .5, soft: .5 }, crz: { struct: 1 }, silo: { struct: 1 }, uav: {}, uavl: {}, mgp: { armor: .3, soft: .7 }, atgm: { armor: 1 }, atgun: { armor: 1 }, mort: { armor: .4, soft: .6 }, rkp: { armor: .3, soft: .3, struct: .4 }, aaa: { air: 1 }, ciws: { air: 1 }, msl: { air: 1 }, pd: { air: 1 }, sam: { air: 1 }, abm: {} };
export const dpm = w => w.mag > 1 || w.rel > 0 ? w.dmg * w.mag / (w.mag * w.rof + w.rel) * 60 : w.dmg / w.rof * 60;
export const aim = w => w.scatter ? Math.sqrt(w.splash / w.scatter) : w.guide || w.lock || w.k === 'drone' ? 1 : w.k === 'bomb' || w.k === 'rocket' ? .6 : 1;
export function hits(w, cls) { // can this weapon be used against that class at all
  if (!w.dmg) return false;
  if (w.lock === 'air' || w.airOnly) return cls === 'air';
  if (cls === 'air') return w.k === 'bullet';
  return w.anti ? cls === 'ship' || cls === 'struct' : true;
}
export function fire(M, d, role) {
  let s = 0;
  for (const c in ROLE[role]) { const L = (d.w || []).map(k => M.W[k]).filter(w => hits(w, c)).map(w => dpm(w) * M.DMUL[w.dt][c] * Math.pow((w.rng || 1000) / 1000, .5) * aim(w)).sort((a, b) => b - a); s += ROLE[role][c] * L.reduce((n, x, i) => n + (i ? x / 3 : x), 0); }
  return s;
}
export function raw(M, d, role) {
  const f = fire(M, d, role), v = d.maxSpd || d.spd || 1; return Math.pow(f || 1, .5) * Math.pow(d.hp, .35) * Math.pow(v, .25) * Math.pow(d.turnR || 1, .25) * Math.pow(d.seats || 1, .25) * Math.pow(d.hold || 1, .5);
}
// { tank1: { us, cn, ru }, tank2: ..., ciws: ... }: units with 1 = Cold War, 2 = modern, base defences by their own name
export function power(M) {
  const out = {}, put = (id, role, get) => { const v = {}; for (const f in M.FAC) { const d = get(M.FAC[f]); if (!d) return; v[f] = raw(M, d, role); } const m = Object.values(v).reduce((a, b) => a + b) / 3; for (const f in v) v[f] = Math.round(v[f] / m * 100) / 100; out[id] = v; };
  for (const r of M.ORDER) { put(r + '1', r, F => F.odef[r]); put(r + '2', r, F => F.def[r]); }
  for (const r in M.FORT) if (ROLE[r]) put(r, r, F => F.sdef[r]);
  return out;
}
