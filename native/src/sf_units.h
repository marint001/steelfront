// The units: lists and sieves for game.gd, shield.gd and fog.gd (task B in docs/CPP.md). The decisions stay in the scripts.
// It keeps no copy of a unit. What can change is read from the Ent itself when it is asked (about 30 ns a field, cheaper than any list that GDScript
// has to fill first); only what never changes in the life of a unit is remembered (Info).
#pragma once
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_float64_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <unordered_map>
#include <vector>

class SFUnits : public godot::RefCounted {
	GDCLASS(SFUnits, godot::RefCounted)
	struct Info { // what stays the same as long as a unit exists
		uint64_t id = 0; int team = 0; double r = 0; double cy = 0; bool unit = true; bool ground = false; bool drone = false; bool air = false; bool hull = false; bool aux = false;
		double see = -1; bool radar = false; godot::Vector3 most; double arm = 0; // from _most() in game.gd, see = -1: not known yet; arm: reach of its anti-radar missiles
	};
	struct Key { int x, z; bool operator==(const Key &o) const { return x == o.x && z == o.z; } };
	struct Hash { size_t operator()(const Key &k) const { return size_t(uint32_t(k.x) * 73856093u ^ uint32_t(k.z) * 19349663u); } };
	struct Cell { Key k; std::vector<int> u; };
	struct Cells { // squares in the order in which they were first used, like the keys of a Dictionary
		std::vector<Cell> c; std::unordered_map<Key, int, Hash> at; size_t n = 0;
		void clear() { at.clear(); n = 0; }
		void add(Key k, int i);
		const std::vector<int> *find(int x, int z) const { auto q = at.find(Key{ x, z }); return q == at.end() ? nullptr : &c[q->second].u; }
	};
	std::unordered_map<uint64_t, Info> infos;
	Info &info(const godot::Variant &e);
	// the squares of 800 m, once a step
	godot::Array list; std::vector<const Info *> who; Cells near; godot::Dictionary dict; godot::Array first; int dict_n = -1; std::vector<godot::Vector3> spot;
	// everybody by side, four times a second
	struct Side { godot::Array e; std::vector<const Info *> i; std::vector<float> x, z, range[3]; Cells far; } side[2];
	void reach(Side &S);
	// what flies at somebody, five times a second (shield.gd)
	struct Shot { godot::Vector3 p; int team; double stl; };
	struct Foe { godot::Vector3 p; double far; bool spy; };
	godot::Array threats, foes[2]; std::vector<Shot> shot; std::vector<Foe> foe[2];
	// everybody who looks out for missiles, twice a second (alarm.gd)
	struct Eye { godot::Vector3 p; double r[3]; bool any, small; }; std::vector<Eye> eye[2];
	bool stale = false; // new units whose range is not known yet
protected:
	static void _bind_methods();
public:
	void clear();
	godot::Array living(const godot::Array &ents);
	godot::Dictionary grid(const godot::Array &live);
	bool fits(const godot::Dictionary &d);
	godot::PackedInt32Array holders(const godot::PackedFloat64Array &pts, double ox, double oz);
	bool gone(const godot::Array &ents);
	void bury(godot::Dictionary d);
	godot::PackedByteArray far(const godot::Array &live, const godot::Vector3 &cam, double unseen);
	godot::Array sort(const godot::Array &live, double ox, double oz);
	void most(const godot::Variant &e, const godot::Vector3 &m, double arm);
	godot::Array around(int t, const godot::Vector3 &p, double r, double ox, double oz);
	bool alone(int t, const godot::Vector3 &p, double ox, double oz);
	godot::Array seers(int t, int what, const godot::Vector2 &at, double f);
	godot::Array lookers(const godot::Array &live, int t, const godot::Variant &e);
	godot::Array prey(int t, const godot::Vector3 &p, double r, double ox, double oz, const godot::Dictionary &spotted, const godot::Dictionary &inview, double now, bool jet);
	void aim();
	void sky(const godot::Array &shots, const godot::Array &foes);
	godot::Array shots(int team, const godot::Vector3 &p, double r, bool guns);
	godot::Array flyers(int team, const godot::Vector3 &p, double r, double spy);
	void eyes(int team, const godot::Array &list);
	godot::PackedInt32Array look(int team, const godot::Vector3 &p, double stl, int kind, double small, double least, bool low);
	godot::Array meet(const godot::Vector3 &a, const godot::Vector3 &b, int t);
};
