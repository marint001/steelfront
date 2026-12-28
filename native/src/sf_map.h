// The ground in C++: heights, rivers, bridges, cover, roads and what stands in the way. Mirrors godot/scripts/map.gd and collide.gd, which stay complete beside it (docs/CPP.md).
// Same answers to the last bit: single numbers are double, vectors float, the same order as in the script. Reading functions write nothing: they are called from several threads.
#pragma once
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <atomic>
#include <memory>
#include <unordered_map>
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
	struct Seg { double ax, az, bx, bz, dx, dz, l, w0, w1, y0, y1; };
	struct Road { int a, b, cls, gap, land; double len; godot::PackedFloat64Array p, cum; };
	struct Bridge { godot::Vector2 a, d; double L, w, ya, yb; int road; bool up; };
	godot::PackedByteArray hb_, cov_, code_, nb_, vmask_; // shared with the script, never written here
	const uint8_t *hb = nullptr, *cov = nullptr, *code = nullptr, *nb = nullptr, *vmask = nullptr;
	int64_t gw = 0, gh_ = 0, cw = 0, ch = 0, lw = 0, lh = 0, zw = 0, vw = 0;
	double hx = 0, hz = 0, ox = 0, oz = 0, p16[17] = {}, p12[13] = {};
	std::vector<int32_t> zstart; std::vector<Zone> zones; // level ground per km
	std::vector<Seg> segs; sf::Cells rcell; // rcell: numbers of segs
	std::vector<Bridge> br; sf::Cells bcell;
	struct Roads { std::vector<Road> re; std::vector<std::vector<int32_t>> radj; std::vector<double> rx, rz; sf::Cells cells; }; // cells: [road, stretch, ...]
	std::unique_ptr<Roads> net, net_old; std::atomic<Roads *> net_now{ nullptr }; godot::PackedByteArray vmask_old; // the ones before stay until the next change: another thread may be in the middle of reading them
	const Roads &roads() const { static const Roads none; const Roads *r = net_now.load(std::memory_order_acquire); return r ? *r : none; }

	// what stands in the way, collide.gd: tiles of 500 m with houses and trees, and the boxes of the base buildings
	struct Tile { godot::PackedFloat32Array o; godot::PackedInt32Array start, ids; int64_t nw; double used; };
	static constexpr double T = 500.0, C = 25.0, TALL = 29.0; static constexpr int64_t N = 20;
	std::unordered_map<int64_t, Tile> tiles; godot::Dictionary script_tiles; // the same tiles in the script. temple.gd takes some out there by itself, then the numbers differ and the script does the work until `tiles` is filled again
	std::unordered_map<int64_t, std::vector<int32_t>> bc; std::unordered_map<int64_t, double> bt; std::vector<double> bo;
	static int64_t key(int64_t x, int64_t z) { return x * (int64_t(1) << 32) + z; }
	bool same() const { return (int64_t)tiles.size() == script_tiles.size(); }

	inline int64_t h16(int64_t i) const { return hb[i] | hb[i + 1] << 8; }
	inline int64_t vc(double x, double z) const;
	inline double seg_(const Roads &R, int32_t k, int32_t i, double x, double z, double &px, double &pz, double &s) const;
	static void slice(const Road &E, double s0, double s1, std::vector<double> &out);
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
	void set_roads(const godot::Array &rn, const godot::Array &re, const godot::Array &radj, const godot::Dictionary &rhash);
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
	godot::PackedFloat64Array nearest_road(double x, double z, double max_r) const;
	bool on_road(double x, double z, double m) const;
	godot::PackedInt32Array search(int64_t ea, double as, int64_t eb, double bs, double bx, double bz, int64_t ban) const;
	godot::PackedFloat64Array along(const godot::PackedFloat64Array &from, const godot::PackedFloat64Array &to, const godot::PackedInt32Array &path) const;
	// bridges.gd
	godot::Vector2 leg(const godot::Vector2 &a, const godot::Vector2 &b, int64_t ban) const;
	bool by_bridge(const godot::Vector3 &p) const; // a bridge in this cell of 500 m
	godot::Array reach(const godot::PackedFloat64Array &starts, bool all) const;
	// game.gd
	godot::Vector3 slope(const godot::Vector3 &p, double e) const;
	bool steep(const godot::Vector3 &p, const godot::Vector3 &vel, double reach, double low, double y) const;
	godot::Vector3 hug(const godot::Vector3 &a, const godot::Vector3 &b, double L) const;
	godot::Vector3 over(const godot::Vector3 &a, const godot::Vector3 &b, double L) const;
	double skim(const godot::Vector3 &p, const godot::Vector3 &h, double L, double high) const;
	double dive(const godot::Vector3 &t, const godot::Vector2 &h, double dh) const;
	godot::Vector4 drive(const godot::Vector3 &p, const godot::Vector3 &vel, double dt, double slow, double speed, bool inf, double vy, double at_x, double at_z, double reach) const;
	// collide.gd. Only the main thread calls these
	void set_tiles(const godot::Dictionary &d) { script_tiles = d; tiles.clear(); }
	void set_tile(const godot::Vector2i &k, const godot::PackedFloat32Array &o, const godot::PackedInt32Array &start, const godot::PackedInt32Array &ids, int64_t nw, double used);
	void drop_tile(const godot::Vector2i &k) { tiles.erase(key(k.x, k.y)); }
	double tile_used(const godot::Vector2i &k) const;
	bool knows_tiles() const { return same(); }
	void clear_boxes() { bc.clear(); bt.clear(); bo.clear(); }
	void add_box(const godot::PackedFloat64Array &o, const godot::PackedInt32Array &cells, double top);
	void drop_box(int64_t n) { if (n >= 0 && n * 8 < (int64_t)bo.size()) bo[n * 8] = 1e12; }
	bool free_path(const godot::Vector3 &a, const godot::Vector3 &b, double h, double clock); // true = certainly nothing in the way, otherwise the script looks
};
