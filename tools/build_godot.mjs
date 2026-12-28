// Export data from the Electron game, then build dist/SteelFront-Godot-<version>.exe. Usage: npm run godot:dist
// With --mac (npm run godot:mac) it builds the two Mac apps and the source package for somebody with a Mac instead, from the data as it is.
// Needs in tools/.godot/ (both from the official Godot 4.8 release): Godot_v4.8-stable_win64_console.exe with its
// companion Godot_v4.8-stable_win64.exe, and windows_release_x86_64.exe (for --mac: macos.zip) out of the export templates archive.
// On a Mac use tools/mac.sh.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), bin = path.join(root, 'tools/.godot'), godot = path.join(bin, 'Godot_v4.8-stable_win64_console.exe');
const mac = process.argv.includes('--mac'), version = fs.readFileSync(path.join(root, 'godot/project.godot'), 'utf8').match(/config\/version="(.*)"/)[1];
for (const f of [godot, path.join(bin, mac ? 'macos.zip' : 'windows_release_x86_64.exe')]) if (!fs.existsSync(f)) { console.error('Missing ' + f + '\nSee the top of tools/build_godot.mjs.'); process.exit(1); }
const run = (c, a) => { const r = spawnSync(c, a, { cwd: root, stdio: ['ignore', 'inherit', 'inherit'] }); if (r.status) process.exit(r.status || 1); };
const make = (preset, name) => { const out = path.join(root, 'dist', name); fs.mkdirSync(path.dirname(out), { recursive: true }); fs.rmSync(out, { force: true }); if (preset) run(godot, ['--headless', '--path', 'godot', '--export-release', preset, out]); return out; };
const done = out => { if (!fs.existsSync(out)) { console.error('Export failed: ' + out); process.exit(1); } console.log(out, Math.round(fs.statSync(out).size / 1048576) + ' MB'); };
if (!mac) {
  run(process.execPath, ['tools/export_godot.mjs']);
  // the C++ part: without its compiler the game is built without it and calculates everything in GDScript, slower
  if (spawnSync(process.execPath, ['tools/build_native.mjs'], { cwd: root, stdio: 'inherit' }).status) { console.warn('WARNING: built WITHOUT the C++ library.'); fs.rmSync(path.join(root, 'godot/bin/steelfront.dll'), { force: true }); }
}
run(godot, ['--headless', '--path', 'godot', '--import']);
if (!mac) done(make('Windows', `SteelFront-Godot-${version}.exe`));
else {
  done(make('macOS', `SteelFront-Godot-${version}-mac-arm64.zip`)); done(make('macOS Intel', `SteelFront-Godot-${version}-mac-x86_64.zip`));
  // everything git knows or would add, without the owner's editor settings and reference pictures, and the old version
  const list = spawnSync('git', ['ls-files', '-co', '--exclude-standard', '-z'], { cwd: root, encoding: 'utf8' }).stdout.split('\0').filter(f => f && !/^(legacy|images)\/|\.code-workspace$/.test(f) && fs.existsSync(path.join(root, f)));
  const out = make('', `SteelFront-source-${version}.zip`), tmp = path.join(root, 'dist/.pack'); fs.rmSync(tmp, { recursive: true, force: true }); for (const f of list) fs.cpSync(path.join(root, f), path.join(tmp, 'SteelFront', f));
  run(path.join(process.env.SystemRoot || 'C:/Windows', 'System32/tar.exe'), ['-a', '-c', '-f', out, '-C', tmp, 'SteelFront']); fs.rmSync(tmp, { recursive: true }); done(out);
}
