// Headless smoke test. Usage: node tests/smoke.mjs [part ...] [--shots=dir]
// Parts are independent and run at once: boot, units, units2, factions, missile, scenery, scenery2, defence, transport, shotcam, command, battle, cmdbattle, destroy. Needs Google Chrome or Edge installed.
import { chromium } from 'playwright-core';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import fs from 'node:fs';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
const args = process.argv.slice(2);
const shots = (args.find(a => a.startsWith('--shots=')) || '').slice(8);
const names = args.filter(a => !a.startsWith('--'));
if (shots) fs.mkdirSync(shots, { recursive: true });

async function open(browser) {
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const errors = [];
  page.on('pageerror', e => errors.push('pageerror: ' + e.stack));
  page.on('console', m => { if (m.type() === 'error' || /no shore/.test(m.text())) errors.push('console: ' + m.text()); });
  const t0 = Date.now();
  await page.goto(pathToFileURL(path.join(root, 'src/index.html')).href);
  await page.waitForFunction(() => window.__game && (window.__game.ready || window.__game.error), null, { timeout: 60000 });
  const err = await page.evaluate(() => window.__game.error);
  if (err) throw new Error(err);
  return { page, errors, loadMs: Date.now() - t0, shot: n => shots ? page.screenshot({ path: path.join(shots, n + '.png') }) : null };
}
const start = (page, o) => page.evaluate(o => { Object.assign(__game.S, o); __game.startGame(); }, o);

