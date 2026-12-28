// Builds the C++ part of the game (native/src -> godot/bin/steelfront.dll), only the files that changed. Usage: node tools/build_native.mjs [--all]
// Needs one folder with the tools, by default tools/.godot/cpp of the main checkout, or SF_CPP=<folder>:
//   llvm/       https://github.com/mstorsjo/llvm-mingw (ucrt-x86_64 zip, 20261215 was used)
//   godot-cpp/  https://github.com/godotengine/godot-cpp, tag 10.0.1-stable. Built once by this script, 1.5 minutes
//   py/         a Python venv with scons (python -m venv py, then pip install scons), only for that
// Without the library the game runs with its GDScript rules, only slower.
import { spawn, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), src = path.join(root, 'native/src'), obj = path.join(root, 'native/build'), dll = path.join(root, 'godot/bin/steelfront.dll');
const git = spawnSync('git', ['rev-parse', '--path-format=absolute', '--git-common-dir'], { cwd: root, encoding: 'utf8' }).stdout?.trim();
const cpp = [process.env.SF_CPP, path.join(root, 'tools/.godot/cpp'), git && path.join(path.dirname(git), 'tools/.godot/cpp')].find(d => d && fs.existsSync(path.join(d, 'godot-cpp/SConstruct')));
if (!cpp) { console.error('C++ tools are missing, see the top of tools/build_native.mjs.'); process.exit(1); }
const gd = path.join(cpp, 'godot-cpp'), lib = path.join(gd, 'bin/libgodot-cpp.windows.template_release.x86_64.a'), gxx = path.join(cpp, 'llvm/bin/clang++.exe'), env = { ...process.env, PATH: path.join(cpp, 'llvm/bin') + path.delimiter + process.env.PATH };
if (!fs.existsSync(lib)) {
  const r = spawnSync(path.join(cpp, 'py/Scripts/scons.exe'), ['platform=windows', 'target=template_release', 'api_version=4.8', 'use_mingw=yes', 'use_llvm=yes', 'arch=x86_64', 'use_static_cpp=yes', '-j8'], { cwd: gd, stdio: 'inherit', env });
  if (r.status !== 0) process.exit(1);
}
// -ffp-contract=off: the same answers as GDScript, no fused floating point
const flags = ['-std=c++17', '-O3', '-Wall', '-Wno-unused-parameter', '-ffp-contract=off', '-fno-exceptions', '-ffunction-sections', '-fdata-sections', '-fvisibility=hidden', '-DGDEXTENSION', '-DWINDOWS_ENABLED', '-DTHREADS_ENABLED', '-DNDEBUG',
  ...['include', 'gen/include', 'gdextension'].flatMap(d => ['-isystem', path.join(gd, d)])];
fs.mkdirSync(obj, { recursive: true }); fs.mkdirSync(path.dirname(dll), { recursive: true });
const time = f => fs.existsSync(f) ? fs.statSync(f).mtimeMs : 0, all = fs.readdirSync(src), every = process.argv.includes('--all');
const headers = Math.max(time(fileURLToPath(import.meta.url)), time(lib), ...all.filter(f => /\.h(pp)?$/.test(f)).map(f => time(path.join(src, f))));
const files = all.filter(f => f.endsWith('.cpp')), out = f => path.join(obj, f.replace(/cpp$/, 'o')), todo = files.filter(f => every || time(out(f)) < Math.max(headers, time(path.join(src, f))));
const run = a => new Promise(ok => spawn(gxx, a, { stdio: 'inherit', env }).on('error', () => ok(false)).on('close', c => ok(c === 0)));
const good = await Promise.all(todo.map(f => run([...flags, '-c', path.join(src, f), '-o', out(f)])));
if (good.includes(false)) process.exit(1);
if (Math.max(...files.map(f => time(out(f)))) > time(dll)) if (!await run(['-shared', '-static', '-s', '-fvisibility=hidden', '-Wl,--gc-sections', '-Wl,--no-undefined', ...files.map(out), lib, '-o', dll])) process.exit(1);
console.log(`${dll} (${todo.length} of ${files.length} files compiled)`);
