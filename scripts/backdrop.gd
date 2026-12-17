extends Control

# Moving backdrop behind the menus: a grass field that scrolls, trees and flowers,
# and ninjas walking past. Art is Ninja Adventure by pixel-boy (CC0), see assets/CREDITS.md.
# One node draws it all in _draw. Delete scenes/menus/backdrop.tscn from a sheet to drop it.

const GRASS := preload("res://assets/pixelboy_ninja_adventure/tiles/grass_tile.png")
const NATURE := preload("res://assets/pixelboy_ninja_adventure/tiles/nature_props.png")
const WALKERS: Array[Texture2D] = [
	preload("res://assets/pixelboy_ninja_adventure/actors/ninja_blue.png"),
	preload("res://assets/pixelboy_ninja_adventure/actors/ninja_red.png"),
	preload("res://assets/pixelboy_ninja_adventure/actors/ninja_green.png"),
	preload("res://assets/pixelboy_ninja_adventure/actors/ninja_yellow.png"),
]
const PIXEL := 3.0
const SCROLL := 14.0
const WRAP := 256.0
# Region in nature_props.png (cut from TilesetNature), then where it sits on a strip one screen wide.
const PROPS := [
	[Rect2(0, 0, 32, 32), Vector2(60, 40)],
	[Rect2(176, 0, 48, 48), Vector2(300, 470)],
	[Rect2(32, 0, 32, 32), Vector2(520, 30)],
	[Rect2(272, 0, 16, 16), Vector2(700, 300)],
	[Rect2(224, 0, 48, 48), Vector2(930, 60)],
	[Rect2(304, 0, 16, 16), Vector2(1100, 420)],
	[Rect2(64, 0, 32, 32), Vector2(1180, 560)],
	[Rect2(128, 0, 48, 48), Vector2(80, 520)],
	[Rect2(320, 0, 16, 16), Vector2(480, 640)],
	[Rect2(96, 0, 32, 32), Vector2(820, 610)],
	[Rect2(288, 0, 16, 16), Vector2(160, 330)],
	[Rect2(336, 0, 16, 16), Vector2(1010, 250)],
]
# Lane height, walk speed in pixels per second, start offset.
const LANES := [[150.0, 46.0, 0.0], [610.0, 38.0, 500.0], [300.0, 54.0, 900.0], [470.0, 42.0, 260.0]]

# Shared by every sheet, so the scroll does not jump when the menu changes.
static var clock := 0.0

@export var veil := Color(0.137, 0.11, 0.216, 0.66)
@export var drift := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	if drift:
		clock += delta
	queue_redraw()

func _draw() -> void:
	_draw_grass()
	_draw_props()
	_draw_walkers()
	draw_rect(Rect2(Vector2.ZERO, size), veil)

func _draw_grass() -> void:
	var tile := GRASS.get_width() * PIXEL
	var shift := fposmod(clock * SCROLL, tile)
	for y in range(0, int(size.y / tile) + 1):
		for x in range(0, int(size.x / tile) + 2):
			draw_texture_rect(GRASS, Rect2(Vector2(x * tile - shift, y * tile), Vector2(tile, tile)), false)

func _draw_props() -> void:
	var span := size.x + WRAP
	for prop in PROPS:
		var region: Rect2 = prop[0]
		var spot: Vector2 = prop[1]
		var x := fposmod(spot.x - clock * SCROLL, span) - WRAP * 0.5
		draw_texture_rect_region(NATURE, Rect2(Vector2(x, spot.y), region.size * PIXEL), region)

func _draw_walkers() -> void:
	var span := size.x + WRAP
	for i in LANES.size():
		var lane: Array = LANES[i]
		var x := fposmod(lane[2] + clock * lane[1], span) - WRAP * 0.5
		# Column 3 of the sheet faces right; rows 0 to 3 are the walk cycle.
		var frame := int(clock * 7.0 + i) % 4
		var region := Rect2(48, frame * 16, 16, 16)
		draw_texture_rect_region(WALKERS[i % WALKERS.size()], Rect2(Vector2(x, lane[0]), Vector2(16, 16) * PIXEL), region)