const PARTS = {
  async boot({ page, loadMs, shot }) {
    await page.waitForTimeout(2500); await shot('menu');
    const layout = await page.evaluate(() => {
      const g = __game, bad = [];
      for (const p of g.POINTS) if (!g.inBounds(p.pos.x, p.pos.z) || g.getH(p.pos.x, p.pos.z) < 1) bad.push(p.n);
      for (const s of ['th', 'kh']) for (const b of g.SITES[s]) for (const i of b.items) if (!g.inBounds(i.x, i.z) || g.getH(i.x, i.z) < 1) bad.push(b.n + ':' + i.ty);
      const ports = g.ents.filter(e => e.type === 'port').map(e => ({ t: e.team, ship: !!e.shipPt }));
      return { bad, ports, sea: g.SEA, flags: g.POINTS.length };
    });
    if (layout.bad.length) throw new Error('misplaced: ' + layout.bad);
    if (layout.ports.length !== 2 || layout.ports.some(p => !p.ship)) throw new Error('ports: ' + JSON.stringify(layout.ports));
    await start(page, { size: 64, mode: 'capture', side: 'th' }); await page.waitForTimeout(1200); await shot('spawn');
    return { loadMs, ...layout };
  },
  units: o => units(o, ['inf', 'tank', 'spg', 'aa', 'mlrs', 'hmv']), units2: o => units(o, ['uh60', 'heli', 'jet', 'bomber', 'ship']),
  // every faction's units and structures build, and their weapons exist
  async factions({ page, shot }) {
    await start(page, { size: 32, mode: 'capture', side: 'th', facB: 'cn', facR: 'ru' });
    const r = await page.evaluate(() => { const g = __game, bad = [];
      for (const f in g.FAC) for (const set of ['def', 'sdef']) for (const t in g.FAC[f][set]) for (const w of g.FAC[f][set][t].w) if (!g.W[w]) bad.push(f + t + w);
      return { bad, blue: g.ORDER.map(t => g.unitDef(0, t).n), red: g.ORDER.map(t => g.unitDef(1, t).n) }; });
    if (r.bad.length) throw new Error('missing weapons ' + r.bad);
    // line-up photo of both arsenals
    await page.evaluate(() => { const g = __game; g.spawnSel = g.spawnPoints(0).find(p => p.n === 'Surin'); g.deploy('heli'); const p = g.player; p.pos.y += 30;
      const c = { x: p.pos.x, z: p.pos.z }; g.camYaw = 0; g.camPitch = -.22; p.yaw = 0; let x = -110;
      g.S.size = 0; for (const e of g.ents) if (e.kind === 'unit' && !e.isPlayer) { e.pos.set(0, 0, 0); e.alive = false; }
      for (const t of ['inf', 'tank', 'spg', 'aa', 'mlrs', 'hmv', 'uh60', 'heli', 'jet', 'bomber']) { for (const tm of [0, 1]) { const q = p.pos.clone(); q.x = c.x - x; q.z = c.z + 90 + tm * 45; q.y = g.getH(q.x, q.z) + (['uh60', 'heli', 'jet', 'bomber'].includes(t) ? 5 : 0); const u = g.makeUnit(t, tm, q, Math.PI + .5, false); u.alive = false; u.mesh.visible = true; }
        x += t === 'inf' ? 12 : t === 'jet' ? 32 : 22; } });
    await page.waitForTimeout(400); await shot('lineup'); return { blue: r.blue.join(', '), red: r.red.join(', ') };
  },
  // the owner's must-keep feature: triangle on each incoming missile plus warning text
  async missile({ page, shot }) {
    await start(page, { size: 32, mode: 'capture', side: 'th' });
    await page.evaluate(() => { const g = __game; g.spawnSel = g.spawnPoints(0).find(p => p.n === 'Surin'); g.deploy('jet'); });
    await page.waitForTimeout(600);
    await page.evaluate(() => { const g = __game, p = g.player, e = g.ents.find(e => e.team === 1 && e.type === 'aa'); e.pos.set(p.pos.x + p.fwd.x * 2600, 0, p.pos.z + p.fwd.z * 2600); e.pos.y = g.getH(e.pos.x, e.pos.z); e.mesh.position.copy(e.pos); e.mesh.updateMatrixWorld(true);
      if (!g.fire(e, 0, p.pos.clone(), p)) throw new Error('SAM did not fire'); });
    await page.waitForTimeout(500); await shot('missile');
    const r = await page.evaluate(() => ({ tri: [...document.querySelectorAll('.mw')].filter(e => e.style.display !== 'none').map(e => e.textContent), warn: document.getElementById('warn').textContent, paused: __game.paused }));
    if (!r.tri.length || !/MISSILE/.test(r.warn)) throw new Error('no missile warning ' + JSON.stringify(r));
    return r;
  },
  scenery: o => scenery(o, 0), scenery2: o => scenery(o, 1),
  // C-RAM and SAMs stop part of a salvo, and are neither units nor objectives
  async defence({ page, shot }) {
    await start(page, { size: 32, mode: 'destroy', side: 'th', facB: 'us', facR: 'ru' });
    return page.evaluate(async () => { const g = __game, aux = g.ents.filter(e => e.def.aux); if (aux.length < 20) throw new Error('only ' + aux.length + ' point defences');
      if ([...document.querySelectorAll('.sc span')].some(s => /RAM|CIWS|NASAMS/.test(s.textContent))) throw new Error('defences listed as objectives');
      const base = g.SITES.th.find(s => s.n === 'Surin'), out = {};
      for (const [key, n, dist, alt] of [['kalibr', 12, 30000, 400], ['isk', 6, 60000, 25000], ['koal', 20, 6000, 2500], ['fab3000', 6, 7000, 5000]]) {
        const w = g.W[key], i0 = g.TS[0].intc; let left = [];
        for (let i = 0; i < n; i++) { const tp = g.player ? null : 0, y = g.getH(base.x, base.z), pos = g.POINTS[0].pos.clone().set(base.x + 300 + i * 40, y + alt, base.z - dist), tpt = pos.clone().set(base.x + (i % 5) * 60 - 100, y, base.z);
          const vel = tpt.clone().sub(pos).normalize().multiplyScalar(w.spd || 250); const ow = g.ents.find(e => e.team === 1 && e.kind === 'struct');
          const m = new (g.renderer.info.constructor)(); const o = { w, key, team: 1, owner: ow, pos, vel, life: 200, g: 0, vis: w.k === 'bomb' ? 'bomb' : w.k === 'shell' ? 'shell' : 'missile', trail: false, turn: w.turn || 0, maxSpd: w.spd, spd: w.spd, loft: 0, tpt: w.k === 'shell' ? null : tpt };
          o.mesh = ow.mesh.clone(false); g.projs.push(o); left.push(o); }
        for (let s = 0; s < 6000 && left.some(o => !o.gone && !o.dead); s++) g.step(.03);
        out[key] = `${left.filter(o => o.dead).length}/${n} shot down`; if (key !== 'isk' && !left.some(o => o.dead)) throw new Error(key + ' never intercepted ' + JSON.stringify(out)); }
      return out; });
  },
  async transport({ page, shot }) {
    await start(page, { size: 64, mode: 'capture', side: 'th', allies: 1 });
    const r = await page.evaluate(() => { const g = __game; g.spawnSel = g.spawnPoints(0).find(p => p.n === 'Aranyaprathet'); g.deploy('hmv'); const v = g.player, n = v.cargo ? v.cargo.length : 0; if (!n) return { err: 'no squad' };
      g.step(.05); if (g.live.some(e => e.in)) return { err: 'passengers still in the fight' }; g.playerBoard(); const after = v.cargo.length; g.step(.05); return { n, after }; });
    if (r.err || r.after) throw new Error(JSON.stringify(r));
    await page.waitForTimeout(1500); await shot('humvee');
    // ride as infantry, then the AI airlift and road driving
    const q = await page.evaluate(async () => { const g = __game; g.redeploy(); await new Promise(r => setTimeout(r, 250)); g.deploy('inf'); const p = g.player, v = g.makeUnit('hmv', 0, p.pos.clone().add({ x: 6, y: 0, z: 0 }), 0, false); g.step(.02); g.playerBoard(); if (!p.in) throw new Error('could not board');
      const from = p.pos.clone(); for (let i = 0; i < 600; i++) g.step(.05); if (p.alive && p.pos.distanceTo(from) < 100 && p.in) throw new Error('did not travel'); if (p.alive) { g.playerBoard(); if (p.in) throw new Error('could not get out'); }
      const spd = [], h = g.ents.filter(e => e.alive && e.type === 'hmv'); let road = 0, far = 0; for (const e of h) if (e.ai.path) { far++; const n = g.geoRoad(e.pos.x, e.pos.z, 200); if (n && n.d < 25) road++; }
      // one Black Hawk, 4 km out: must land, unload, fly home and reload
      const P = g.POINTS.find(p => p.n === 'Phanom Rung'), at = P.pos.clone(); at.x += 4000; at.y = g.getH(at.x, at.z) + 60; const b = g.makeUnit('uh60', 0, at, 0, false); for (let i = 0; i < 6; i++) g.boardUnit(g.makeUnit('inf', 0, at, 0, false), b);
      b.ai.goal = P.pos.clone(); b.ai.goal.x += 20; b.ai.goalC = b.ai.goal.clone(); b.ai.gt = 1e9; b.hp = 1e9; let t = 0, drop = 0, reload = 0; const troops = b.cargo.slice();
      for (; t < 40000 && !reload; t++) { g.step(.05); if (!drop && !b.cargo.length) { drop = t * .05; b.pos.x = g.SITES.th[1].x + 500; b.pos.z = g.SITES.th[1].z; b.pos.y = g.getH(b.pos.x, b.pos.z) + 80; g.S.size = 200; } else if (drop && b.cargo.length) reload = t * .05; if (t % 300 === 0) await new Promise(r => setTimeout(r)); if (t > 3000 && !drop) break; if (drop && t * .05 > drop + 120) break; }
      return { trucks: h.length, withRoute: far, onRoad: road, airlifts: drop && Math.min(...troops.map(u => u.alive ? u.pos.distanceTo(P.pos) : 0)) < 400 ? 1 : 0, dropAfter: drop, reloadAfter: reload, dbg: [b.ai.rtb, b.pos.distanceTo(b.ai.goal || b.pos)] }; });
    if (!q.airlifts || !q.reloadAfter) throw new Error('no helicopter delivered troops ' + JSON.stringify(q)); return { squad: r.n, ...q };
  },
  async shotcam({ page, shot }) {
    await start(page, { size: 32, mode: 'capture', side: 'th', facB: 'us' });
    await page.evaluate(() => { const g = __game; g.spawnSel = g.spawnPoints(0).find(p => p.n === 'Aranyaprathet'); g.deploy('mlrs'); });
    await page.waitForTimeout(400);
    const f = await page.evaluate(() => { const g = __game, p = g.player, t = p.pos.clone(); t.x += 5000; t.y = g.getH(t.x, t.z); if (!g.fire(p, 0, t, null)) throw new Error('did not fire'); return p.pos.toArray(); });
    await page.keyboard.press('KeyT'); await page.waitForTimeout(1800); await shot('shotcam_flight');
    const a = await page.evaluate(() => ({ on: !!__game.shotCam, txt: document.getElementById('sc').textContent }));
    if (!a.on || !/GMLRS/.test(a.txt)) throw new Error('camera not following ' + JSON.stringify(a));
    // hold the left button and move the mouse: the aim point follows
    const t0 = await page.evaluate(() => __game.shotCam.p.tpt.toArray()); await page.mouse.move(640, 360); await page.mouse.down(); await page.mouse.move(700, 360, { steps: 3 }); await page.mouse.up();
    const steer = await page.evaluate(t => __game.shotCam ? Math.round(__game.shotCam.p.tpt.toArray().reduce((a, v, i) => a + Math.abs(v - t[i]), 0)) : -1, t0); if (steer <= 0) throw new Error('steering does nothing');
    await page.waitForFunction(() => !__game.shotCam || __game.shotCam.at, null, { timeout: 30000 }); await page.waitForTimeout(900); await shot('shotcam_impact');
    const res = await page.evaluate(() => __game.stats.lastShot); await page.waitForFunction(() => !__game.shotCam, null, { timeout: 8000 });
    const back = await page.evaluate(() => ({ paused: __game.paused, state: __game.state })); if (back.paused || back.state !== 'play') throw new Error(JSON.stringify(back));
    return { flight: a.txt.slice(0, 70), steeredM: steer, result: res };
  },
  async command({ page, shot }) {
    await start(page, { size: 64, mode: 'capture', side: 'th', role: 'command', facB: 'us', facR: 'cn' });
    await page.waitForTimeout(2500); await shot('command');
    if (await page.evaluate(() => __game.state) !== 'cmd') throw new Error('not commanding');
    await page.mouse.move(300, 120); await page.mouse.down(); await page.mouse.move(900, 460, { steps: 4 }); await page.mouse.up();
    const boxed = await page.evaluate(() => __game.rts.sel.size); if (!boxed) throw new Error('box select found nothing');
    await page.mouse.click(700, 260, { button: 'right' }); const ordered = await page.evaluate(() => [...__game.rts.sel].filter(u => u.ai.ord).length); if (!ordered) throw new Error('order not given');
    await page.waitForTimeout(400); await shot('command_order');
    // strict units obey, wait and hold; free units move on their own
    const r = await page.evaluate(async () => { const g = __game, R = g.rts, go = async n => { for (let i = 0; i < n; i++) { g.step(.05); if (i % 200 === 0) await new Promise(r => setTimeout(r)); } };
      const mine = () => g.live.filter(e => e.team === 0 && e.kind === 'unit' && e.def.dom === 'ground'); R.auto = 0; for (const u of mine()) { u.ai.ord = null; u.ai.goal = null; }
      await go(60); const p0 = new Map(mine().filter(u => !u.ai.tgt).map(u => [u, u.pos.clone()])); await go(400); let moved = 0, n = 0; for (const [u, p] of p0) if (u.alive && !u.in) { n++; if (u.pos.distanceTo(p) > 60) moved++; }
      const tank = mine().find(u => u.type === 'tank' && u.pos.y > 1), t = tank.pos.clone(); const rd = g.geoRoad(t.x, t.z, 9000); g.setSel([tank]); const dst = t.clone(); dst.x = rd.x + 150; dst.z = rd.z; g.giveOrder(dst, null); const d0 = tank.pos.distanceTo(dst); await go(600); const d1 = tank.pos.distanceTo(tank.ai.ord ? tank.ai.ord.pt : dst);
      R.auto = 2; for (const u of mine()) if (!u.ai.ord) u.ai.goal = null; const q0 = new Map(mine().map(u => [u, u.pos.clone()])); await go(600); let free = 0; for (const [u, p] of q0) if (u.pos.distanceTo(p) > 60) free++;
      const sup = g.TS.map(t => Math.round(t.sup)); const before = g.live.filter(e => e.team === 0 && e.type === 'inf').length; return { strictMoved: moved + '/' + n, tankOrder: Math.round(d0) + ' -> ' + Math.round(d1) + ' m', tankAlive: tank.alive, freeMoved: free + '/' + q0.size, supply: sup, focus: g.TS.map(t => t.focus.map(p => p.n)) }; });
    if (+r.strictMoved.split('/')[0] > r.strictMoved.split('/')[1] * .1) throw new Error('strict units wander ' + JSON.stringify(r));
    // take over one unit and give it back
    await page.evaluate(() => { const g = __game; g.possess(g.live.find(e => e.team === 0 && e.type === 'tank' && !e.in)); }); await page.waitForTimeout(600); await shot('possess');
    if (await page.evaluate(() => __game.state + __game.player.isPlayer) !== 'playtrue') throw new Error('possess failed');
    await page.keyboard.press('KeyJ'); await page.waitForTimeout(300); if (await page.evaluate(() => __game.state) !== 'cmd') throw new Error('did not return to command');
    await page.keyboard.press('KeyM'); await page.waitForTimeout(900); await shot('command_map');
    return { boxed, ordered, ...r };
  },
  battle: opts => battle(opts, { size: 128, mode: 'capture', side: 'th', facB: 'cn', facR: 'ru' }),
  cmdbattle: opts => battle(opts, { size: 128, mode: 'capture', side: 'kh', role: 'command', facB: 'ru', facR: 'us' }),
  destroy: opts => battle(opts, { size: 64, mode: 'destroy', side: 'kh' }),
};
async function units({ page, shot }, types) {
    await start(page, { size: 32, mode: 'capture', side: 'kh' });
    const out = {};
    for (const ty of types) {
      await page.evaluate(() => { if (__game.state === 'play') __game.redeploy(); }); await page.waitForTimeout(250);
      await page.evaluate(ty => { const g = __game; g.spawnSel = g.spawnPoints(0).find(p => p.n === 'Poipet'); g.deploy(ty); }, ty);
      await page.waitForTimeout(1500); await shot('unit_' + ty);
      out[ty] = await page.evaluate(() => { const g = __game, p = g.player; if (!p || !p.alive || g.paused) return 'DEAD ' + g.state + (g.paused ? ' paused' : '');
        for (let i = 0; i < p.def.w.length; i++) g.fire(p, i, p.pos.clone().add({ x: Math.sin(p.yaw) * 900, y: 0, z: Math.cos(p.yaw) * 900 }), null);
        return { alt: Math.round(p.pos.y - Math.max(0, g.getH(p.pos.x, p.pos.z))), calls: g.renderer.info.render.calls, tris: g.renderer.info.render.triangles, nodes: g.TER.nodes.size }; });
      if (typeof out[ty] === 'string') throw new Error(ty + ' ' + out[ty]);
    }
    await page.keyboard.press('KeyM'); await page.waitForTimeout(600); await shot('bigmap_' + types.length);
    return out;
  }
