#include "sf_map.h"
#include <godot_cpp/classes/geometry2d.hpp>
#include <godot_cpp/core/math.hpp>
#include <algorithm>
#include <cmath>
using namespace godot;
using namespace sf;

// ---------------- handed over by the scripts ----------------
void Cells::take(const Dictionary &d) {
	Array K = d.keys(); int64_t n = K.size(); start.clear(); v.clear(); w = h = 0; if (n == 0) return;
	int64_t x1 = INT64_MIN, z1 = INT64_MIN; x0 = z0 = INT64_MAX; std::vector<Vector2i> k(n);
	for (int64_t i = 0; i < n; i++) { k[i] = K[i]; x0 = std::min<int64_t>(x0, k[i].x); z0 = std::min<int64_t>(z0, k[i].y); x1 = std::max<int64_t>(x1, k[i].x); z1 = std::max<int64_t>(z1, k[i].y); }
	w = x1 - x0 + 1; h = z1 - z0 + 1; start.assign(w * h + 1, 0); std::vector<PackedInt32Array> l(n);
	for (int64_t i = 0; i < n; i++) { l[i] = d[K[i]]; start[(k[i].y - z0) * w + k[i].x - x0 + 1] = (int32_t)l[i].size(); }
	for (int64_t i = 0; i < w * h; i++) start[i + 1] += start[i];
	v.resize(start[w * h]);
	for (int64_t i = 0; i < n; i++) { const int32_t *p = l[i].ptr(); std::copy(p, p + l[i].size(), v.begin() + start[(k[i].y - z0) * w + k[i].x - x0]); }
}
void SFMap::set_ground(const PackedByteArray &heights, const PackedByteArray &cover, const PackedByteArray &cells, const PackedByteArray &noise, const PackedInt64Array &s, double hx_, double hz_) {
	hb_ = heights; cov_ = cover; code_ = cells; nb_ = noise; hb = hb_.ptr(); cov = cov_.ptr(); code = code_.ptr(); nb = nb_.ptr();
	gw = s[0]; gh_ = s[1]; cw = s[2]; ch = s[3]; lw = s[4]; lh = s[5]; hx = hx_; hz = hz_;
}
void SFMap::set_zones(int64_t w, int64_t n, const Dictionary &zcell) { // zcell: {cell: [x, z, half width, half depth, height, soft edge, ...]}
	zw = w; zstart.assign(n + 1, 0); zones.clear();
	for (int64_t c = 0; c < n; c++) {
		zstart[c] = (int32_t)zones.size(); if (!zcell.has(c)) continue;
		PackedFloat64Array q = zcell[c]; for (int64_t i = 0; i < q.size(); i += 6) zones.push_back({ q[i], q[i + 1], q[i + 2], q[i + 3], q[i + 4], q[i + 5] });
	}
	zstart[n] = (int32_t)zones.size();
}
void SFMap::set_rivers(const Array &riv, const Dictionary &vhash, int64_t w) {
	vw = w; segs.clear(); std::vector<int32_t> first(riv.size());
	for (int64_t k = 0; k < riv.size(); k++) {
		Dictionary R = riv[k]; PackedFloat64Array p = R["p"]; first[k] = (int32_t)segs.size();
		for (int64_t o = 0; o + 7 < p.size(); o += 4) { double dx = p[o + 4] - p[o], dz = p[o + 5] - p[o + 1]; segs.push_back({ p[o], p[o + 1], p[o + 4], p[o + 5], dx, dz, mx(1.0, dx * dx + dz * dz), p[o + 2], p[o + 6], p[o + 3], p[o + 7] }); }
	}
	rcell.take(vhash); size_t n = rcell.v.size() / 2; for (size_t i = 0; i < n; i++) rcell.v[i] = first[rcell.v[i * 2]] + rcell.v[i * 2 + 1]; // [river, segment, ...] becomes one number each
	rcell.v.resize(n); for (auto &s : rcell.start) s /= 2;
}
void SFMap::set_bridges(const Array &list, const Dictionary &bhash, const PackedByteArray &mask) {
	br.clear(); vmask_ = mask; vmask = vmask_.ptr();
	for (int64_t k = 0; k < list.size(); k++) { Dictionary B = list[k]; br.push_back({ B["a"], B["d"], B["L"], B["w"], B["ya"], B["yb"], (int)(int64_t)B["e"], B["up"] }); }
	bcell.take(bhash);
}
void SFMap::set_up(int64_t id, bool up) { // the gap of a road is the number of its bridges that are down
	if (id < 0 || id >= (int64_t)br.size() || br[id].up == up) return;
	br[id].up = up; if (br[id].road < (int)re.size()) re[br[id].road].gap += up ? -1 : 1;
}
void SFMap::set_roads(const Array &nodes, const Array &list, const Array &adj, const Dictionary &rhash) { // after set_bridges
	re.clear(); radj.clear(); rx.clear(); rz.clear(); road.take(rhash);
	for (int64_t i = 0; i < nodes.size(); i++) { Array q = nodes[i]; rx.push_back(q[0]); rz.push_back(q[1]); PackedInt32Array l = adj[i]; radj.emplace_back(l.ptr(), l.ptr() + l.size()); }
	for (int64_t k = 0; k < list.size(); k++) {
		Dictionary E = list[k]; Road r{ (int)(int64_t)E["a"], (int)(int64_t)E["b"], (int)(int64_t)E["cls"], 0, 0, E["len"], E["p"], E["cum"] };
		for (int64_t i = 0; i + 1 < r.p.size(); i += 2) r.land |= 1 << (cell(r.p[i], r.p[i + 1]) & 7);
		re.push_back(r);
	}
	for (auto &B : br) if (!B.up && B.road < (int)re.size()) re[B.road].gap++;
}
void SFMap::set_pows(const PackedFloat64Array &a, const PackedFloat64Array &b) { for (int i = 0; i < 17; i++) p16[i] = a[i]; for (int i = 0; i < 13; i++) p12[i] = b[i]; }

