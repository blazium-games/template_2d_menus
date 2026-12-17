extends Node

# Look and sound for one menu sheet. Add it to a sheet as a child named Flair.
# It only reads the sheet's index, notice, and Rows, so the sheet scripts stay plain.
# Delete the Flair node and the sheet still works, just silent and still.
# Sounds play from the tree root, so a scene change does not cut them off.

const SOUNDS := {
	"move": preload("res://assets/obsydianx_interface_sfx/cursor_style_2.ogg"),
	"confirm": preload("res://assets/obsydianx_interface_sfx/confirm_style_2_001.ogg"),
	"back": preload("res://assets/obsydianx_interface_sfx/back_style_2_001.ogg"),
	"error": preload("res://assets/obsydianx_interface_sfx/error_style_2_001.ogg"),
	"kept": preload("res://assets/obsydianx_interface_sfx/confirm_style_2_004.ogg"),
}
const MUSIC := preload("res://assets/pixelboy_ninja_adventure/music/quiet.ogg")
const CUE_DB := -12.0
const MUSIC_DB := -24.0
const BACK_ROWS: PackedStringArray = ["Back", "No"]
const BAD := Color(1.0, 0.56, 0.69)
const GOOD := Color(0.61, 0.92, 0.68)
const ASK := Color(0.96, 0.9, 1.0)
# Seen as "the notice changed" after any confirm, so the same refusal twice still reacts.
const UNSEEN := "<unseen>"

var sheet: Control
var rows: Node
var last_index := -1
var last_notice := UNSEEN
var primed := false
var quiet_move := false
var bob := 0.0
var notice_home := Vector2.ZERO

# Play one short cue. Any script can call it, for example the play scene on pause.
static func cue(tree: SceneTree, what: String) -> void:
	if tree == null or not SOUNDS.has(what):
		return
	var player := AudioStreamPlayer.new()
	player.stream = SOUNDS[what]
	player.volume_db = CUE_DB
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.finished.connect(player.queue_free)
	tree.root.add_child(player)
	player.play()

# One soft music loop for every sheet. It lives on the root and is started once.
static func start_music(tree: SceneTree) -> void:
	if tree == null or tree.root.has_node("MenuMusic"):
		return
	var player := AudioStreamPlayer.new()
	player.name = "MenuMusic"
	player.stream = MUSIC
	player.volume_db = MUSIC_DB
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(player)
	player.play.call_deferred()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	sheet = get_parent() as Control
	if sheet == null:
		return
	rows = sheet.get_node_or_null("Rows")
	_dress()
	_hook_rows()
	start_music(get_tree())

# Over the play scene the sheet is a see-through veil, so the paused game stays in view.
func _dress() -> void:
	var host := sheet.get_parent()
	if host == null or not host.has_method("open_overlay"):
		return
	var wash := sheet.get_node_or_null("Wash")
	if wash is ColorRect:
		wash.color.a = 0.62
	var backdrop := sheet.get_node_or_null("Backdrop")
	if backdrop is CanvasItem:
		backdrop.visible = false
		backdrop.set_process(false)

func _hook_rows() -> void:
	if rows == null:
		return
	var i := 0
	for child in rows.get_children():
		if child is Button:
			child.pressed.connect(_on_row_pressed.bind(child))
			child.mouse_entered.connect(_on_row_hover.bind(i))
			i += 1

func _on_row_pressed(button: Button) -> void:
	_confirm_cue(String(button.name))

# The mouse moves the selection too, so keys and mouse never show two rows.
func _on_row_hover(i: int) -> void:
	if sheet.index == i:
		return
	sheet.index = i
	sheet._refresh()

func _input(event: InputEvent) -> void:
	if sheet == null or event is InputEventMouseButton:
		return
	if event.is_action_pressed("primary"):
		_confirm_cue(sheet.CHOICES[sheet.index])
	elif event.is_action_pressed("halt"):
		cue(get_tree(), "back")
		quiet_move = true
		last_notice = UNSEEN

func _confirm_cue(choice: String) -> void:
	cue(get_tree(), "back" if BACK_ROWS.has(choice) else "confirm")
	quiet_move = true
	last_notice = UNSEEN

func _process(delta: float) -> void:
	if sheet == null:
		return
	if not primed:
		_prime()
		return
	if sheet.index != last_index:
		last_index = sheet.index
		_style_rows()
		if not quiet_move:
			cue(get_tree(), "move")
		_pop(_selected())
	quiet_move = false
	if sheet.notice != last_notice:
		last_notice = sheet.notice
		_react(last_notice)
	_place_cursor(delta)

# First frame: the sheet has run its own _ready and has its size, so read its state
# without a sound and play the entrance.
func _prime() -> void:
	primed = true
	last_index = sheet.index
	last_notice = sheet.notice
	var note := sheet.get_node_or_null("Notice")
	if note is Control:
		notice_home = note.position
		_tone(note, ASK)
	_style_rows()
	_place_cursor(0.0)
	_enter()

func _selected() -> Control:
	if rows == null:
		return null
	return rows.get_node_or_null(String(sheet.CHOICES[sheet.index])) as Control

func _style_rows() -> void:
	if rows == null:
		return
	var picked := _selected()
	for child in rows.get_children():
		if child is Button:
			child.theme_type_variation = &"SelectedButton" if child == picked else &""

func _react(text: String) -> void:
	var note := sheet.get_node_or_null("Notice")
	if text == "" or not (note is Control):
		return
	if text.ends_with("?"):
		_tone(note, ASK)
		_pop(note)
	elif text.ends_with("kept."):
		_tone(note, GOOD)
		cue(get_tree(), "kept")
		_pop(note)
	else:
		_tone(note, BAD)
		cue(get_tree(), "error")
		_shake(note)

func _tone(note: Control, color: Color) -> void:
	note.add_theme_color_override("font_color", color)

func _tween() -> Tween:
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	return tween

func _pop(node: Control) -> void:
	if node == null:
		return
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2(1.08, 1.08)
	_tween().tween_property(node, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _shake(node: Control) -> void:
	var tween := _tween()
	for step in [14.0, -11.0, 8.0, -5.0, 2.0, 0.0]:
		tween.tween_property(node, "position", notice_home + Vector2(step, 0), 0.04)

# Sheets fade and slide in, so every change of menu reads as a change.
func _enter() -> void:
	var tween := _tween().set_parallel(true)
	for part in ["Title", "Frame", "Rows", "Cursor"]:
		var node := sheet.get_node_or_null(part)
		if node is Control:
			node.modulate.a = 0.0
			tween.tween_property(node, "modulate:a", 1.0, 0.2)
	if rows is Control:
		var home: Vector2 = rows.position
		rows.position = home + Vector2(0, 16)
		tween.tween_property(rows, "position", home, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _place_cursor(delta: float) -> void:
	var cursor := sheet.get_node_or_null("Cursor")
	var button := _selected()
	if not (cursor is Control) or button == null:
		return
	bob += delta
	var rect := button.get_global_rect()
	var nudge := sin(bob * 6.0) * 4.0
	cursor.global_position = Vector2(rect.position.x - cursor.size.x - 12.0 + nudge, rect.get_center().y - cursor.size.y * 0.5)