async function scenery({ page, shot }, half) {
    await start(page, { size: 32, mode: 'capture', side: 'th' });
    for (const [n, flag, lat, lon, alt, yaw, ty] of [['cliff', 'Kantharalak', 14.33, 104.68, 420, Math.PI, 'heli'], ['cardamom', 'Trat', 12.05, 102.75, 1500, 1.3, 'heli'], ['kohchang', 'Trat', 12.17, 102.45, 900, -2.6, 'heli'], ['ground', 'Phu Sing', 14.40, 104.13, 3, Math.PI, 'heli'], ['road', 'road', 13.69, 102.45, 22, 0, 'heli'], ['base', 'Surin', 14.853, 103.4525, 60, 2.6, 'heli']].filter((v, i) => i % 2 === half)) {
      await page.evaluate(() => { if (__game.state === 'play') __game.redeploy(); }); await page.waitForTimeout(250);
      await page.evaluate(([lat, lon, alt, yaw, ty, n]) => { const g = __game; g.spawnSel = g.spawnPoints(0)[0]; g.deploy(ty); let p = g.geo(lat, lon); if (n === 'road') { const r = g.geoRoad(p.x, p.z, 20000), E = g.RD.e[r.e].p, i = r.i * 2; p = r; yaw = Math.atan2(E[i + 2] - E[i], E[i + 3] - E[i + 1]); } g.player.pos.set(p.x, Math.max(0, g.getH(p.x, p.z)) + alt, p.z); g.player.yaw = g.camYaw = yaw; }, [lat, lon, alt, yaw, ty, n]);
      await page.waitForTimeout(3500); await shot('scene_' + n);
    }
    return page.evaluate(() => { const i = __game.renderer.info; return { roadTiles: [...__game.RD.tiles.values()].filter(t => t.m).length, nodes: __game.TER.nodes.size, geometries: i.memory.geometries, tris: i.render.triangles }; });
  }