// ---------------- map.gd ----------------
double SFMap::raw(double x, double z) const {
	double fx = clamp((x + hx) * .01, 0.0, gw - 1.001), fz = clamp((z + hz) * .01, 0.0, gh_ - 1.001); if (fx != fx || fz != fz) return NAN;
	int64_t ix = (int64_t)fx, iz = (int64_t)fz; double tx = fx - ix, tz = fz - iz; int64_t i = (iz * gw + ix) * 2, a = h16(i), b = h16(i + 2), c = h16(i + gw * 2), d = h16(i + gw * 2 + 2);
	return (a + (b - a) * tx + (c - a) * tz + (a - b - c + d) * tx * tz - 32768.0) * .25;
}
double SFMap::noise(double x, double z) const {
	int64_t ix = flo(x), iz = flo(z); double u = x - ix, v = z - iz; u = u * u * (3.0 - 2.0 * u); v = v * v * (3.0 - 2.0 * v);
	int64_t r0 = (iz & 255) << 8, r1 = ((iz + 1) & 255) << 8, a = nb[r0 | (ix & 255)], b = nb[r0 | ((ix + 1) & 255)], c = nb[r1 | (ix & 255)], d = nb[r1 | ((ix + 1) & 255)];
	return (a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v) / 255.0;
}
double SFMap::ground(double x, double z) const { // _ground
	double h = raw(x, z); if (h < 1.2) return h;
	return h + (noise(x * .0061, z * .0061) * .62 + noise(x * .0137, z * .0137) * .38 - .5) * Math::smoothstep(1.2, 7.0, h) * (3.4 + mn(h * .006, 5.0));
}
double SFMap::height(double x, double z) const {
	int64_t c = (int64_t)((z + hz) * .001) * zw + (int64_t)((x + hx) * .001);
	if (c < 0 || c + 1 >= (int64_t)zstart.size() || zstart[c] == zstart[c + 1]) return ground(x, z);
	int a = zstart[c], b = zstart[c + 1]; bool part = false;
	for (int i = b - 1; i >= a; i--) {
		const Zone &q = zones[i]; double dx = ab(x - q.x) - q.w; if (dx >= q.f) continue;
		double dz = ab(z - q.z) - q.d; if (dz >= q.f) continue;
		if (dx > 0 || dz > 0 || part) part = true; else return q.h;
	}
	double h = ground(x, z);
	if (part) for (int i = a; i < b; i++) { const Zone &q = zones[i]; h = lerp(h, q.h, 1.0 - Math::smoothstep(0.0, q.f, (double)Vector2(mx(ab(x - q.x) - q.w, 0), mx(ab(z - q.z) - q.d, 0)).length())); }
	return h;
}
int64_t SFMap::vc(double x, double z) const {
	int64_t gx = flo(x / RC) + vw / 2, gz = flo(z / RC) + vw / 2; return gx >= 0 && gz >= 0 && gx < vw && gz < vw ? gz * vw + gx : -1;
}
double SFMap::river(double x, double z) const {
	int64_t i = vc(x, z); int32_t a, b; if (i < 0 || !(vmask[i] & 1) || !rcell.find(flo(x / RC), flo(z / RC), a, b)) return NONE;
	double y = NONE, bd = 1e18;
	for (; a < b; a++) {
		const Seg &s = segs[rcell.v[a]]; double t = clamp(((x - s.ax) * s.dx + (z - s.az) * s.dz) / s.l, 0.0, 1.0), ex = s.ax + s.dx * t - x, ez = s.az + s.dz * t - z, d = ex * ex + ez * ez, w = lerp(s.w0, s.w1, t);
		if (d < w * w && d < bd) { bd = d; y = lerp(s.y0, s.y1, t); }
	}
	return y;
}
bool SFMap::wet(const Vector3 &p) const { double x = p.x + ox, z = p.z + oz; return river(x, z) > height(x, z); }
double SFMap::deck_y(const Bridge &B, double s) const { double t = s / B.L; return lerp(B.ya, B.yb, t) + .25 * clamp(mn(s, B.L - s) / 6.0, 0, 1) + 4.0 * mn(3.0, B.L * .012) * t * (1 - t); }
int64_t SFMap::bridge(double x, double z, double m) const { // the number of the bridge, -1 = none
	int64_t i = vc(x, z); int32_t a, b; if (i < 0 || !(vmask[i] & 2) || !bcell.find(flo(x / RC), flo(z / RC), a, b)) return -1;
	for (; a < b; a++) {
		const Bridge &B = br[bcell.v[a]]; if (!B.up) continue;
		Vector2 q = Vector2(x, z) - B.a; double s = q.dot(B.d); if (s >= -m && s <= B.L + m && ab(q.cross(B.d)) <= B.w + m) return bcell.v[a];
	}
	return -1;
}
double SFMap::deck_(double x, double z, double y0) const {
	int64_t i = vc(x, z); int32_t a, b; if (i < 0 || !(vmask[i] & 2) || !bcell.find(flo(x / RC), flo(z / RC), a, b)) return NONE;
	double top = NONE;
	for (; a < b; a++) {
		const Bridge &B = br[bcell.v[a]]; if (!B.up) continue;
		Vector2 q = Vector2(x, z) - B.a; double s = q.dot(B.d); if (s < 0 || s > B.L || ab(q.cross(B.d)) > B.w) continue;
		double y = deck_y(B, s); if (y - y0 < 1.6) top = mx(top, y);
	}
	return top;
}
double SFMap::deck(const Vector3 &p) const { return deck_(p.x + ox, p.z + oz, p.y); }
double SFMap::stand_(double px, double py, double pz, double draught) const {
	double x = px + ox, z = pz + oz, y = height(x, z); int64_t i = vc(x, z); if (i < 0 || vmask[i] == 0) return y;
	return mx(mx(y, deck_(x, z, py)), river(x, z) - draught);
}
double SFMap::stand(const Vector3 &p, double draught) const { return stand_(p.x, p.y, p.z, draught); }
bool SFMap::open(const Vector3 &p) const { double x = p.x + ox, z = p.z + oz; return height(x, z) > .6 || river(x, z) > NONE; }
double SFMap::gh(const Vector3 &p) const { return height(p.x + ox, p.z + oz); }
double SFMap::ghw(const Vector3 &p) const { double x = p.x + ox, z = p.z + oz; return mx(mx(height(x, z), 0.0), river(x, z)); }
double SFMap::cover(double x, double z, int64_t c) const {
	int64_t ix = (int64_t)((x + hx) / 200.0 + .5), iz = (int64_t)((z + hz) / 200.0 + .5); ix = ix < 0 ? 0 : ix > cw - 1 ? cw - 1 : ix; iz = iz < 0 ? 0 : iz > ch - 1 ? ch - 1 : iz;
	return cov[(iz * cw + ix) * 2 + (c & 1)] / 255.0;
}
int64_t SFMap::cell(double x, double z) const {
	int64_t gx = flo((x + hx) / 500.0), gz = flo((z + hz) / 500.0); return gx < 0 || gz < 0 || gx >= lw || gz >= lh ? 0 : code[gz * lw + gx];
}
bool SFMap::in_bounds(const Vector3 &p) const { return (cell(p.x + ox, p.z + oz) & 16) != 0; }
bool SFMap::los(const Vector3 &a, const Vector3 &b) const {
	double d = Vector2((double)b.x - a.x, (double)b.z - a.z).length(); if (d < 60.0) return true;
	int64_t n = std::min<int64_t>(48, (int64_t)std::ceil(d / 60.0));
	for (int64_t i = 1; i < n; i++) { Vector3 p = a.lerp(b, (real_t)((double)i / n)); if (raw(p.x + ox, p.z + oz) + 1.5 > p.y) return false; }
	return true;
}

