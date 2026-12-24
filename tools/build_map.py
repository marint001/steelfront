"""Build the Thailand-Cambodia border map for Steel Front.

Downloads public data (cached in tools/.cache), then writes src/data/map.js:
  - elevation + bathymetry: Mapzen Terrain Tiles on AWS (terrarium PNG, zoom 11, ~75 m)
  - country borders, lakes: Natural Earth 1:10m (public domain)
  - towns: GeoNames (CC BY 4.0)
  - roads: OpenStreetMap via Overpass (ODbL), motorway to secondary, written to src/data/roads.js

The map covers the whole Thai-Cambodian land border plus BUFFER_KM on each side.
World axes match the game: +x = east, +z = south, metres, origin at the map centre.

Run:  python tools/build_map.py           (needs numpy, scipy, pillow and internet the first time)
"""
import base64, concurrent.futures as cf, io, json, math, os, sys, urllib.parse, urllib.request, time, zipfile, zlib
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CACHE = os.path.join(ROOT, 'tools', '.cache')
OUT = os.path.join(ROOT, 'src', 'data', 'map.js')
BUFFER_KM = 100          # playable distance from the border, each side
MARGIN_KM = 14           # extra terrain drawn past the playable edge
CELL = 100.0             # metres per height sample
LCELL = 500.0            # metres per label / distance sample
ZOOM = 11
NE = 'https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/'
TILE = 'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png'
GEONAMES = 'https://download.geonames.org/export/dump/{cc}.zip'
LABELS = {'THA': 1, 'KHM': 2, 'LAO': 3, 'VNM': 4, 'MMR': 5}   # 0 = sea / other
UA = {'User-Agent': 'steelfront-mapbuilder/1.0'}

os.makedirs(CACHE, exist_ok=True)


def fetch(url, name):
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        req = urllib.request.Request(url, headers=UA)
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
        with open(path + '.part', 'wb') as f:
            f.write(data)
        os.replace(path + '.part', path)
    return path


def polys_of(geom):
    """GeoJSON Polygon/MultiPolygon -> list of polygons, each a list of rings [(lon,lat),...]."""
    if geom['type'] == 'Polygon':
        return [geom['coordinates']]
    if geom['type'] == 'MultiPolygon':
        return geom['coordinates']
    return []


def rasterize(polys, w, h, to_px, value, img=None):
    img = img or Image.new('L', (w, h), 0)
    d = ImageDraw.Draw(img)
    for poly in polys:
        for k, ring in enumerate(poly):
            pts = [to_px(lon, lat) for lon, lat in ring]
            if len(pts) > 2:
                d.polygon(pts, fill=value if k == 0 else 0)
    return img


OVERPASS = ['https://overpass-api.de/api/interpreter', 'https://overpass.kumi.systems/api/interpreter']
ROADCLS = {'motorway': 0, 'trunk': 0, 'primary': 1, 'secondary': 2}


def fetch_roads(lat0, lon0, lat1, lon1, name):
    """One Overpass box of major roads (cached)."""
    path = os.path.join(CACHE, name)
    if os.path.exists(path):
        return json.load(open(path, encoding='utf-8'))
    q = (f'[out:json][timeout:170];way["highway"~"^(motorway|trunk|primary|secondary)$"]'
         f'({lat0:.3f},{lon0:.3f},{lat1:.3f},{lon1:.3f});out body geom qt;')
    last = None
    for k in range(6):
        try:
            req = urllib.request.Request(OVERPASS[k % len(OVERPASS)], data=urllib.parse.urlencode({'data': q}).encode(), headers=UA)
            with urllib.request.urlopen(req, timeout=180) as r:
                d = json.loads(r.read())
            if d.get('remark'):
                raise RuntimeError(d['remark'])
            json.dump(d, open(path, 'w', encoding='utf-8'))
            return d
        except Exception as e:
            last = e; time.sleep(5 + 8 * k)
    raise last


def simplify(pts, tol):
    """Douglas-Peucker on [(x,z)]"""
    if len(pts) < 3:
        return pts
    keep = [False] * len(pts); keep[0] = keep[-1] = True; stack = [(0, len(pts) - 1)]
    while stack:
        a, b = stack.pop()
        if b - a < 2:
            continue
        ax, az = pts[a]; bx, bz = pts[b]; dx, dz = bx - ax, bz - az; l2 = dx * dx + dz * dz or 1e-9; best, bi = tol, -1
        for i in range(a + 1, b):
            t = max(0, min(1, ((pts[i][0] - ax) * dx + (pts[i][1] - az) * dz) / l2))
            d = math.hypot(pts[i][0] - ax - dx * t, pts[i][1] - az - dz * t)
            if d > best:
                best, bi = d, i
        if bi >= 0:
            keep[bi] = True; stack += [(a, bi), (bi, b)]
    return [p for p, k in zip(pts, keep) if k]


