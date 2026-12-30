// The tools that build the C++ part of the game: says what is missing and downloads it. Used by build-exe.bat and tools/build_native.mjs.
// Usage: node tools/get_cpp.mjs          downloads what is missing (once, about 200 MB)
//        node tools/get_cpp.mjs --check  only looks: exit code 0 = everything is there
//        node tools/get_cpp.mjs --help   how to do it by hand
// Only the PC that builds the .exe needs them, players do not. The folder is tools/.godot/cpp (not in git), or SF_CPP=<folder>.
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url))), home = path.join(root, 'tools/.godot/cpp');
// Always these versions: the library must fit Godot 4.8. A new version needs its new checksum here
const LLVM = 'llvm-mingw-20261215-ucrt-x86_64', LLVM_URL = `https://github.com/mstorsjo/llvm-mingw/releases/download/20261215/${LLVM}.zip`, LLVM_SHA = '3a8a99a53ba23f48e8f9c41214e3170a97aeb1b0b7d9dd2eb4e2c514669a2797';
const GD = '7d69bf214ce5f4bd2a75ce9047f606bdd536e679', GD_URL = `https://codeload.github.com/godotengine/godot-cpp/zip/${GD}`; // tag 10.0.1-stable
const SCONS = '4.11.1';

export const libOf = dir => path.join(dir, 'godot-cpp/bin/libgodot-cpp.windows.template_release.x86_64.a');
export function folder() { // where the tools are, or where they will go
  const git = spawnSync('git', ['rev-parse', '--path-format=absolute', '--git-common-dir'], { cwd: root, encoding: 'utf8' }).stdout?.trim();
  return process.env.SF_CPP || [home, git && path.join(path.dirname(git), 'tools/.godot/cpp')].find(d => d && fs.existsSync(path.join(d, 'godot-cpp/SConstruct'))) || home;
}
export function missing(dir) { // scons is only needed until godot-cpp has been built once
  const has = f => fs.existsSync(path.join(dir, f));
  return [!has('llvm/bin/clang++.exe') && 'llvm', !has('godot-cpp/SConstruct') && 'godot-cpp', !fs.existsSync(libOf(dir)) && !has('py/Scripts/scons.exe') && 'py'].filter(Boolean);
}
const NAME = { llvm: 'the C++ compiler (llvm-mingw)', 'godot-cpp': 'the Godot C++ files (godot-cpp)', py: 'the build program (scons)' };
export const help = dir => `
How to install the C++ tools by hand, into the folder
  ${dir}
1. Compiler: download ${LLVM_URL}
   Unpack it and rename the folder "${LLVM}" to "llvm".
   Right when this file exists: llvm\\bin\\clang++.exe
2. godot-cpp: download ${GD_URL}
   Unpack it and rename the folder "godot-cpp-${GD.slice(0, 7)}..." to "godot-cpp".
   Right when this file exists: godot-cpp\\SConstruct
3. Python 3 from https://www.python.org/downloads/ (or: winget install Python.Python.3.12), then in the folder above:
     python -m venv py
     py\\Scripts\\python.exe -m pip install scons==${SCONS}
Then start build-exe.bat again. Or copy the whole folder from a PC where the build works, without "py", when godot-cpp was built there.
`;

async function download(url, file, sha) {
  const r = await fetch(url); if (!r.ok) throw new Error(`${url} answered ${r.status}`);
  const all = +r.headers.get('content-length') || 0, hash = createHash('sha256'), out = fs.openSync(file, 'w'); let n = 0, told = 0;
  try {
    for await (const b of r.body) {
      fs.writeSync(out, b); hash.update(b); n += b.length;
      if (n - told > 2e7) { told = n; console.log(`  ${Math.round(n / 1e6)}${all ? ' of ' + Math.round(all / 1e6) : ''} MB`); }
    }
  } finally { fs.closeSync(out); }
  if (all && n !== all) throw new Error('the download stopped early');
  if (sha && hash.digest('hex') !== sha) throw new Error('the file is not the expected one (checksum), it was not used');
}
async function move(a, b) { // a virus scanner may still hold new files for a moment
  for (let i = 0; ; i++) try { return fs.renameSync(a, b); } catch (e) { if (i > 20) throw e; await new Promise(ok => setTimeout(ok, 500)); }
}
async function unpack(url, sha, inner, tmp, to) { // the folder gets its real name only when it is complete
  const zip = path.join(tmp, inner + '.zip'), dir = path.join(tmp, inner + '.dir'); fs.mkdirSync(dir, { recursive: true });
  await download(url, zip, sha); console.log('  unpacking...');
  if (spawnSync(path.join(process.env.SystemRoot || 'C:/Windows', 'System32/tar.exe'), ['-xf', zip, '-C', dir], { stdio: 'inherit' }).status !== 0) throw new Error('unpacking failed');
  if (fs.existsSync(to)) throw new Error(`${to} is there but not complete. Delete or rename it and try again`);
  await move(path.join(dir, inner), to);
}
function python() { // the "python" of Windows itself only opens the store: ask each one for its version
  for (const c of [['py', '-3'], ['python'], ['python3']]) if (/^3\.(\d+)/.exec(spawnSync(c[0], [...c.slice(1), '-c', 'import sys, venv, ensurepip; print(sys.version)'], { encoding: 'utf8' }).stdout || '')?.[1] >= 9) return c;
  throw new Error('Python 3 is missing. Install it from https://www.python.org/downloads/ (or: winget install Python.Python.3.12) and try again');
}
async function install(dir) {
  const need = missing(dir), py = need.includes('py') && python(); // before the large downloads
  fs.mkdirSync(dir, { recursive: true }); const tmp = fs.mkdtempSync(path.join(dir, '.new-'));
  try {
    for (const k of need) {
      console.log(`Getting ${NAME[k]}...`);
      if (k === 'llvm') await unpack(LLVM_URL, LLVM_SHA, LLVM, tmp, path.join(dir, 'llvm'));
      else if (k === 'godot-cpp') await unpack(GD_URL, '', 'godot-cpp-' + GD, tmp, path.join(dir, 'godot-cpp'));
      else for (const [c, ...a] of [[...py, '-m', 'venv', path.join(dir, 'py')], [path.join(dir, 'py/Scripts/python.exe'), '-m', 'pip', 'install', '-q', '--disable-pip-version-check', 'scons==' + SCONS]])
        if (spawnSync(c, a, { stdio: 'inherit' }).status !== 0) throw new Error('installing scons failed');
    }
  } finally { fs.rmSync(tmp, { recursive: true, force: true, maxRetries: 10, retryDelay: 300 }); }
  const left = missing(dir); if (left.length) throw new Error('still missing: ' + left.map(k => NAME[k]).join(', '));
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const dir = folder(), need = missing(dir);
  if (process.argv.includes('--help')) console.log(help(dir));
  else if (!need.length) console.log('The C++ tools are there: ' + dir);
  else if (process.argv.includes('--check')) { console.log('Missing for the C++ part of the game:\n' + need.map(k => '  - ' + NAME[k]).join('\n')); process.exitCode = 1; }
  else try { await install(dir); console.log('The C++ tools are ready: ' + dir); } catch (e) { console.error(`\nThe C++ tools could not be installed: ${e.message}${e.cause ? ' (' + (e.cause.code || e.cause.message) + ')' : ''}.\n${help(dir)}`); process.exitCode = 1; }
}
