// Prints how the US, Chinese and Russian equipment compare, role by role, and what research costs each of them. Usage: node tools/compare_arsenals.mjs [--all]
// The formula is in tools/arsenal.mjs. --all adds health, speed and every weapon.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
import { power, fire, dpm } from './arsenal.mjs';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), M = JSON.parse(fs.readFileSync(path.join(root, 'godot/data/meta.json'), 'utf8')), P = power(M), all = process.argv.includes('--all');
const src = fs.readFileSync(path.join(root, 'godot/scripts/tech.gd'), 'utf8'), base = {}; for (const m of src.match(/const TREE := \{[\s\S]*?\n\S/)[0].matchAll(/(\w+) = \[(\d+), (\d+)/g)) base[m[1]] = +m[2];
const works = Object.fromEntries([...src.match(/const WORKS := \{(.*?)\}/)[1].matchAll(/(\w+) = "(\w+)"/g)].map(m => [m[2], m[1]]));
const [lo, hi, pow] = ['LOW', 'HIGH', 'SPREAD'].map(k => +src.match(new RegExp(`const ${k} := ([\\d.]+)`))[1]), cost = (b, x) => Math.round(b * Math.min(hi, Math.max(lo, Math.pow(x, pow))) / 5) * 5;
const pad = (s, n) => String(s).padEnd(n).slice(0, n), num = (s, n) => String(s).padStart(n);
console.log(`Strength: 1.00 is the average of the three countries. Research: supply for 64 units per side, "was" = the same for all. A side with all three arsenals researches each country by itself.\n`);
console.log(pad('project', 9), pad('US', 24), pad('China', 24), pad('Russia', 24), '  US   CN   RU   was   US   CN   RU'); const sum = { was: 0, us: 0, cn: 0, ru: 0 };
for (const id in P) {
  const fort = !!M.FORT[id], r = fort ? id : id.slice(0, -1), get = f => fort ? M.FAC[f].sdef[id] : M.FAC[f][id.endsWith('2') ? 'def' : 'odef'][r], t = fort ? works[id] : id, b = base[t], F = ['us', 'cn', 'ru'], c = F.map(f => cost(b || 0, P[id][f]));
  if (b) { sum.was += b; F.forEach((f, i) => sum[f] += c[i]); }
  console.log(pad(t || id, 9), ...F.map(f => pad(get(f).n, 24)), ...F.map(f => P[id][f].toFixed(2)), ...(b ? [num(b, 5), ...c.map(x => num(x, 4))] : ['    -']));
  if (all) for (const f of F) { const d = get(f); console.log('         ', f, 'hp', d.hp, 'speed', d.maxSpd || d.spd || 0, 'fire', Math.round(fire(M, d, r)), '|', (d.w || []).map(k => { const w = M.W[k]; return `${w.n}: ${Math.round(dpm(w))}/min, ${w.rng / 1000} km`; }).join('; ')); }
}
console.log('\nall projects that differ', sum); console.log('Interception by guns and interceptor missiles (DEFENCE) and all drones, jammers and spy drones are the same for the three countries.');
