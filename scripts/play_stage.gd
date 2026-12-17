extends Node2D

# Play scene for the pause menu. Not a game.
# Halt opens the pause scene over this node. The world freezes while it is open.
# Everything is laid out in screen pixels, so the menus' top-left lenses line up with it.

const SlotRules = preload("res://scripts/slot_rules.gd")
const PrefsRules = preload("res://scripts/prefs_rules.gd")
const SheetFlair = preload("res://scripts/sheet_flair.gd")
const HALT := "res://scenes/menus/halt_sheet.tscn"
const LOOP_CENTER := Vector2(640, 420)
const LOOP_RADIUS := Vector2(300, 140)

var slots: RefCounted
var prefs: RefCounted
var overlay: Node = null
var elapsed := 0.0

func _ready() -> void:
	slots = SlotRules.new()
	prefs = PrefsRules.new()
	prefs.recall_prefs()
	var guard: Node = get_node_or_null("/root/BootGuard")
	if guard != null:
		guard.set_loudness(prefs.loudness)
	elapsed = float(SlotRules.resume_seconds)
	SlotRules.resume_seconds = 0
	SlotRules.from_pause = false
	if get_tree().paused:
		get_tree().paused = false
	var lens : Node = get_node_or_null("SheetLens")
	if lens is Camera2D:
		(lens as Camera2D).make_current()
func _process(delta: float) -> void:
	elapsed += delta
	var readout : Node = get_node_or_null("SecondsReadout")
	if readout is Label:
		readout.text = "Seconds %d" % int(elapsed)
	_walk_runner()

# A ninja walks a loop so a paused game looks paused. Swap this for your game.
func _walk_runner() -> void:
	var runner : Node = get_node_or_null("Runner")
	if not (runner is Sprite2D):
		return
	var turn := elapsed * 0.6
	runner.position = LOOP_CENTER + Vector2(cos(turn), sin(turn)) * LOOP_RADIUS
	var heading := Vector2(-sin(turn) * LOOP_RADIUS.x, cos(turn) * LOOP_RADIUS.y)
	# Sheet columns: 0 down, 1 up, 2 left, 3 right. Rows 0 to 3 are the walk cycle.
	var column := 3 if heading.x > 0.0 else 2
	if absf(heading.y) > absf(heading.x):
		column = 0 if heading.y > 0.0 else 1
	runner.frame = (int(elapsed * 8.0) % 4) * 4 + column

func played_seconds() -> int:
	return int(elapsed)

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("halt"):
		return
	if overlay != null and is_instance_valid(overlay):
		return
	SlotRules.from_pause = true
	SlotRules.return_scene = HALT
	SheetFlair.cue(get_tree(), "confirm")
	open_overlay(HALT)
	get_viewport().set_input_as_handled()

func open_overlay(next_path: String) -> void:
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()
		overlay = null
	overlay = load(next_path).instantiate()
	add_child(overlay)
	# A Control under a Node2D has no parent rect, so give the sheet the screen size.
	if overlay is Control:
		(overlay as Control).size = get_viewport_rect().size
	if get_tree() != null:
		get_tree().paused = true

func close_overlay() -> void:
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null
	SlotRules.from_pause = false
	# The overlay brought its own lens. Take the view back when it closes.
	var lens : Node = get_node_or_null("SheetLens")
	if lens is Camera2D:
		(lens as Camera2D).make_current()
	if get_tree() != null:
		get_tree().paused = false
