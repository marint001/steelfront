// Joins src/data/sea.js (tools/build_sea.mjs) to the map of the Electron game: more rows in the south, the origin stays where it is. Used by the export.
import fs from 'node:fs'; import zlib from 'node:zlib';
export function withSea(file, sea) {
  const win = {}; for (const f of [file, sea]) new Function('window', fs.readFileSync(f, 'utf8'))(win);
  const M = win.SF_MAP, S = win.SF_SEA, un = s => zlib.inflateSync(Buffer.from(s, 'base64')), raw = un(M.h), row = M.meta.w * 2;
  // every row holds its own differences, so rows can be put together as they are
  M.h = zlib.deflateSync(Buffer.concat([raw.subarray(0, S.from * row), un(S.rows)]), { level: 3 }).toString('base64');
  M.code = S.code; M.dist = S.dist; M.meta.h = S.h; M.meta.lh = S.lh; return M;
}