// ---------------- map.gd, roads ----------------
static const double ROADW[] = { 11.0, 8.5, 7.0 }, ROADCOST[] = { 1.0, 1.08, 1.2 }; // as in map.gd
static constexpr double GAP = 4000.0;
double SFMap::seg_(int32_t k, int32_t i, double x, double z, double &px, double &pz, double &s) const { // _seg
	const Road &E = re[k]; const double *p = E.p.ptr() + (int64_t)i * 2; double ax = p[0], az = p[1], dx = p[2] - ax, dz = p[3] - az, L = dx * dx + dz * dz, t = L > 0 ? clamp(((x - ax) * dx + (z - az) * dz) / L, 0, 1) : 0.0;
	px = ax + dx * t; pz = az + dz * t; s = E.cum.ptr()[i] + std::sqrt(L) * t; return std::sqrt((px - x) * (px - x) + (pz - z) * (pz - z));
}
PackedFloat64Array SFMap::nearest_road(double x, double z, double max_r) const { // [road, stretch, distance, x, z, metres along the road]
	int64_t gx = flo(x / RC), gz = flo(z / RC), rs = (int64_t)std::ceil(max_r / RC); double bd = max_r, B[6]; bool got = false;
	for (int64_t r = 0; r <= rs; r++) {
		if (got && bd < (r - 1) * RC) break;
		for (int64_t i = -r; i <= r; i++) for (int64_t j = -r; j <= r; j += i == -r || i == r || r == 0 ? 1 : 2 * r) { // only the rim of the square
			int32_t a, b; if (!road.find(gx + i, gz + j, a, b)) continue;
			for (; a < b; a += 2) { double px, pz, s, d = seg_(road.v[a], road.v[a + 1], x, z, px, pz, s); if (d < bd) { bd = d; got = true; B[0] = road.v[a]; B[1] = road.v[a + 1]; B[2] = d; B[3] = px; B[4] = pz; B[5] = s; } }
		}
	}
	PackedFloat64Array out; if (got) { out.resize(6); std::copy(B, B + 6, out.ptrw()); }
	return out;
}
bool SFMap::on_road(double x, double z, double m) const {
	int32_t a, b; if (!road.find(flo(x / RC), flo(z / RC), a, b)) return false;
	for (; a < b; a += 2) { double px, pz, s; if (seg_(road.v[a], road.v[a + 1], x, z, px, pz, s) < ROADW[re[road.v[a]].cls] * .5 + m) return true; }
	return false;
}
PackedInt32Array SFMap::search(int64_t ka, double as, int64_t kb, double bs, double bx, double bz, int64_t ban) const { // _search without its memory: [junction, road that leads there, ...]. The heap is the one of the script, so equal ways are chosen alike
	const size_t N = rx.size(); std::vector<double> g(N, 1e18); std::vector<int32_t> prev(N, -1), pe(N, -1); std::vector<char> done(N, 0); std::vector<std::pair<double, int32_t>> heap; const Road &ea = re[ka], &eb = re[kb];
	auto push = [&](int32_t n, double f) { size_t i = heap.size(); heap.emplace_back(f, n); while (i > 0) { size_t p = (i - 1) >> 1; if (heap[p].first <= heap[i].first) break; std::swap(heap[p], heap[i]); i = p; } };
	auto hf = [&](int32_t n) -> double { return Vector2(rx[n] - bx, rz[n] - bz).length(); };
	g[ea.a] = as; push(ea.a, as + hf(ea.a)); if (ea.len - as < g[ea.b]) { g[ea.b] = ea.len - as; push(ea.b, g[ea.b] + hf(ea.b)); }
	int32_t goal = -1; double gc = 1e18;
	while (!heap.empty()) {
		auto top = heap[0], last = heap.back(); heap.pop_back();
		if (!heap.empty()) {
			heap[0] = last; size_t i = 0;
			while (true) { size_t c = 2 * i + 1; if (c >= heap.size()) break; if (c + 1 < heap.size() && heap[c + 1].first < heap[c].first) c++; if (heap[i].first <= heap[c].first) break; std::swap(heap[c], heap[i]); i = c; }
		}
		int32_t n = top.second; if (top.first >= gc) break;
		if (done[n]) continue;
		done[n] = 1; if (n == eb.a && g[n] + bs < gc) { gc = g[n] + bs; goal = n; }
		if (n == eb.b && g[n] + eb.len - bs < gc) { gc = g[n] + eb.len - bs; goal = n; }
		for (int32_t k : radj[n]) {
			const Road &E = re[k]; int32_t m = E.a == n ? E.b : E.a; double c = g[n] + E.len * ROADCOST[E.cls] + E.gap * GAP + (ban > 0 && (E.land & 1 << ban) ? E.len * 12 : 0.0);
			if (c < g[m]) { g[m] = c; prev[m] = n; pe[m] = k; push(m, c + hf(m)); }
		}
	}
	std::vector<int32_t> r; for (int32_t n = goal; n >= 0; n = prev[n]) { r.push_back(pe[n]); r.push_back(n); }
	std::reverse(r.begin(), r.end()); PackedInt32Array out; out.resize(r.size()); std::copy(r.begin(), r.end(), out.ptrw()); return out;
}
void SFMap::slice(const Road &E, double s0, double s1, std::vector<double> &out) { // _slice
	const double *c = E.cum.ptr(), *p = E.p.ptr(); int64_t m = E.cum.size();
	if (s1 >= s0) { for (int64_t i = 0; i < m; i++) if (c[i] > s0 + 1 && c[i] < s1 - 1) { out.push_back(p[i * 2]); out.push_back(p[i * 2 + 1]); } }
	else for (int64_t i = m - 1; i >= 0; i--) if (c[i] < s0 - 1 && c[i] > s1 + 1) { out.push_back(p[i * 2]); out.push_back(p[i * 2 + 1]); }
}
PackedFloat64Array SFMap::along(const PackedFloat64Array &A, const PackedFloat64Array &B, const PackedInt32Array &P) const { // second half of route(): the points along the way that search() found, and as the last number how long it is. A, B: what nearest_road() says
	std::vector<double> out{ A[3], A[4] }; const Road &ea = re[(int64_t)A[0]], &eb = re[(int64_t)B[0]]; int64_t n = P.size() / 2;
	if (n == 0) slice(ea, A[5], B[5], out);
	else {
		auto node = [&](int32_t k) { out.push_back(rx[k]); out.push_back(rz[k]); };
		slice(ea, A[5], P[0] == ea.a ? 0.0 : ea.len, out); node(P[0]);
		for (int64_t i = 1; i < n; i++) { const Road &E = re[P[i * 2 + 1]]; bool fw = E.a == P[i * 2 - 2]; slice(E, fw ? 0.0 : E.len, fw ? E.len : 0.0, out); node(P[i * 2]); }
		slice(eb, P[n * 2 - 2] == eb.a ? 0.0 : eb.len, B[5], out);
	}
	out.push_back(B[3]); out.push_back(B[4]); double L = A[2] + B[2]; for (size_t i = 2; i < out.size(); i += 2) L += Vector2(out[i] - out[i - 2], out[i + 1] - out[i - 1]).length();
	out.push_back(L); PackedFloat64Array r; r.resize(out.size()); std::copy(out.begin(), out.end(), r.ptrw()); return r;
}

