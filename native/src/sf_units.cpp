// See sf_units.h. Every function names the one in the scripts that it stands for. The order of what is returned is always the order in which the script goes
// through the units, because ties, `break` and random numbers depend on it.
#include "sf_units.h"
#include <cmath>
#include <godot_cpp/core/gdextension_interface_loader.hpp>
#include <godot_cpp/variant/utility_functions.hpp>
#include <unordered_set>
using namespace godot;

static const double NEAR = 800, CLOSE_BY = 5000; // squares of `grid` and `big` in game.gd
static inline Variant fld(const Variant &e, const StringName &n) {
	Variant r; GDExtensionBool ok; ::godot::gdextension_interface::variant_get_named(e._native_ptr(), n._native_ptr(), r._native_ptr(), &ok); return r;
}
#define NAME(v, s) static const StringName v(s)
static inline Vector3 pos_of(const Variant &e) { NAME(N, "pos"); return fld(e, N); }
static inline bool alive(const Variant &e) { NAME(N, "alive"); return fld(e, N); }
static inline bool aboard(const Variant &e) { NAME(N, "in_v"); return fld(e, N).booleanize(); }
static inline uint64_t id_of(const Variant &e) { return ::godot::gdextension_interface::variant_get_object_instance_id(e._native_ptr()); }
static inline int cell(double v, double size) { return int(std::floor(v / size)); }

void SFUnits::_bind_methods() {
#define BIND(f, ...) ClassDB::bind_method(D_METHOD(#f, ##__VA_ARGS__), &SFUnits::f)
	BIND(clear); BIND(living, "ents"); BIND(grid, "live"); BIND(fits, "d"); BIND(holders, "pts", "ox", "oz"); BIND(gone, "ents");
	BIND(far, "live", "cam", "unseen"); BIND(sort, "live", "ox", "oz"); BIND(most, "e", "m", "arm"); BIND(around, "t", "p", "r", "ox", "oz"); BIND(alone, "t", "p", "ox", "oz");
	BIND(seers, "t", "what", "at", "f"); BIND(lookers, "live", "t", "e"); BIND(prey, "t", "p", "r", "ox", "oz", "spotted", "inview", "now", "jet"); BIND(aim); BIND(meet, "a", "b", "t");
	BIND(sky, "shots", "foes"); BIND(shots, "team", "p", "r", "guns"); BIND(flyers, "team", "p", "r", "spy"); BIND(eyes, "team", "list"); BIND(look, "team", "p", "stl", "kind", "small", "least", "low");
}
void SFUnits::Cells::add(Key k, int i) {
	auto q = at.find(k); int j;
	if (q != at.end()) j = q->second;
	else { j = int(n++); at.emplace(k, j); if (c.size() < n) c.emplace_back(); c[j].k = k; c[j].u.clear(); }
	c[j].u.push_back(i);
}
SFUnits::Info &SFUnits::info(const Variant &e) {
	uint64_t id = id_of(e); auto q = infos.find(id); if (q != infos.end()) return q->second;
	NAME(T, "team"); NAME(R, "r"); NAME(C, "cy"); NAME(U, "unit"); NAME(D, "dom"); NAME(Y, "type"); NAME(X, "aux");
	Info i; i.id = id; i.team = fld(e, T); i.r = fld(e, R); i.cy = fld(e, C); i.unit = fld(e, U); i.aux = fld(e, X);
	String dom = fld(e, D), type = fld(e, Y); i.ground = dom == "ground"; i.drone = dom == "drone"; i.air = dom == "heli" || dom == "jet"; i.hull = type == "cv" || type == "ship";
	return infos.emplace(id, i).first->second; // the address of an entry stays the same until it is erased
}
void SFUnits::clear() { // new_match: let everything go
	list = Array(); who.clear(); near.clear(); dict = Dictionary(); first = Array(); dict_n = -1; spot.clear();
	for (Side &S : side) { S.e = Array(); S.i.clear(); S.x.clear(); S.z.clear(); for (auto &r : S.range) r.clear(); S.far.clear(); }
	threats = Array(); shot.clear(); for (int t = 0; t < 2; t++) { foes[t] = Array(); foe[t].clear(); eye[t].clear(); }
	infos.clear();
}