def build_roads(bbox, to_m, inb, half_x, half_z):
    """Road graph: nodes = junctions, edges = simplified polylines, playable area only."""
    la0, lo0, la1, lo1 = bbox
    ways = {}
    for i in range(2):
        for j in range(2):
            d = fetch_roads(la0 + (la1 - la0) * i / 2, lo0 + (lo1 - lo0) * j / 2, la0 + (la1 - la0) * (i + 1) / 2, lo0 + (lo1 - lo0) * (j + 1) / 2, f'roads_{i}{j}.json')
            for w in d['elements']:
                ways[w['id']] = w
    use = {}
    for w in ways.values():
        for k, nd in enumerate(w['nodes']):
            use[nd] = use.get(nd, 0) + (2 if k in (0, len(w['nodes']) - 1) else 1)
    LHn, LWn = inb.shape
    def ok(x, z):
        gx, gz = int((x + half_x) / LCELL), int((z + half_z) / LCELL)
        return 0 <= gx < LWn and 0 <= gz < LHn and inb[gz, gx]
    raw = []
    for w in ways.values():
        c = ROADCLS.get(w['tags'].get('highway'), 2); cur = []
        for nd, g in zip(w['nodes'], w['geometry']):
            x, z = to_m(g['lat'], g['lon'])
            if not ok(x, z):
                if len(cur) > 1: raw.append((c, cur))
                cur = []; continue
            cur.append((nd, x, z))
            if use[nd] > 1 and len(cur) > 1:
                raw.append((c, cur)); cur = [(nd, x, z)]
        if len(cur) > 1: raw.append((c, cur))
    # merge degree-2 chains so the graph only keeps real junctions
    adj = {}
    E = {i: (c, pts) for i, (c, pts) in enumerate(raw) if pts[0][0] != pts[-1][0]}
    for i, (c, pts) in E.items():
        adj.setdefault(pts[0][0], set()).add(i); adj.setdefault(pts[-1][0], set()).add(i)
    for nd in list(adj):
        s_ = adj[nd]
        if len(s_) != 2: continue
        i, j = s_
        (ci, a), (cj, b) = E[i], E[j]
        if ci != cj: continue
        if a[-1][0] != nd: a = a[::-1]
        if b[0][0] != nd: b = b[::-1]
        if a[-1][0] != nd or b[0][0] != nd or a[0][0] == b[-1][0]: continue
        E[i] = (ci, a + b[1:]); del E[j]
        far = b[-1][0]; adj[far].discard(j); adj[far].add(i); adj[nd] = set()
    # keep components big enough to matter
    par = {}
    def find(a):
        while par.setdefault(a, a) != a:
            par[a] = par[par[a]]; a = par[a]
        return a
    for c, p in E.values(): par[find(p[0][0])] = find(p[-1][0])
    ln = lambda p: sum(math.hypot(p[k + 1][1] - p[k][1], p[k + 1][2] - p[k][2]) for k in range(len(p) - 1))
    size = {}
    for c, p in E.values(): r = find(p[0][0]); size[r] = size.get(r, 0) + ln(p)
    ids, nodes, edges, dense = {}, [], [], []
    for c, p in E.values():
        if size[find(p[0][0])] < 8000: continue
        L = ln(p)
        for q in (p[0], p[-1]):
            if q[0] not in ids: ids[q[0]] = len(nodes); nodes.append([round(q[1]), round(q[2])])
        sp = simplify([(q[1], q[2]) for q in p], 9); dense.append(sp)
        flat = []; px, pz = nodes[ids[p[0][0]]]
        for x, z in sp[1:-1]:
            x, z = round(x), round(z); flat += [x - px, z - pz]; px, pz = x, z
        edges.append([ids[p[0][0]], ids[p[-1][0]], c, round(L), flat])
    big = max(size.values())
    print(f'   {len(ways)} OSM ways -> {len(nodes)} junctions, {len(edges)} edges, {sum(e[3] for e in edges) / 1000:.0f} km; largest connected part {big / 1000:.0f} km')
    return nodes, edges, dense