// ---------------- bridges.gd ----------------
Vector2 SFMap::leg(const Vector2 &a, const Vector2 &b, int64_t ban) const { // straight from a to b: rivers to ford, and metres to add for water and for land it must not enter
	double D = a.distance_to(b); if (D < 1) return Vector2();
	int64_t n = (int64_t)std::ceil(D / 100.0), sea = 0, worst = 0, bad = 0; double step = D / n; std::vector<int32_t> hit;
	for (int64_t i = 0; i <= n; i++) {
		Vector2 q = a.lerp(b, (real_t)((double)i / n));
		if (raw(q.x, q.y) < .6 && river(q.x, q.y) == NONE) { sea++; worst = std::max(worst, sea); } else sea = 0;
		if (ban > 0 && i % 5 == 0 && (cell(q.x, q.y) & 7) == ban) bad++;
	}
	int64_t x = flo(a.x / RC), z = flo(a.y / RC), ex = flo(b.x / RC), ez = flo(b.y / RC); Vector2 d = b - a; int sx = d.x > 0 ? 1 : -1, sz = d.y > 0 ? 1 : -1; Geometry2D *geo = Geometry2D::get_singleton(); // every 500 m cell the line touches
	double tx = ab(d.x) > 1e-6 ? ((x + (sx > 0 ? 1 : 0)) * RC - a.x) / d.x : 1e18, tz = ab(d.y) > 1e-6 ? ((z + (sz > 0 ? 1 : 0)) * RC - a.y) / d.y : 1e18, ax = RC / mx(1e-9, ab(d.x)), az = RC / mx(1e-9, ab(d.y));
	for (int guard = 0; guard < 4000; guard++) {
		int64_t i = vc(x * RC + 1, z * RC + 1); int32_t l, e;
		if (i >= 0 && (vmask[i] & 1) && rcell.find(x, z, l, e)) for (; l < e; l++) {
			int32_t k = rcell.v[l]; if (std::find(hit.begin(), hit.end(), k) != hit.end()) continue;
			const Seg &s = segs[k]; if (geo->segment_intersects_segment(a, b, Vector2(s.ax, s.az), Vector2(s.bx, s.bz)).get_type() == Variant::NIL) continue;
			if ((s.y0 + s.y1) / 2 - height((s.ax + s.bx) / 2, (s.az + s.bz) / 2) >= .9) hit.push_back(k); // _deep
		}
		if (x == ex && z == ez) break;
		if (tx < tz) { x += sx; tx += ax; } else { z += sz; tz += az; }
	}
	return Vector2(hit.size(), (worst * step > 250 ? 1e6 : 0.0) + bad * 5 * step * 12);
}
Array SFMap::reach(const PackedFloat64Array &S, bool all) const { // the search of _reach: [metres to every junction, the road that leads there]. S: [junction, metres, ...] where it starts
	size_t N = rx.size(); PackedFloat64Array D_; PackedInt32Array V_; D_.resize(N); V_.resize(N); double *D = D_.ptrw(); int32_t *via = V_.ptrw(); std::fill(D, D + N, 1e18); std::fill(via, via + N, -1); std::vector<std::vector<int32_t>> bk;
	auto put = [&](double c, int32_t n) { size_t b = (size_t)(c / 2000); if (bk.size() <= b) bk.resize(b + 1); bk[b].push_back(n); };
	for (int64_t i = 0; i + 1 < S.size(); i += 2) { int32_t n = (int32_t)S[i]; double c = S[i + 1]; if (c < D[n]) D[n] = c; if (c == D[n]) put(c, n); }
	for (size_t i = 0; i < bk.size(); i++) while (!bk[i].empty()) {
		int32_t a = bk[i].back(); bk[i].pop_back(); double d = D[a]; if ((size_t)(d / 2000) != i) continue;
		for (int32_t k : radj[a]) { const Road &E = re[k]; if (!all && E.gap > 0) continue; int32_t m = E.a == a ? E.b : E.a; double c = d + E.len; if (c >= D[m]) continue; D[m] = c; via[m] = k; put(c, m); }
	}
	return Array::make(D_, V_);
}

