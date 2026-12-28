class_name Native extends RefCounted
# The C++ part of the game (native/src, built by tools/build_native.mjs), see docs/CPP.md. It is optional: where it is missing, as on a Mac, the same rules run in GDScript.
# The library lies inside the .exe as data and is copied to user:// first, because Windows cannot load it from there. So the game stays one single file.
const API := 2 # must be what SFInfo.api() says: raise both when a function in C++ changes what it takes or answers
static var state := 0 # 0 not tried yet, 1 loaded, -1 not there
static var want := true # setting "cpp"
static var users: Array[Callable] = []
static func on() -> bool: return want and there()
static func there() -> bool:
	if state == 0: state = 1 if _load() else -1
	return state == 1
static func join(f: Callable) -> void: users.append(f); f.call(on()) # f(true) makes its C++ object, f(false) lets it go and calculates in GDScript
static func use(w: bool) -> void: # may be called in the middle of a match
	if w == want: return
	want = w; for f in users: if f.is_valid(): f.call(on())
	users = users.filter(func(f): return f.is_valid())
static func _put(path: String, b: PackedByteArray) -> bool: # written under another name first: a second copy of the game that starts now must never see half a file
	if FileAccess.file_exists(path) and FileAccess.get_file_as_bytes(path) == b: return true
	var tmp := "%s.%d" % [path, OS.get_process_id()]; var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_buffer(b); f.close(); DirAccess.rename_absolute(tmp, path)
	if FileAccess.file_exists(tmp): DirAccess.remove_absolute(tmp)
	return FileAccess.get_file_as_bytes(path) == b
static func _load() -> bool:
	if OS.get_name() != "Windows": return false
	var b := FileAccess.get_file_as_bytes("res://bin/steelfront.dll") if FileAccess.file_exists("res://bin/steelfront.dll") else PackedByteArray(); if b.is_empty(): return false
	var h := HashingContext.new(); h.start(HashingContext.HASH_MD5); h.update(b); var dir := "user://native"; var dll := "%s/%s.dll" % [dir, h.finish().hex_encode()] # one file for each version: a second copy of the game keeps its own open
	DirAccess.make_dir_recursive_absolute(dir)
	if not _put(dll, b): return false
	var ext := dll.trim_suffix(".dll") + ".gdextension"; var s := "[configuration]\nentry_symbol = \"steelfront_init\"\ncompatibility_minimum = \"4.8\"\n[libraries]\nwindows.x86_64 = \"%s\"\n" % ProjectSettings.globalize_path(dll)
	if not _put(ext, s.to_utf8_buffer()): return false
	var r := GDExtensionManager.load_extension(ext)
	if r != GDExtensionManager.LOAD_STATUS_OK and r != GDExtensionManager.LOAD_STATUS_ALREADY_LOADED: push_warning("The C++ library could not be loaded (%d), the game calculates without it" % r); return false
	var i = ClassDB.instantiate("SFInfo"); return i != null and i.api() == API