// ---------------- once a step ----------------
Array SFUnits::living(const Array &ents) { // step: live = ents.filter(alive and in_v == null)
	Array r = ents.slice(0, 0); int n = ents.size(); // keeps the type
	for (int i = 0; i < n; i++) { const Variant &e = ents[i]; if (alive(e) && !aboard(e)) r.push_back(e); }
	return r;
}
Dictionary SFUnits::grid(const Array &live) { // step: grid. Every list is kept as a copy: the script may change its own at any time (live.append when somebody jumps out), and the numbers in `near` would not fit any more
	list = live.duplicate(); near.clear(); who.clear(); int n = live.size(); who.reserve(n);
	for (int i = 0; i < n; i++) { const Variant &e = live[i]; Vector3 p = pos_of(e); near.add(Key{ cell(p.x, NEAR), cell(p.z, NEAR) }, i); who.push_back(&info(e)); }
	dict = Dictionary(); first = Array();
	for (size_t j = 0; j < near.n; j++) { Array a; for (int i : near.c[j].u) a.push_back(live[i]); if (j == 0) first = a; dict[Vector2i(near.c[j].k.x, near.c[j].k.z)] = a; }
	dict_n = dict.size(); return dict;
}
bool SFUnits::fits(const Dictionary &d) { return dict_n > 0 && d.size() == dict_n && UtilityFunctions::is_same(d.get(Vector2i(near.c[0].k.x, near.c[0].k.z), Variant()), first); } // is `grid` still the one we made? Tests fill their own
PackedInt32Array SFUnits::holders(const PackedFloat64Array &pts, double ox, double oz) { // _capture: soldiers and vehicles within 42 m of each flag, those of Blue minus those of Red. pts: x, z
	PackedInt32Array out; int n = int(pts.size() / 2); out.resize(n); int32_t *o = out.ptrw(); const double *q = pts.ptr();
	for (int k = 0; k < n; k++) {
		o[k] = 0; Vector3 c(q[k * 2] - ox, 0, q[k * 2 + 1] - oz); int x = cell(c.x, NEAR), z = cell(c.z, NEAR);
		for (int i = -1; i < 2; i++) for (int j = -1; j < 2; j++) {
			const std::vector<int> *l = near.find(x + i, z + j); if (!l) continue;
			for (int u : *l) {
				if (!who[u]->ground) continue;
				const Variant &e = list[u]; Vector3 p = pos_of(e); Vector2 d(double(p.x) - double(c.x), double(p.z) - double(c.z)); if (double(d.length_squared()) < 1764 && alive(e)) o[k] += who[u]->team == 0 ? 1 : -1;
			}
		}
	}
	return out;
}
bool SFUnits::gone(const Array &ents) { // step: is there a dead unit to be taken out of `ents`?
	NAME(U, "unit"); NAME(P, "is_player"); int n = ents.size();
	for (int i = 0; i < n; i++) { const Variant &e = ents[i]; if (!alive(e) && bool(fld(e, U)) && !bool(fld(e, P))) return true; }
	return false;
}
PackedByteArray SFUnits::far(const Array &live, const Vector3 &cam, double unseen) { // far_off for soldiers, vehicles and buildings: 0 no, 1 ask far_off, 2 yes, if it has no target, was not hit lately and waits for no attack
	NAME(P, "is_player"); NAME(F, "fall"); int n = live.size(); PackedByteArray out; out.resize(n); uint8_t *o = out.ptrw();
	double in = (unseen - 100) * (unseen - 100), off = (unseen + 100) * (unseen + 100);
	for (int k = 0; k < n; k++) {
		const Variant &e = live[k]; const Info &i = k < int(who.size()) && who[k]->id == id_of(e) ? *who[k] : info(e);
		if (i.air) { o[k] = 1; continue; }
		if (!i.ground && i.unit) { o[k] = 0; continue; }
		double d = cam.distance_squared_to(pos_of(e)); o[k] = d < in ? 0 : d < off ? 1 : 2; // others may have moved it a little before its turn comes
		if (o[k] == 2 && i.unit && (bool(fld(e, P)) || !Dictionary(fld(e, F)).is_empty())) o[k] = 0;
	}
	return out;
}