// ---------------- game.gd ----------------
Vector3 SFMap::slope(const Vector3 &p, double e) const { // sync: how the ground lies under a vehicle
	Vector3 X(e, 0, 0), Z(0, 0, e), a = p - X, b = p + X, c = p - Z, d = p + Z;
	return Vector3(stand(a, 1.0) - stand(b, 1.0), 2 * e, stand(c, 1.0) - stand(d, 1.0)).normalized();
}
bool SFMap::steep(const Vector3 &p, const Vector3 &vel, double reach, double low, double y) const { // _steep
	Vector3 v(vel.x, 0, vel.z); if ((double)v.length_squared() < 1e-6) return false;
	return (stand(p + v.normalized() * (real_t)reach, low) - y) / reach > .9;
}
Vector3 SFMap::hug(const Vector3 &a, const Vector3 &b, double L) const { // _hug
	Vector3 h((double)b.x - a.x, 0, (double)b.z - a.z); double D = mx(1, h.length()); h /= (real_t)D; double up = ((double)b.y - a.y) / D;
	for (int k = 1; k < 17; k++) { double s = L * p16[k]; up = mx(up, (mx(0, raw(a.x + h.x * s + ox, a.z + h.z * s + oz)) + 130 - a.y) / s); }
	return a + h * (real_t)L + Vector3(0, clamp(up, -.25, 2.5) * L, 0);
}
Vector3 SFMap::over(const Vector3 &a, const Vector3 &b, double L) const { // _over
	Vector3 h((double)b.x - a.x, 0, (double)b.z - a.z); double D = mx(1, h.length()), top = 0.0; h /= (real_t)D;
	for (int k = 0; k < 5; k++) { Vector3 q = a + h * (real_t)L * (real_t)k / (real_t)4; top = mx(top, raw(q.x + ox, q.z + oz)); }
	return top < 3 || lerp(a.y, b.y, L / D) > top + 150 ? b : Vector3(a.x + h.x * L, top + 200, a.z + h.z * L);
}
double SFMap::skim(const Vector3 &p, const Vector3 &h, double L, double high) const { // _skim: the climb it needs
	double up = -INFINITY; for (int k = 1; k < 13; k++) { double s = L * p12[k]; up = mx(up, (mx(0, raw(p.x + h.x * s + ox, p.z + h.z * s + oz)) + high - p.y) / s); }
	return up;
}
double SFMap::dive(const Vector3 &t, const Vector2 &h, double dh) const { // _dive: how steep the last part has to be
	double up = .05; for (int k = 1; k < 61; k++) { double s = 60.0 * k; if (s < dh) up = mx(up, (raw(t.x + h.x * s + ox, t.z + h.y * s + oz) + 15 + s * .03 - t.y) / s); }
	return up;
}

