// The ground in C++: heights, rivers, bridges, cover, roads and what stands in the way. Mirrors godot/scripts/map.gd and collide.gd, which stay complete beside it (docs/CPP.md).
// Same answers to the last bit: single numbers are double, vectors float, the same order as in the script. Reading functions write nothing: they are called from several threads.
#pragma once
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <vector>

namespace sf {
// minf, maxf, clampf, absf, lerpf, floori of GDScript
inline double mn(double a, double b) { return a < b ? a : b; }
inline double mx(double a, double b) { return a > b ? a : b; }
inline double clamp(double a, double lo, double hi) { return a < lo ? lo : (a > hi ? hi : a); }
inline double ab(double a) { return __builtin_fabs(a); }
inline double lerp(double a, double b, double t) { return a + (b - a) * t; }
inline int64_t flo(double a) { int64_t i = (int64_t)a; return i - (a < (double)i); }

// Lists of numbers per square cell of the map, like the dictionaries Vector2i: PackedInt32Array of the scripts, in the same order
struct Cells {
	int64_t x0 = 0, z0 = 0, w = 0, h = 0;
	std::vector<int32_t> start, v;
	void take(const godot::Dictionary &d);
	bool find(int64_t x, int64_t z, int32_t &a, int32_t &b) const {
		x -= x0; z -= z0; if (x < 0 || z < 0 || x >= w || z >= h) return false;
		int64_t c = z * w + x; a = start[c]; b = start[c + 1]; return a < b;
	}
};
}

class SFMap : public godot::RefCounted {
	GDCLASS(SFMap, godot::RefCounted)
	static constexpr double RC = 500.0, NONE = -1e9;
	struct Zone { double x, z, w, d, h, f; };
	struct Seg { double ax, az, dx, dz, l, w0, w1, y0, y1; };
	struct Bridge { godot::Vector2 a, d; double L, w, ya, yb; int road; bool up; };
	godot::PackedByteArray hb_, cov_, code_, nb_, vmask_; // shared with the script, never written here
	const uint8_t *hb = nullptr, *cov = nullptr, *code = nullptr, *nb = nullptr, *vmask = nullptr;
	int64_t gw = 0, gh_ = 0, cw = 0, ch = 0, lw = 0, lh = 0, zw = 0, vw = 0;
	double hx = 0, hz = 0, ox = 0, oz = 0, p16[17] = {}, p12[13] = {};
	std::vector<int32_t> zstart; std::vector<Zone> zones; // level ground per km
	std::vector<Seg> segs; sf::Cells rcell; // rcell: numbers of segs
	std::vector<Bridge> br; sf::Cells bcell;

	inline int64_t h16(int64_t i) const { return hb[i] | hb[i + 1] << 8; }
	inline int64_t vc(double x, double z) const;
	inline double deck_y(const Bridge &B, double s) const;
	double deck_(double x, double z, double y) const;
	double stand_(double px, double py, double pz, double draught) const;

protected:
	static void _bind_methods();

public:
	// what the script hands over
	void set_ground(const godot::PackedByteArray &heights, const godot::PackedByteArray &cover, const godot::PackedByteArray &cells, const godot::PackedByteArray &noise, const godot::PackedInt64Array &sizes, double hx, double hz);
	void set_zones(int64_t zw, int64_t n, const godot::Dictionary &zcell);
	void set_rivers(const godot::Array &riv, const godot::Dictionary &vhash, int64_t vw);
	void set_bridges(const godot::Array &list, const godot::Dictionary &bhash, const godot::PackedByteArray &vmask);
	void set_up(int64_t id, bool up);
	void set_origin(double x, double z) { ox = x; oz = z; }
	void set_pows(const godot::PackedFloat64Array &a, const godot::PackedFloat64Array &b);
	// map.gd
	double raw(double x, double z) const;
	double noise(double x, double z) const;
	double ground(double x, double z) const;
	double height(double x, double z) const;
	double river(double x, double z) const;
	bool wet(const godot::Vector3 &p) const;
	int64_t bridge(double x, double z, double m) const;
	double deck(const godot::Vector3 &p) const;
	double stand(const godot::Vector3 &p, double draught) const;
	bool open(const godot::Vector3 &p) const;
	double gh(const godot::Vector3 &p) const;
	double ghw(const godot::Vector3 &p) const;
	double cover(double x, double z, int64_t c) const;
	int64_t cell(double x, double z) const;
	bool in_bounds(const godot::Vector3 &p) const;
	bool los(const godot::Vector3 &a, const godot::Vector3 &b) const;
	// game.gd
	godot::Vector3 slope(const godot::Vector3 &p, double e) const;
	bool steep(const godot::Vector3 &p, const godot::Vector3 &vel, double reach, double low, double y) const;
	godot::Vector3 hug(const godot::Vector3 &a, const godot::Vector3 &b, double L) const;
	godot::Vector3 over(const godot::Vector3 &a, const godot::Vector3 &b, double L) const;
	double skim(const godot::Vector3 &p, const godot::Vector3 &h, double L, double high) const;
	double dive(const godot::Vector3 &t, const godot::Vector2 &h, double dh) const;
};
