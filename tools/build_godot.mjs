// Export data from the Electron game, then build dist/SteelFront-Godot-<version>.exe. Usage: npm run godot:dist
// Needs in tools/.godot/ (both from the official Godot 4.8 release): Godot_v4.8-stable_win64_console.exe with its
// companion Godot_v4.8-stable_win64.exe, and windows_release_x86_64.exe out of the export templates archive.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), bin = path.join(root, 'tools/.godot'), godot = path.join(bin, 'Godot_v4.8-stable_win64_console.exe');
for (const f of [godot, path.join(bin, 'windows_release_x86_64.exe')]) if (!fs.existsSync(f)) { console.error('Missing ' + f + '\nSee the top of tools/build_godot.mjs.'); process.exit(1); }
const run = (c, a) => { const r = spawnSync(c, a, { cwd: root, stdio: ['ignore', 'inherit', 'inherit'] }); if (r.status) process.exit(r.status || 1); };
run(process.execPath, ['tools/export_godot.mjs']);
const out = path.join(root, 'dist', 'SteelFront-Godot-0.2.0.exe'); fs.mkdirSync(path.dirname(out), { recursive: true }); fs.rmSync(out, { force: true });
run(godot, ['--headless', '--path', 'godot', '--import']);
run(godot, ['--headless', '--path', 'godot', '--export-release', 'Windows', out]);
if (!fs.existsSync(out)) { console.error('Export failed'); process.exit(1); }
console.log(out, Math.round(fs.statSync(out).size / 1048576) + ' MB');