Vector4 SFMap::drive(const Vector3 &p, const Vector3 &vel, double dt, double slow, double speed, bool inf, double vy, double at_x, double at_z, double reach) const {
	// ground_move without the collisions: the new place, and in w 1 = it could not go on, 2 = it stands on the ground (soldiers fall). slow: what bridges.gd wade() says, below 0 = work it out here
	double low = inf ? 1.2 : .9, x = p.x + ox, z = p.z + oz;
	if (slow < 0) {
		double y = river(x, z);
		if (y == NONE || y - height(x, z) < .9 || deck_(x, z, p.y) > NONE) slow = 1.0; else slow = inf ? .35 : clamp(1.3 / mx(.1, ab(speed)), .1, 1.0);
	}
	Vector3 n = p + Vector3(vel.x, 0, vel.z) * (real_t)dt * (real_t)slow, q = p; n.y = p.y; double h = stand(n, low), g; int state = 0;
	if ((h > (inf ? -.6 : .4) || open(n)) && (inf || !steep(p, vel, reach, low, x == at_x && z == at_z ? (double)p.y : stand(p, low)))) { q.x = n.x; q.z = n.z; g = h; }
	else { state = 1; g = q.x == n.x && q.z == n.z ? h : stand(p, low); }
	if (inf) { vy -= 22 * dt; q.y = (real_t)(p.y + vy * dt); if (q.y <= g) { q.y = (real_t)g; state |= 2; } }
	else { q.y = (real_t)g; state |= 2; }
	return Vector4(q.x, q.y, q.z, (real_t)state);
}