async function battle({ page }, o) {
  await start(page, o);
  // fast-forward in slices, within a fixed wall-clock budget
  return page.evaluate(async () => {
    const g = __game, t0 = performance.now(), p0 = new Map(g.ents.filter(e => e.kind === 'unit').map(e => [e, e.pos.clone()]));
    let n = 0, worst = 0, kills = 0; const own0 = g.POINTS.map(p => p.owner), dead = new Set();
    while (performance.now() - t0 < 40000 && g.state !== 'end') { const s = performance.now(); g.step(0.05); worst = Math.max(worst, performance.now() - s); n++;
      for (const e of g.ents) if (!e.alive) dead.add(e); if (n % 100 === 0) await new Promise(r => setTimeout(r)); }
    for (const e of g.ents) if (e.alive && !Number.isFinite(e.pos.x + e.pos.y + e.pos.z)) throw new Error('NaN position ' + e.type);
    if (n * .05 < 120) throw new Error('match ended after ' + n + ' steps');
    const live = g.ents.filter(e => e.alive && e.kind === 'unit'), by = {}; for (const e of live) by[e.team + e.type] = (by[e.team + e.type] || 0) + 1;
    let stuck = 0, ground = 0; for (const [e, p] of p0) if (e.alive && e.def.dom === 'ground') { ground++; if (e.pos.distanceTo(p) < 40 && !e.ai.tgt) stuck++; }
    return { simSeconds: Math.round(n * .05), msPerStep: +((performance.now() - t0) / n).toFixed(2), worstMs: Math.round(worst), dead: dead.size, flagsChanged: g.POINTS.filter((p, i) => p.owner !== own0[i]).map(p => p.n),
      structsLost: [...dead].filter(e => e.kind === 'struct').map(e => e.team + e.type), tickets: g.TS.map(t => t.tickets), shotDown: g.TS.map(t => t.intc), stuck: stuck + '/' + ground, oob: live.filter(e => !g.inBounds(e.pos.x, e.pos.z)).length, state: g.state, by: JSON.stringify(by) };
  });
}
const launch = async () => { for (const channel of ['chrome', 'msedge']) try { return await chromium.launch({ channel, args: ['--use-angle=d3d11', '--ignore-gpu-blocklist', '--enable-gpu'] }); } catch (e) { var last = e; } throw last; };
const browser = await launch();
let fail = 0;
await Promise.all((names.length ? names : Object.keys(PARTS)).map(async n => {
  const t = Date.now(); let ctx;
  try { ctx = await open(browser); const r = await PARTS[n](ctx); if (ctx.errors.length) throw new Error(ctx.errors.slice(0, 4).join('\n')); console.log(`PASS ${n} (${((Date.now() - t) / 1000).toFixed(0)}s)`, r); }
  catch (e) { fail++; console.log(`FAIL ${n}:`, e.message, ctx ? ctx.errors.slice(0, 4).join('\n') : ''); }
}));
await browser.close();
process.exit(fail ? 1 : 0);
