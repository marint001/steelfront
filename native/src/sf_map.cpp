#include "sf_map.h"
#include <godot_cpp/core/math.hpp>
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
		for (int64_t o = 0; o + 7 < p.size(); o += 4) { double dx = p[o + 4] - p[o], dz = p[o + 5] - p[o + 1]; segs.push_back({ p[o], p[o + 1], dx, dz, mx(1.0, dx * dx + dz * dz), p[o + 2], p[o + 6], p[o + 3], p[o + 7] }); }
	}
	rcell.take(vhash); size_t n = rcell.v.size() / 2; for (size_t i = 0; i < n; i++) rcell.v[i] = first[rcell.v[i * 2]] + rcell.v[i * 2 + 1]; // [river, segment, ...] becomes one number each
	rcell.v.resize(n); for (auto &s : rcell.start) s /= 2;
}
void SFMap::set_bridges(const Array &list, const Dictionary &bhash, const PackedByteArray &mask) {
	br.clear(); vmask_ = mask; vmask = vmask_.ptr();
	for (int64_t k = 0; k < list.size(); k++) { Dictionary B = list[k]; br.push_back({ B["a"], B["d"], B["L"], B["w"], B["ya"], B["yb"], (int)(int64_t)B["e"], B["up"] }); }
	bcell.take(bhash);
}
void SFMap::set_up(int64_t id, bool up) { if (id >= 0 && id < (int64_t)br.size()) br[id].up = up; }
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

void SFMap::_bind_methods() {
#define F(n, ...) ClassDB::bind_method(D_METHOD(#n, ##__VA_ARGS__), &SFMap::n)
	F(set_ground, "heights", "cover", "cells", "noise", "sizes", "hx", "hz"); F(set_zones, "zw", "n", "zcell"); F(set_rivers, "riv", "vhash", "vw"); F(set_bridges, "list", "bhash", "vmask"); F(set_up, "id", "up"); F(set_origin, "x", "z"); F(set_pows, "a", "b");
	F(raw, "x", "z"); F(noise, "x", "z"); F(ground, "x", "z"); F(height, "x", "z"); F(river, "x", "z"); F(wet, "p"); F(bridge, "x", "z", "m"); F(deck, "p"); F(stand, "p", "draught"); F(open, "p"); F(gh, "p"); F(ghw, "p");
	F(cover, "x", "z", "ch"); F(cell, "x", "z"); F(in_bounds, "p"); F(los, "a", "b");
	F(slope, "p", "e"); F(steep, "p", "vel", "reach", "low", "y"); F(hug, "a", "b", "L"); F(over, "a", "b", "L"); F(skim, "p", "h", "L", "high"); F(dive, "t", "h", "dh");
#undef F
}