// ---------------- collide.gd ----------------
void SFMap::set_tile(const Vector2i &k, const PackedFloat32Array &o, const PackedInt32Array &start, const PackedInt32Array &ids, int64_t nw, double used) { tiles[key(k.x, k.y)] = Tile{ o, start, ids, nw, used }; }
double SFMap::tile_used(const Vector2i &k) const { auto t = tiles.find(key(k.x, k.y)); return t == tiles.end() ? 0.0 : t->second.used; }
void SFMap::add_box(const PackedFloat64Array &o, const PackedInt32Array &cells, double top) { // the next box, and the cells of 25 m it is listed in
	int32_t n = (int32_t)(bo.size() / 8); for (int i = 0; i < 8; i++) bo.push_back(o[i]);
	for (int64_t i = 0; i + 1 < cells.size(); i += 2) { int64_t a = cells[i], b = cells[i + 1]; bc[key(a, b)].push_back(n); double &t = bt.try_emplace(key(flo(a / (double)N), flo(b / (double)N)), 0.0).first->second; t = mx(t, top); }
}
template <class F> static inline bool near_box(const F *o, double x, double z, double r, double hl) { // could _out() push a unit out of this box, whichever way it stands?
	double c = o[4], s = o[5], ax = o[2] + r, az = o[3] + r, dx = x - o[0], dz = z - o[1]; if (dx * dx + dz * dz > (ax + az + hl) * (ax + az + hl)) return false;
	return ab(dx * c - dz * s) < ax + hl + .001 && ab(dx * s + dz * c) < az + hl + .001;
}
int64_t SFMap::free_at(double x, double z, double y, double hw, double hl, bool near, bool want, double clock) { // for ground(): 0 = the script has to look, 1 = nothing to run into, 2 = and nothing for some metres. want: a tile that is not there has to be asked for
	if (!same()) return 0;
	int64_t kx = flo(x / T), kz = flo(z / T); auto it = tiles.find(key(kx, kz)); bool base = bt.count(key(kx, kz)) > 0, empty = false;
	if (it != tiles.end()) {
		Tile &t = it->second; double lx = x - kx * T, lz = z - kz * T, reach = hw + hl; int64_t c = std::min<int64_t>(N - 1, (int64_t)(lz / C)) * N + std::min<int64_t>(N - 1, (int64_t)(lx / C));
		if (c < 0 || c + 1 >= t.start.size()) return 0;
		const float *O = t.o.ptr(); const int32_t *ids = t.ids.ptr(); int32_t a = t.start.ptr()[c], b = t.start.ptr()[c + 1]; empty = a == b;
		for (; a < b; a++) {
			const float *o = O + (int64_t)ids[a] * 8;
			if (o[3] < 0) { double dx = lx - o[0], dz = lz - o[1]; if (hl != 0 && !(o[6] > 1e8) && dx * dx + dz * dz <= (reach + 1) * (reach + 1)) return 0; }
			else if (o[6] < (ids[a] < t.nw ? 1e8 : y + 2.5) && near_box(o, lx, lz, hw, hl)) return 0;
		}
		t.used = clock;
	} else if (want) return 0;
	if (base) {
		auto l = bc.find(key(flo(x / C), flo(z / C)));
		if (l != bc.end()) for (int32_t b : l->second) { const double *o = &bo[(int64_t)b * 8]; if (!(o[6] > y + 2.5 || o[7] < y + .6) && near_box(o, x, z, hw, hl)) return 0; }
	}
	return near && empty && !base ? 2 : 1;
}
bool SFMap::free_path(const Vector3 &a, const Vector3 &b, double h, double clock) { // for shot(): nothing between a and b. h: ground height at b
	if (!same()) return false;
	double x = a.x + ox, z = a.z + oz, low = mn(a.y, b.y); auto pa = bt.find(key(flo(x / T), flo(z / T))), pb = bt.find(key(flo((b.x + ox) / T), flo((b.z + oz) / T)));
	bool base = (pb != bt.end() && low < pb->second) || (pa != bt.end() && low < pa->second); if (low > h + TALL && !base) return true;
	Vector3 d = b - a; double dx = d.x, dy = d.y, dz = d.z, l = dx * dx + dz * dz; int64_t n = (int64_t)std::ceil(std::sqrt(l) / 12.0), lx0 = INT64_MIN, lz0 = 0;
	for (int64_t s = 0; s <= n; s++) {
		double f = (double)s / std::max<int64_t>(n, 1), px = x + dx * f, pz = z + dz * f; int64_t cx = flo(px / C), cz = flo(pz / C); if (cx == lx0 && cz == lz0) continue;
		lx0 = cx; lz0 = cz; int64_t kx = flo(px / T), kz = flo(pz / T);
		if (base) { // which side and whether the building still stands is decided by the script
			auto L = bc.find(key(cx, cz));
			if (L != bc.end()) for (int32_t q : L->second) {
				const double *o = &bo[(int64_t)q * 8]; double X = x - o[0], Z = z - o[1], P[3] = { X * o[4] - Z * o[5], X * o[5] + Z * o[4], a.y }, V[3] = { dx * o[4] - dz * o[5], dx * o[5] + dz * o[4], dy }, lo[3] = { -o[2], -o[3], o[6] }, up[3] = { o[2], o[3], o[7] }, t0 = 0, t1 = 1; bool hit = true;
				for (int k = 0; k < 3 && hit; k++) {
					if (ab(V[k]) < 1e-6) { if (P[k] < lo[k] || P[k] > up[k]) hit = false; continue; }
					double u = (lo[k] - P[k]) / V[k], v = (up[k] - P[k]) / V[k]; t0 = mx(t0, mn(u, v)); t1 = mn(t1, mx(u, v));
				}
				if (hit && t0 < t1) return false;
			}
		}
		auto it = tiles.find(key(kx, kz)); if (it == tiles.end()) { if (low < h + TALL) return false; continue; }
		Tile &t = it->second; t.used = clock; int64_t i = (cz - kz * N) * N + cx - kx * N; if (i < 0 || i >= N * N) return false;
		double lx = x - kx * T, lz = z - kz * T; const float *O = t.o.ptr(); const int32_t *ids = t.ids.ptr();
		for (int32_t q = t.start.ptr()[i], e = t.start.ptr()[i + 1]; q < e; q++) {
			const float *o = O + (int64_t)ids[q] * 8; if (o[6] > 1e8 || (double)o[7] + 6 < low) continue;
			if (o[3] < 0) {
				if (o[4] < 1.0 || l < .01) continue; // FELL
				double tx = o[0] - lx, tz = o[1] - lz, m = clamp((tx * dx + tz * dz) / l, 0, 1), y = a.y + dy * m, r = (double)o[2] + .25; if (m >= 1 || m <= 0 || y > o[7] || y < (double)o[6] - 1) continue;
				tx -= dx * m; tz -= dz * m; if (tx * tx + tz * tz < r * r) return false;
			} else {
				double c = o[4], w = o[5], X = lx - o[0], Z = lz - o[1], P[3] = { X * c - Z * w, X * w + Z * c, a.y }, V[3] = { dx * c - dz * w, dx * w + dz * c, dy }, lo[3] = { -o[2], -o[3], o[6] }, up[3] = { o[2], o[3], o[7] }, t0 = 0, t1 = 1; bool hit = true;
				for (int k = 0; k < 3 && hit; k++) {
					if (ab(V[k]) < 1e-6) { if (P[k] < lo[k] || P[k] > up[k]) hit = false; continue; }
					double u = (lo[k] - P[k]) / V[k], v = (up[k] - P[k]) / V[k]; t0 = mx(t0, mn(u, v)); t1 = mn(t1, mx(u, v));
				}
				if (hit && t0 > 0 && t0 < t1) return false;
			}
		}
	}
	return true;
}
template <class F> static inline bool slab(const F *o, double x, double z, double dx, double dz, double r, double hd) { // _slab
	double c = o[4], s = o[5], px = x - o[0], pz = z - o[1], X = px * c - pz * s, Z = px * s + pz * c, U = dx * c - dz * s, V = dx * s + dz * c, hx = o[2] + r, hz = o[3] + r, t0 = -1e9, t1 = 1e9;
	if (ab(U) > 1e-6) { double a = (-hx - X) / U, b = (hx - X) / U; t0 = mn(a, b); t1 = mx(a, b); } else if (ab(X) > hx) return false;
	if (ab(V) > 1e-6) { double a = (-hz - Z) / V, b = (hz - Z) / V; t0 = mx(t0, mn(a, b)); t1 = mn(t1, mx(a, b)); } else if (ab(Z) > hz) return false;
	if (t0 >= t1 || t1 <= 0 || t0 >= hd) return false;
	return !(t0 < 0 && (ab(X) - hx > ab(Z) - hz ? X * U : Z * V) >= 0);
}
bool SFMap::free_ray(double x, double z, double dx, double dz, double D, double r, double y, bool road) const { // for _ray(), without the wrecks
	if (!same()) return false;
	int64_t lx = INT64_MIN, lz = 0;
	for (double s = 5.0;; s += 12.0) {
		double px = x + dx * mn(s, D), pz = z + dz * mn(s, D); int64_t kx = flo(px / T), kz = flo(pz / T), cx = flo(px / C), cz = flo(pz / C);
		if (cx != lx || cz != lz) {
			lx = cx; lz = cz;
			if (!road) {
				auto it = tiles.find(key(kx, kz)); if (it == tiles.end()) return false;
				const Tile &t = it->second; int64_t i = (cz - kz * N) * N + cx - kx * N; if (i < 0 || i >= N * N) return false;
				for (int32_t q = t.start.ptr()[i], e = t.start.ptr()[i + 1]; q < e; q++) { int32_t n = t.ids.ptr()[q]; const float *o = t.o.ptr() + (int64_t)n * 8; if (o[3] > 0 && o[6] < (n < t.nw ? 1e8 : y + 2.5) && slab(o, x - kx * T, z - kz * T, dx, dz, r, D)) return false; }
			}
			if (bt.count(key(kx, kz))) { auto l = bc.find(key(cx, cz)); if (l != bc.end()) for (int32_t b : l->second) { const double *o = &bo[(int64_t)b * 8]; if (o[6] < y + 2.5 && o[7] > y + .6 && slab(o, x, z, dx, dz, r, D)) return false; } }
		}
		if (s >= D) return true;
	}
}

