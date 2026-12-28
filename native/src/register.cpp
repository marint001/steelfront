// Entry of the library: tells Godot about our classes. Every class gets one line in `init`.
#include <gdextension_interface.h>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/godot.hpp>
#include "sf_info.h"
#include "sf_map.h"
#include "sf_units.h"
using namespace godot;

static void init(ModuleInitializationLevel level) {
	if (level != MODULE_INITIALIZATION_LEVEL_SCENE) return;
	GDREGISTER_CLASS(SFInfo);
	GDREGISTER_CLASS(SFMap);
	GDREGISTER_CLASS(SFUnits);
}
static void done(ModuleInitializationLevel) {}

extern "C" GDExtensionBool GDE_EXPORT steelfront_init(GDExtensionInterfaceGetProcAddress get, GDExtensionClassLibraryPtr lib, GDExtensionInitialization *out) {
	GDExtensionBinding::InitObject obj(get, lib, out);
	obj.register_initializer(init); obj.register_terminator(done);
	obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
	return obj.init();
}
