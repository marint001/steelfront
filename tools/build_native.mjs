// Builds the C++ part of the game (native/src -> godot/bin/steelfront.dll). Usage: node tools/build_native.mjs [--clean]
// Needs one folder with the tools, by default tools/.godot/cpp of the main checkout, or SF_CPP=<folder>:
//   llvm/       https://github.com/mstorsjo/llvm-mingw (ucrt-x86_64 zip, 20261215 was used)
//   godot-cpp/  https://github.com/godotengine/godot-cpp, tag 10.0.1-stable
//   py/         a Python venv with scons (python -m venv py, then pip install scons)
// Without the library the game runs with its GDScript rules, only slower.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
const git = spawnSync('git', ['rev-parse', '--path-format=absolute', '--git-common-dir'], { cwd: root, encoding: 'utf8' }).stdout.trim();
const cpp = [process.env.SF_CPP, path.join(root, 'tools/.godot/cpp'), git && path.join(path.dirname(git), 'tools/.godot/cpp')].find(d => d && fs.existsSync(path.join(d, 'godot-cpp/SConstruct')));
if (!cpp) { console.error('C++ tools are missing, see the top of tools/build_native.mjs.'); process.exit(1); }
const args = ['platform=windows', 'target=template_release', 'api_version=4.8', 'use_mingw=yes', 'use_llvm=yes', 'arch=x86_64', 'use_static_cpp=yes', '-j8'];
if (process.argv.includes('--clean')) for (const f of fs.readdirSync(path.join(root, 'native')).filter(f => f === 'build')) fs.rmSync(path.join(root, 'native', f), { recursive: true });
const r = spawnSync(path.join(cpp, 'py/Scripts/scons.exe'), args, { cwd: path.join(root, 'native'), stdio: 'inherit', env: { ...process.env, SF_CPP: cpp, PATH: path.join(cpp, 'llvm/bin') + path.delimiter + process.env.PATH } });
process.exit(r.status ?? 1);