def main():
    print('[1/7] Natural Earth countries and lakes')
    countries = json.load(open(fetch(NE + 'ne_10m_admin_0_countries.geojson', 'ne_10m_countries.geojson'), encoding='utf-8'))
    lakes = json.load(open(fetch(NE + 'ne_10m_lakes.geojson', 'ne_10m_lakes.geojson'), encoding='utf-8'))
    cpolys = {}
    for f in countries['features']:
        a3 = f['properties'].get('ADM0_A3')
        if a3 in LABELS:
            cpolys[a3] = polys_of(f['geometry'])
    assert 'THA' in cpolys and 'KHM' in cpolys, 'Thailand / Cambodia missing from Natural Earth'

    # ---- coarse pass: find the border and the map extent ----
    print('[2/7] border and map extent')
    LON0, LON1, LAT0, LAT1, STEP = 98.0, 109.0, 8.0, 18.0, 0.01
    cw, ch = int((LON1 - LON0) / STEP), int((LAT1 - LAT0) / STEP)
    to_c = lambda lon, lat: ((lon - LON0) / STEP, (LAT1 - lat) / STEP)
    lab_c = None
    for a3, v in LABELS.items():
        if a3 in cpolys:
            lab_c = rasterize(cpolys[a3], cw, ch, to_c, v, lab_c)
    lab_c = np.array(lab_c)
    th, kh = lab_c == 1, lab_c == 2
    nb = lambda m: ndimage.binary_dilation(m, structure=np.ones((3, 3), bool))
    border_c = (th & nb(kh)) | (kh & nb(th))
    latc = LAT1 - (np.arange(ch) + .5) * STEP
    midlat = float(latc[np.where(border_c.any(1))[0]].mean())
    kx_c = STEP * 111.32 * math.cos(math.radians(midlat))
    ky_c = STEP * 110.57
    dist_c = ndimage.distance_transform_edt(~border_c, sampling=(ky_c, kx_c))
    ys, xs = np.where(dist_c <= BUFFER_KM + MARGIN_KM)
    lon_min, lon_max = LON0 + xs.min() * STEP, LON0 + (xs.max() + 1) * STEP
    lat_max, lat_min = LAT1 - ys.min() * STEP, LAT1 - (ys.max() + 1) * STEP
    by, bx = np.where(border_c)
    print(f'   border cells {len(bx)}, length ~{len(bx) * (kx_c + ky_c) / 2 * 0.75:.0f} km')
    print(f'   extent lon {lon_min:.2f}..{lon_max:.2f}  lat {lat_min:.2f}..{lat_max:.2f}')

    # ---- local metric grid ----
    lat0 = (lat_min + lat_max) / 2
    lon0 = (lon_min + lon_max) / 2
    MX = 111320.0 * math.cos(math.radians(lat0))    # metres per degree of longitude
    MZ = 110574.0                                    # metres per degree of latitude
    half_x = math.ceil((lon_max - lon_min) / 2 * MX / 1000) * 1000
    half_z = math.ceil((lat_max - lat_min) / 2 * MZ / 1000) * 1000
    W, H = int(2 * half_x / CELL) + 1, int(2 * half_z / CELL) + 1
    LW, LH = int(2 * half_x / LCELL), int(2 * half_z / LCELL)
    print(f'   map {2 * half_x / 1000:.0f} x {2 * half_z / 1000:.0f} km, height grid {W} x {H}, label grid {LW} x {LH}')
    xs_m = -half_x + np.arange(W) * CELL
    zs_m = -half_z + np.arange(H) * CELL
    lons = lon0 + xs_m / MX
    lats = lat0 - zs_m / MZ

    # ---- elevation tiles ----
    print('[3/7] terrain tiles')
    n = 2 ** ZOOM
    def merc_x(lon): return (lon + 180.0) / 360.0 * n
    def merc_y(lat):
        r = math.radians(lat)
        return (1 - math.log(math.tan(r) + 1 / math.cos(r)) / math.pi) / 2 * n
    tx0, tx1 = int(merc_x(lons[0])), int(merc_x(lons[-1]))
    ty0, ty1 = int(merc_y(lats[0])), int(merc_y(lats[-1]))
    tiles = [(x, y) for y in range(ty0, ty1 + 1) for x in range(tx0, tx1 + 1)]
    print(f'   {len(tiles)} tiles ({tx1 - tx0 + 1} x {ty1 - ty0 + 1})')

    def get_tile(t):
        x, y = t
        p = fetch(TILE.format(z=ZOOM, x=x, y=y), f't{ZOOM}_{x}_{y}.png')
        a = np.asarray(Image.open(p).convert('RGB'), dtype=np.float32)
        return t, (a[..., 0] * 256 + a[..., 1] + a[..., 2] / 256) - 32768
    mos = np.zeros(((ty1 - ty0 + 1) * 256, (tx1 - tx0 + 1) * 256), np.float32)
    done = 0
    with cf.ThreadPoolExecutor(12) as ex:
        for (x, y), a in ex.map(get_tile, tiles):
            mos[(y - ty0) * 256:(y - ty0 + 1) * 256, (x - tx0) * 256:(x - tx0 + 1) * 256] = a
            done += 1
            if done % 100 == 0:
                print(f'   {done}/{len(tiles)}')
    mos = ndimage.gaussian_filter(mos, 0.55)
    # separable bilinear resample (lon depends only on x, lat only on z)
    px = np.array([merc_x(v) for v in lons]) * 256 - tx0 * 256 - .5
    py = np.array([merc_y(v) for v in lats]) * 256 - ty0 * 256 - .5
    ix = np.clip(np.floor(px).astype(int), 0, mos.shape[1] - 2); fx = (px - ix).astype(np.float32)
    iy = np.clip(np.floor(py).astype(int), 0, mos.shape[0] - 2); fy = (py - iy).astype(np.float32)
    rows = mos[:, ix] * (1 - fx) + mos[:, ix + 1] * fx
    hgt = rows[iy] * (1 - fy)[:, None] + rows[iy + 1] * fy[:, None]
    del rows, mos
    print(f'   height range {hgt.min():.1f} .. {hgt.max():.1f} m')

    # ---- labels at full resolution ----
    print('[4/7] countries, sea, lakes')
    to_g = lambda lon, lat: ((lon - lon0) * MX / CELL + half_x / CELL, (lat0 - lat) * MZ / CELL + half_z / CELL)
    lab = None
    for a3, v in LABELS.items():
        if a3 in cpolys:
            lab = rasterize(cpolys[a3], W, H, to_g, v, lab)
    lab = np.array(lab)
    lake_polys = []
    for f in lakes['features']:
        for poly in polys_of(f['geometry']):
            lo = [p[0] for p in poly[0]]; la = [p[1] for p in poly[0]]
            if max(lo) > lons[0] and min(lo) < lons[-1] and max(la) > lats[-1] and min(la) < lats[0]:
                lake_polys.append(poly)
                print(f"   lake: {f['properties'].get('name')}")
    lake = np.array(rasterize(lake_polys, W, H, to_g, 1)) > 0

    # sea: low ground connected to the open ocean. Natural Earth's coast is coarse,
    # so the DEM decides the shoreline and the polygons only stop inland basins.
    low = hgt <= 0.0
    cc, ncc = ndimage.label(low)
    ocean_seed = (lab == 0) & low
    ids = np.unique(cc[ocean_seed]); ids = ids[ids > 0]
    sizes = ndimage.sum(np.ones_like(cc), cc, ids)
    keep = ids[sizes > 2000]
    sea = np.isin(cc, keep)
    sea = ndimage.binary_opening(sea, iterations=1) | (sea & (hgt < -3))
    land = ~sea
    lake &= land
    print(f'   sea {sea.mean() * 100:.1f}%  lakes {lake.mean() * 100:.2f}%')

    # shape the shoreline so ships have depth and beaches stay dry
    d_coast_sea = ndimage.distance_transform_edt(sea) * CELL       # metres from land, in the sea
    hgt = np.where(sea, np.minimum(hgt, -1.2 - d_coast_sea * 0.006), hgt)
    hgt = np.where(sea, np.maximum(hgt, -95), hgt)
    d_lake = ndimage.distance_transform_edt(lake) * CELL
    hgt = np.where(lake, np.maximum(-1.5 - d_lake * 0.004, -7.0), hgt)
    shore = land & ~lake
    hgt = np.where(shore, np.maximum(hgt, 0.9), hgt)

    # ---- labels / distance grid (LCELL) ----
    print('[5/7] playable corridor')
    f = int(LCELL / CELL)
    lab_l = lab[:LH * f:f, :LW * f:f].copy()   # nearest sample
    sea_l = sea[:LH * f:f, :LW * f:f]
    th, kh = lab_l == 1, lab_l == 2
    border_l = (th & nb(kh)) | (kh & nb(th))
    dist_l = ndimage.distance_transform_edt(~border_l) * LCELL / 1000.0   # km
    # sea belongs to the nearer of Thailand / Cambodia
    land_l = (lab_l == 1) | (lab_l == 2)
    _, (iy_l, ix_l) = ndimage.distance_transform_edt(~land_l, return_indices=True)
    side_l = np.where(land_l, lab_l, lab_l[iy_l, ix_l])
    side_l = np.where((lab_l == 0) | sea_l, np.where(np.isin(side_l, (1, 2)), side_l, 0), lab_l)
    # cell code: low 3 bits = country (1 TH, 2 KH, 3 LA, 4 VN, 5 MM), bit 3 = water, bit 4 = in bounds
    inb = (dist_l <= BUFFER_KM) & np.isin(side_l, (1, 2))
    code = (side_l.astype(np.uint8) & 7) | (sea_l.astype(np.uint8) << 3) | (inb.astype(np.uint8) << 4)
    dist_u8 = np.clip(np.round(dist_l), 0, 255).astype(np.uint8)
    print(f'   in bounds {inb.mean() * 100:.1f}% of the box, {inb.sum() * (LCELL / 1000) ** 2:.0f} km2')

    # border polylines for the HUD map: ordered cell centres along the TH/KH edge (in metres)
    bys, bxs = np.where(border_l & th)
    border_pts = [[int(-half_x + (x + .5) * LCELL), int(-half_z + (y + .5) * LCELL)] for y, x in zip(bys, bxs)]

    # coarsen terrain far outside the playable area (only seen from a distance) to keep the file small
    dist_full = ndimage.zoom(dist_l, (H / LH, W / LW), order=1)[:H, :W]
    if dist_full.shape != hgt.shape:
        dist_full = np.pad(dist_full, ((0, H - dist_full.shape[0]), (0, W - dist_full.shape[1])), mode='edge')
    blur = ndimage.gaussian_filter(hgt, 4)
    t = np.clip((dist_full - (BUFFER_KM + 4)) / 6, 0, 1)
    playable_full = ndimage.zoom(inb.astype(np.float32), (H / LH, W / LW), order=1)[:H, :W]
    if playable_full.shape != hgt.shape:
        playable_full = np.pad(playable_full, ((0, H - playable_full.shape[0]), (0, W - playable_full.shape[1])), mode='edge')
    t = np.maximum(t, np.clip(1 - playable_full * 3, 0, 1) * np.clip((dist_full - 6) / 6, 0, 1))
    hgt = hgt * (1 - t) + blur * t
    hgt = np.where(sea, np.minimum(hgt, -1.2), np.where(lake, np.minimum(hgt, -1.5), np.maximum(hgt, 0.9)))

    # ---- roads ----
    print('[5b] roads (OpenStreetMap)')
    rn, re_, dense = build_roads((lat_min, lon_min, lat_max, lon_max), lambda la, lo: ((lo - lon0) * MX, (lat0 - la) * MZ), inb, half_x, half_z)
    # causeways: lift the ground where a road crosses water so vehicles can use real bridges
    lifted = 0
    for pl in dense:
        for (x0, z0), (x1, z1) in zip(pl, pl[1:]):
            n_ = max(1, int(math.hypot(x1 - x0, z1 - z0) / 40))
            for k in range(n_ + 1):
                gx, gz = (x0 + (x1 - x0) * k / n_ + half_x) / CELL, (z0 + (z1 - z0) * k / n_ + half_z) / CELL
                ax, az = int(gx), int(gz)
                blk = hgt[az:az + 2, ax:ax + 2]
                if blk.size and blk.min() < 1.6:
                    lifted += int((blk < 0).sum()); hgt[az:az + 2, ax:ax + 2] = np.maximum(blk, 1.75)
    print(f'   {lifted} water samples bridged')
    with open(os.path.join(ROOT, 'src', 'data', 'roads.js'), 'w', encoding='utf-8') as fo:
        fo.write('// Generated by tools/build_map.py. Roads (c) OpenStreetMap contributors, ODbL.\n')
        fo.write('// nodes [x,z]; edges [nodeA,nodeB,class(0 trunk,1 primary,2 secondary),metres,[dx,dz,...]]\n')
        fo.write('window.SF_ROADS=' + json.dumps(dict(nodes=rn, edges=re_), separators=(',', ':')) + ';\n')

    # ---- towns ----
    print('[6/7] towns (GeoNames)')
    towns = []
    for cc_ in ('TH', 'KH'):
        zp = zipfile.ZipFile(fetch(GEONAMES.format(cc=cc_), f'geonames_{cc_}.zip'))
        with zp.open(f'{cc_}.txt') as fh:
            for line in io.TextIOWrapper(fh, encoding='utf-8'):
                c = line.rstrip('\n').split('\t')
                if len(c) < 15 or c[6] != 'P':
                    continue
                lat, lon, pop = float(c[4]), float(c[5]), int(c[14] or 0)
                code_ = c[7]
                if pop < 2500 and code_ not in ('PPLA', 'PPLA2', 'PPLC'):
                    continue
                x, z = (lon - lon0) * MX, (lat0 - lat) * MZ
                gx, gz = int((x + half_x) / LCELL), int((z + half_z) / LCELL)
                if not (0 <= gx < LW and 0 <= gz < LH) or not inb[gz, gx]:
                    continue
                towns.append([c[2] or c[1], round(x), round(z), max(pop, 3000), cc_])
    towns.sort(key=lambda t_: -t_[3])
    towns = towns[:400]
    print(f'   {len(towns)} towns, biggest: ' + ', '.join(t_[0] for t_ in towns[:10]))

    # ---- encode ----
    print('[7/7] encode')
    q = np.round(hgt * 4).astype(np.int32)          # quarter-metre steps
    assert q.min() > -32768 and q.max() < 32767
    q = q.astype(np.int16)
    d = q.copy(); d[:, 1:] = q[:, 1:] - q[:, :-1]  # row deltas compress far better
    hz = zlib.compress(d.astype('<i2').tobytes(), 9)
    cz = zlib.compress(code.astype(np.uint8).tobytes(), 9)
    dz = zlib.compress(dist_u8.tobytes(), 9)
    meta = dict(version=1, lat0=lat0, lon0=lon0, mx=MX, mz=MZ, halfX=half_x, halfZ=half_z,
                cell=CELL, w=W, h=H, hq=0.25, lcell=LCELL, lw=LW, lh=LH, buffer=BUFFER_KM,
                hmin=float(hgt.min()), hmax=float(hgt.max()))
    with open(OUT, 'w', encoding='utf-8') as fo:
        fo.write('// Generated by tools/build_map.py. Do not edit by hand.\n')
        fo.write('// Elevation: Mapzen Terrain Tiles (SRTM, ETOPO1 and others). Borders and lakes: Natural Earth. Towns: GeoNames (CC BY 4.0).\n')
        fo.write('window.SF_MAP=' + json.dumps(dict(meta=meta, towns=towns, border=border_pts), separators=(',', ':'))[:-1])
        fo.write(',h:"' + base64.b64encode(hz).decode() + '"')
        fo.write(',code:"' + base64.b64encode(cz).decode() + '"')
        fo.write(',dist:"' + base64.b64encode(dz).decode() + '"};\n')
    print(f'   heights {len(hz) / 1e6:.1f} MB, labels {len(cz) / 1e3:.0f} KB, distance {len(dz) / 1e3:.0f} KB -> {os.path.getsize(OUT) / 1e6:.1f} MB {OUT}')

    # preview for humans
    sh = np.clip(1 + (np.roll(hgt, 1, 0) - hgt) * 0.02, .6, 1.4)
    rgb = np.zeros(hgt.shape + (3,), np.float32)
    lv = np.clip(hgt / 900, 0, 1)
    rgb[..., 0] = (.35 + lv * .4) * sh; rgb[..., 1] = (.5 + lv * .2) * sh; rgb[..., 2] = (.25 + lv * .3) * sh
    rgb[sea] = [.15, .35, .55]; rgb[lake] = [.2, .45, .65]
    inb_full = playable_full > .5
    rgb[~inb_full] *= .5
    img = Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8)[::4, ::4])
    dr = ImageDraw.Draw(img)
    for x, z in border_pts:
        X, Z = (x + half_x) / CELL / 4, (z + half_z) / CELL / 4
        dr.point((X, Z), fill=(255, 230, 60))
    for name, x, z, pop, _ in towns[:40]:
        X, Z = (x + half_x) / CELL / 4, (z + half_z) / CELL / 4
        dr.rectangle((X - 1, Z - 1, X + 1, Z + 1), fill=(255, 255, 255))
    img.save(os.path.join(CACHE, 'preview.png'))
    print('   preview: tools/.cache/preview.png')


if __name__ == '__main__':
    main()
