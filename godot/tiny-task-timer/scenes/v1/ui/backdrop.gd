extends Control
class_name Backdrop
## The meadow from the house map, used behind full-screen menus.

const TILE := 64.0

var _grass := preload("res://assets/kenney_rpg-urban-pack/tilemap_packed.png")
var _plants := preload("res://assets/kenney_roguelike-rpg-pack/roguelikeSheet_transparent.png")


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP


func _draw() -> void:
	# Seeded, so the plants stay put when the window is resized.
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for x in ceili(size.x / TILE):
		for y in ceili(size.y / TILE):
			var cell := Rect2(x * TILE, y * TILE, TILE, TILE)
			draw_texture_rect_region(_grass, cell, Rect2(16, 16, 16, 16))
			var roll := random.randf()
			if roll < 0.14:
				var column := 29 + random.randi() % 3
				draw_texture_rect_region(_plants, cell, Rect2(column * 17, 9 * 17, 16, 16))