void SFMap::_bind_methods() {
#define F(n, ...) ClassDB::bind_method(D_METHOD(#n, ##__VA_ARGS__), &SFMap::n)
	F(set_ground, "heights", "cover", "cells", "noise", "sizes", "hx", "hz"); F(set_zones, "zw", "n", "zcell"); F(set_rivers, "riv", "vhash", "vw"); F(set_bridges, "list", "bhash", "vmask"); F(set_up, "id", "up"); F(set_origin, "x", "z"); F(set_pows, "a", "b");
	F(raw, "x", "z"); F(noise, "x", "z"); F(ground, "x", "z"); F(height, "x", "z"); F(river, "x", "z"); F(wet, "p"); F(bridge, "x", "z", "m"); F(deck, "p"); F(stand, "p", "draught"); F(open, "p"); F(gh, "p"); F(ghw, "p");
	F(set_roads, "rn", "re", "radj", "rhash"); F(nearest_road, "x", "z", "max_r"); F(on_road, "x", "z", "m"); F(search, "ea", "as", "eb", "bs", "bx", "bz", "ban"); F(along, "from", "to", "path"); F(leg, "a", "b", "ban"); F(reach, "starts", "all");
	F(cover, "x", "z", "ch"); F(cell, "x", "z"); F(in_bounds, "p"); F(los, "a", "b");
	F(slope, "p", "e"); F(steep, "p", "vel", "reach", "low", "y"); F(hug, "a", "b", "L"); F(over, "a", "b", "L"); F(skim, "p", "h", "L", "high"); F(dive, "t", "h", "dh");
	F(drive, "p", "vel", "dt", "slow", "speed", "inf", "vy", "at_x", "at_z", "reach");
	F(set_tiles, "d"); F(set_tile, "k", "o", "start", "ids", "nw", "used"); F(drop_tile, "k"); F(tile_used, "k"); F(knows_tiles); F(clear_boxes); F(add_box, "o", "cells", "top"); F(drop_box, "n");
	F(free_at, "x", "z", "y", "hw", "hl", "near", "want", "clock"); F(free_path, "a", "b", "h", "clock"); F(free_ray, "x", "z", "dx", "dz", "D", "r", "y", "road");
#undef F
}