// ---------------- four times a second: who is where ----------------
Array SFUnits::sort(const Array &live, double ox, double oz) { // _sort_big. Returns the units whose range it does not know yet: the script answers with most()
	NAME(S_, "see"); NAME(R, "radar"); Array ask; for (Side &S : side) { S.e = Array(); S.i.clear(); S.x.clear(); S.z.clear(); S.far.clear(); }
	int n = live.size();
	for (int k = 0; k < n; k++) {
		const Variant &e = live[k]; Info &i = info(e); Side &S = side[i.team & 1]; Vector3 p = pos_of(e); double x = double(p.x) + ox, z = double(p.z) + oz;
		S.far.add(Key{ cell(x, CLOSE_BY), cell(z, CLOSE_BY) }, int(S.i.size())); S.e.push_back(e); S.i.push_back(&i); S.x.push_back(float(x)); S.z.push_back(float(z));
		double see = fld(e, S_); bool radar = fld(e, R); if (see != i.see || radar != i.radar) { i.see = see; i.radar = radar; ask.push_back(e); }
	}
	if (infos.size() > size_t(n) * 3 + 2000) { // forget the dead
		std::unordered_set<uint64_t> used; for (Side &S : side) for (const Info *i : S.i) used.insert(i->id);
		for (const Info *i : who) used.insert(i->id);
		for (auto q = infos.begin(); q != infos.end();) if (used.count(q->first)) ++q; else q = infos.erase(q);
	}
	stale = true; return ask;
}
void SFUnits::most(const Variant &e, const Vector3 &m, double arm) { Info &i = info(e); i.most = m; i.arm = arm; stale = true; }
void SFUnits::reach(Side &S) { size_t n = S.i.size(); for (int k = 0; k < 3; k++) { S.range[k].resize(n); for (size_t i = 0; i < n; i++) { double m = S.i[i]->most[k]; S.range[k][i] = float(m * m); } } }
Array SFUnits::around(int t, const Vector3 &p, double r, double ox, double oz) { // around
	r += 300.0; Side &S = side[t]; if (r > CLOSE_BY * 2.5) return S.e;
	Array out; double x = double(p.x) + ox, z = double(p.z) + oz; int x1 = cell(x + r, CLOSE_BY), z1 = cell(z + r, CLOSE_BY);
	for (int i = cell(x - r, CLOSE_BY); i <= x1; i++) for (int j = cell(z - r, CLOSE_BY); j <= z1; j++) { const std::vector<int> *l = S.far.find(i, j); if (l) for (int u : *l) out.push_back(S.e[u]); }
	return out;
}
bool SFUnits::alone(int t, const Vector3 &p, double ox, double oz) { // far_shot: nobody of side t in this square of 5 km or the next ones
	int x = cell(double(p.x) + ox, CLOSE_BY), z = cell(double(p.z) + oz, CLOSE_BY);
	for (int i = -1; i < 2; i++) for (int j = -1; j < 2; j++) if (side[t].far.find(x + i, z + j)) return false;
	return true;
}
Array SFUnits::seers(int t, int what, const Vector2 &at, double f) { // _spot: who of side t could see something there at all. what: 0 aircraft, 1 ships, 2 the rest
	if (stale) { reach(side[0]); reach(side[1]); stale = false; }
	Side &S = side[t]; Array out; size_t n = S.i.size(); const std::vector<float> &R = S.range[what];
	for (size_t i = 0; i < n; i++) if (!(double(Vector2(S.x[i], S.z[i]).distance_squared_to(at)) > double(R[i]) * f)) out.push_back(S.e[int(i)]);
	return out;
}
Array SFUnits::lookers(const Array &live, int t, const Variant &e) { // fog._in_sight: who of side t could see this building or hear its radar. _most() is never less than what fog.sight() says
	Array out; const Info &b = info(e); Vector3 at = pos_of(e); int n = live.size();
	for (int k = 0; k < n; k++) {
		const Variant &o = live[k]; const Info &i = info(o); if (i.team != t) continue;
		double d2 = pos_of(o).distance_squared_to(at), r = double(i.most.z) + b.r, a = b.aux ? i.arm + 10 : 0;
		if (i.see >= 0 && d2 > r * r && d2 > a * a) continue;
		out.push_back(o);
	}
	return out;
}
Array SFUnits::prey(int t, const Vector3 &p, double r, double ox, double oz, const Dictionary &spotted, const Dictionary &inview, double now, bool jet) { // pick_target: around() without those that are out of reach or that nobody has found
	Array out; Side &S = side[t]; double most = r * r * 1.0001 + 1;
	auto test = [&](int u) {
		const Variant &e = S.e[u]; const Info &i = *S.i[u]; double d2 = p.distance_squared_to(pos_of(e)); if (d2 > most) return;
		if (i.unit ? d2 > (i.drone ? 90001 : 490001) : i.aux || !jet) if (!(double((i.unit || i.aux ? spotted : inview).get(e, 0.0)) >= now)) return;
		out.push_back(e);
	};
	double q = r + 300; if (q > CLOSE_BY * 2.5) { int n = int(S.i.size()); for (int u = 0; u < n; u++) test(u); return out; }
	double x = double(p.x) + ox, z = double(p.z) + oz; int x1 = cell(x + q, CLOSE_BY), z1 = cell(z + q, CLOSE_BY);
	for (int i = cell(x - q, CLOSE_BY); i <= x1; i++) for (int j = cell(z - q, CLOSE_BY); j <= z1; j++) { const std::vector<int> *l = S.far.find(i, j); if (l) for (int u : *l) test(u); }
	return out;
}

