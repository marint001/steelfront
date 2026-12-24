// Starts the real desktop app, plays a few seconds on the GPU and reports frame time. Usage: node tests/electron.mjs [shot.png] [packaged.exe]
import { _electron } from 'playwright-core';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import electron from 'electron';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
const app = await _electron.launch(process.argv[3] ? { executablePath: process.argv[3] } : { executablePath: electron, args: [root] });
const page = await app.firstWindow(), errors = [];
page.on('pageerror', e => errors.push(e.message));
await page.waitForFunction(() => window.__game && (__game.ready || __game.error), null, { timeout: 60000 });
const r = await page.evaluate(async () => { if (__game.error) return { error: __game.error }; const g = __game; Object.assign(g.S, { size: 128, mode: 'capture', side: 'th' }); g.startGame(); g.spawnSel = g.spawnPoints(0).find(p => p.n === 'Aranyaprathet'); g.deploy('tank');
  await new Promise(r => setTimeout(r, 2000)); const t = []; let l = performance.now(); await new Promise(done => { const f = n => { t.push(n - l); l = n; t.length < 240 ? requestAnimationFrame(f) : done(); }; requestAnimationFrame(f); }); t.shift(); t.sort((a, b) => a - b);
  const gl = g.renderer.getContext(), x = gl.getExtension('WEBGL_debug_renderer_info'); return { gpu: x && gl.getParameter(x.UNMASKED_RENDERER_WEBGL), medianMs: +t[t.length >> 1].toFixed(1), p99Ms: +t[Math.floor(t.length * .99)].toFixed(1), state: g.state }; });
if (process.argv[2]) await page.screenshot({ path: process.argv[2] });
await app.close(); console.log(r, errors); process.exit(r.error || errors.length ? 1 : 0);
