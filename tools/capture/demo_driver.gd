extends Node

# Demo driver for the preview video. Run tools/capture/capture.tscn.
# It opens the real main menu and walks every sheet with scripted keys and clicks.
# Each step prints a CHECK line, so a run also tests the slot and settings rules.
# The slots and prefs it touches in user:// are copied first and put back at the end.

const FRONT := "res://scenes/menus/front_sheet.tscn"
const SLOTS_DIR := "user://menu_slots"
const PREFS_PATH := "user://menu_prefs.cfg"
const KEYS := {"north": KEY_W, "south": KEY_S, "primary": KEY_F, "halt": KEY_ESCAPE}
const STEP := 0.2

var stash := {}
var had_dir := false
var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()

func _run() -> void:
	_stash_user_files()
	_seed_old_version(3)
	var front: Node = load(FRONT).instantiate()
	get_tree().root.add_child(front)
	get_tree().current_scene = front
	await _wait(0.7)

	# Main menu. Continue with nothing saved is refused.
	await _key("south")
	await _key("primary")
	_check(_notice() == "No slot to continue.", "continue refused with no slot")
	await _wait(0.7)

	# Load. Slot 3 holds an old version, so it is grey and a click says why.
	await _key("south")
	await _key("south")
	await _key("primary")
	_check(_sheet().name == "RecallSheet", "load menu open")
	_check(_row("Slot3").text == "Slot 3 old version", "old version caption")
	await _wait(0.4)
	await _click("Slot3")
	_check(_notice() == "That slot cannot load.", "old version refused")
	await _wait(0.8)
	await _key("halt")
	await _wait(0.3)

	# Settings. Louder stops at 1.0.
	for i in 4:
		await _key("south")
	await _key("primary")
	_check(_sheet().name == "PrefsSheet", "settings open")
	await _key("south")
	await _key("primary")
	await _key("primary")
	_check(is_equal_approx(_sheet().prefs.loudness, 1.0), "louder reaches 1.0")
	await _key("primary")
	_check(_notice() == "Loudness stays in range.", "loudness above 1.0 refused")
	await _wait(0.8)
	await _key("halt")
	await _wait(0.3)

	# Credits, with the mouse.
	await _click("Credits")
	_check(_sheet().name == "ThanksSheet", "credits open")
	await _wait(0.8)
	await _click("Back")
	await _wait(0.3)

	# Play, then pause and save.
	await _click("Play")
	_check(get_tree().current_scene.name == "PlayStage", "play scene open")
	await _wait(2.2)
	await _key("halt")
	_check(get_tree().paused and _sheet().name == "HaltSheet", "halt pauses")
	await _wait(0.4)
	await _key("south")
	await _key("south")
	await _key("primary")
	_check(_sheet().name == "KeepSheet", "save menu open over play")
	await _key("primary")
	_check(_notice() == "Slot 1 kept.", "empty slot saves without confirm")
	var first := _slot_seconds(1)
	_check(first >= 2, "slot 1 holds play seconds (%d)" % first)
	await _wait(0.6)

	# Saving again over slot 1 asks first. No keeps the old body.
	await _key("primary")
	_check(_sheet().name == "ConfirmSheet" and _notice() == "Overwrite slot 1?", "overwrite asks to confirm")
	await _wait(0.6)
	await _key("south")
	await _key("primary")
	_check(_sheet().name == "KeepSheet", "no returns to save menu")
	await _wait(0.4)
	await _click("Slot1")
	await _wait(0.5)
	await _click("Yes")
	_check(_sheet().name == "KeepSheet" and _slot_seconds(1) == first, "yes overwrites slot 1")
	await _wait(0.5)

	# Back to pause, resume, then ask to quit and answer no.
	await _key("halt")
	_check(_sheet().name == "HaltSheet", "back returns to pause")
	await _key("halt")
	_check(not get_tree().paused, "resume unpauses")
	await _wait(0.7)
	await _key("halt")
	for i in 3:
		await _key("south")
	await _key("primary")
	_check(_notice() == "Quit this starter?", "quit asks to confirm")
	await _wait(0.6)
	await _key("south")
	await _key("primary")
	_check(_sheet().name == "HaltSheet", "no keeps the game running")
	await _wait(0.3)
	await _key("halt")
	await _wait(0.6)

	print("DEMO DONE failures=%d" % failures)
	_restore_user_files()
	get_tree().quit()

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout

func _key(action: String) -> void:
	var down := InputEventKey.new()
	down.physical_keycode = KEYS[action]
	down.keycode = KEYS[action]
	down.pressed = true
	Input.parse_input_event(down)
	var up := down.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	await _wait(STEP)

func _click(row: String) -> void:
	var button: Control = _row(row)
	var spot := button.get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = spot
	move.global_position = spot
	Input.parse_input_event(move)
	await get_tree().process_frame
	for pressed in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.position = spot
		press.global_position = spot
		press.pressed = pressed
		Input.parse_input_event(press)
		await get_tree().process_frame
	await _wait(STEP)

# The sheet on screen: the pause overlay when one is open, else the scene.
func _sheet() -> Node:
	var scene := get_tree().current_scene
	if scene != null and "overlay" in scene and is_instance_valid(scene.overlay):
		return scene.overlay
	return scene

func _row(row: String) -> Control:
	return _sheet().get_node("Rows/" + row)

func _notice() -> String:
	var note: Node = _sheet().get_node_or_null("Notice")
	if note is Label:
		return note.text
	return ""

func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
	print("CHECK %s: %s" % ["ok" if ok else "FAIL", what])

func _slot_seconds(slot: int) -> int:
	var file := FileAccess.open("%s/slot_%d.json" % [SLOTS_DIR, slot], FileAccess.READ)
	if file == null:
		return -1
	var body: Variant = JSON.parse_string(file.get_as_text())
	if typeof(body) != TYPE_DICTIONARY:
		return -1
	return int(body.get("seconds", -1))

# Old-version body, the same shape the save menu writes.
func _seed_old_version(slot: int) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SLOTS_DIR))
	var file := FileAccess.open("%s/slot_%d.json" % [SLOTS_DIR, slot], FileAccess.WRITE)
	file.store_string("{\"version\": 0, \"loudness\": 0.5, \"seconds\": 7}")
	file.close()

func _user_paths() -> PackedStringArray:
	var paths := PackedStringArray([PREFS_PATH])
	for slot in range(1, 4):
		paths.append("%s/slot_%d.json" % [SLOTS_DIR, slot])
	return paths

func _stash_user_files() -> void:
	had_dir = DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(SLOTS_DIR))
	for path in _user_paths():
		if FileAccess.file_exists(path):
			stash[path] = FileAccess.get_file_as_bytes(path)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _restore_user_files() -> void:
	for path in _user_paths():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if stash.has(path):
			var file := FileAccess.open(path, FileAccess.WRITE)
			file.store_buffer(stash[path])
			file.close()
	if not had_dir:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOTS_DIR))