// ---------------- defences and warnings ----------------
void SFUnits::sky(const Array &shots, const Array &f) { // shield._look: the missiles in the air and what flies or swims at each side
	static const Variant P("pos"), T("team"), W("w"), S("stl"); NAME(H, "stealth"); NAME(Y, "type");
	threats = shots.duplicate(); int n = shots.size(); shot.resize(n);
	for (int i = 0; i < n; i++) { Dictionary p = shots[i]; Dictionary w = p[W]; shot[i] = Shot{ p[P], int(p[T]), double(w[S]) }; }
	for (int t = 0; t < 2; t++) {
		foes[t] = Array(f[t]).duplicate(); int m = foes[t].size(); foe[t].resize(m);
		for (int i = 0; i < m; i++) { const Variant &e = foes[t][i]; double s = fld(e, H); foe[t][i] = Foe{ pos_of(e), s > 1 ? s : 1.0, String(fld(e, Y)) == "d_lite" }; }
	}
}
Array SFUnits::shots(int team, const Vector3 &p, double r, bool guns) { // _launcher, _guns: missiles of the other side within r metres, stealthy ones only closer
	Array out; int n = int(shot.size());
	for (int i = 0; i < n; i++) { const Shot &s = shot[i]; if (s.team != team && double(s.p.distance_to(p)) < r * (guns ? (1.0 + s.stl) / 2 : s.stl)) out.push_back(threats[i]); }
	return out;
}
Array SFUnits::flyers(int team, const Vector3 &p, double r, double spy) { // the same for aircraft, drones and boats. spy: how far the light spy drones count
	Array out; int n = int(foe[team].size());
	for (int i = 0; i < n; i++) { const Foe &f = foe[team][i]; if (double(f.p.distance_to(p)) <= (f.spy ? spy : r * f.far)) out.push_back(foes[team][i]); }
	return out;
}
void SFUnits::eyes(int team, const Array &list) { // alarm._eyes: [unit, [three distances] or null, small radar]
	int n = list.size(); eye[team].resize(n);
	for (int i = 0; i < n; i++) {
		Array q = list[i]; Eye &o = eye[team][i]; o.p = pos_of(q[0]); o.small = q[2]; o.any = q[1].get_type() != Variant::NIL;
		if (o.any) { Array r = q[1]; for (int k = 0; k < 3; k++) o.r[k] = r[k]; }
	}
}
PackedInt32Array SFUnits::look(int team, const Vector3 &p, double stl, int kind, double small, double least, bool low) { // alarm._look: [] nobody, [-1] somebody for certain, else those who see it when no hill is in between
	PackedInt32Array out; int n = int(eye[team].size());
	for (int i = 0; i < n; i++) {
		const Eye &o = eye[team][i]; double d = o.p.distance_to(p); bool sure = o.small && d < small * stl;
		if (!sure) { double r = o.any && kind >= 0 ? o.r[kind] * stl : least; if (r < least) r = least; if (d > r) continue; sure = !low; }
		if (sure) { out.resize(1); out.set(0, -1); return out; }
		out.push_back(i);
	}
	return out;
}

// ---------------- projectiles ----------------
void SFUnits::aim() { size_t n = who.size(); spot.resize(n); for (size_t i = 0; i < n; i++) spot[i] = pos_of(list[int(i)]); } // upd_projs: where everybody is now, nobody moves while the projectiles do
Array SFUnits::meet(const Vector3 &a, const Vector3 &b, int t) { // _step_proj: enemies of side t that the way from a to b may touch, in the order of `grid`. Ships are long: the script asks their hull
	Array out; int x = cell(b.x, NEAR), z = cell(b.z, NEAR); double ax = a.x, ay = a.y, az = a.z, dx = double(b.x) - ax, dy = double(b.y) - ay, dz = double(b.z) - az, l2 = dx * dx + dy * dy + dz * dz;
	for (int i = -1; i < 2; i++) for (int k = -1; k < 2; k++) {
		const std::vector<int> *l = near.find(x + i, z + k); if (!l) continue;
		for (int u : *l) {
			const Info &e = *who[u]; if (e.team == t) continue;
			double px = spot[u].x - ax, py = double(spot[u].y) + e.cy - ay, pz = spot[u].z - az, s = l2 > 0 ? (px * dx + py * dy + pz * dz) / l2 : 0; s = s < 0 ? 0 : s > 1 ? 1 : s;
			double ex = px - dx * s, ey = py - dy * s, ez = pz - dz * s, r = e.hull ? 400 : e.r + 4; if (ex * ex + ey * ey + ez * ez < r * r) out.push_back(list[u]);
		}
	}
	return out;
}
