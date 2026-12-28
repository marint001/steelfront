// Which version of the library is loaded. native.gd refuses one that does not fit the scripts.
#pragma once
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>
class SFInfo : public godot::RefCounted {
	GDCLASS(SFInfo, godot::RefCounted)
protected:
	static void _bind_methods() { godot::ClassDB::bind_method(godot::D_METHOD("api"), &SFInfo::api); }
public:
	int api() const { return 2; }
};
