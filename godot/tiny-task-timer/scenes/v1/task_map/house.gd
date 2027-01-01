extends Node2D
class_name House
## The room behind every screen: avatar, work spots and unlocked decorations.

signal spot_clicked(spot_id: String)

const SPOTS := {"desk": "Desk", "piano": "Piano", "bed": "Bed"}
const CELL := 16.0
## Middle of the house and its garden in map pixels, and the area that should stay in view.
const CENTER := Vector2(96, 90)
const VISIBLE_AREA := Vector2(226, 190)
const SHEETS := {
	"rpg": preload("res://assets/kenney_roguelike-rpg-pack/roguelikeSheet_transparent.png"),
	"indoor": preload("res://assets/kenney_roguelike-indoors/roguelikeIndoor_transparent.png"),
}

var wandering := false
var _panel_width := 0.0
var _wander_wait := 3.0

@onready var character := $Character
@onready var locations := $TaskLocations
@onready var decorations := $Decorations
@onready var camera: Camera2D = $Camera2D
@onready var ground: TileMapLayer = $BelowPlayer/TileMapLayerGround


func _ready() -> void:
	_extend_ground()
	for location in locations.get_children():
		location.clicked.connect(func(id: String) -> void: spot_clicked.emit(id))
	get_viewport().size_changed.connect(_update_camera)
	_update_camera()


func _process(delta: float) -> void:
	if not wandering:
		return
	_wander_wait -= delta
	if _wander_wait <= 0.0:
		_wander_wait = randf_range(5.0, 10.0)
		walk_to(SPOTS.keys().pick_random())


func setup(avatar_id: int, level: int) -> void:
	character.set_avatar(avatar_id)
	show_decorations(level)


func show_decorations(level: int) -> void:
	UI.clear(decorations)
	for item: Dictionary in Rewards.decorations_at(level):
		for tile: Array in item.tiles:
			var sprite := Sprite2D.new()
			sprite.texture = tile_texture(tile)
			sprite.centered = false
			sprite.position = Vector2(tile[3], tile[4]) * CELL
			decorations.add_child(sprite)


static func tile_texture(tile: Array) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = SHEETS[tile[0]]
	texture.region = Rect2(tile[1] * 17, tile[2] * 17, 16, 16)
	return texture


## Keeps the house centred in whatever a right-hand panel leaves free.
func make_room_for(panel_width: float) -> void:
	_panel_width = panel_width
	_update_camera()


func set_spots_active(active: bool) -> void:
	for location in locations.get_children():
		location.active = active


func walk_to(spot_id: String) -> void:
	for location in locations.get_children():
		if location.spot_id == spot_id:
			character.move_to(location.area.global_position)


## Shows what the avatar is doing. "" hides it.
func set_bubble(icon_id: String) -> void:
	character.set_bubble(icon_id)


func celebrate() -> void:
	character.celebrate()


func _update_camera() -> void:
	var view := get_viewport_rect().size
	var free := Vector2(view.x - _panel_width, view.y)
	var fit := minf(free.x / VISIBLE_AREA.x, free.y / VISIBLE_AREA.y)
	camera.zoom = Vector2(fit, fit)
	camera.position = CENTER + Vector2(_panel_width / 2.0 / fit, 0)


## The map only has grass around the house; wide screens need more.
func _extend_ground() -> void:
	for x in range(-25, 50):
		for y in range(-12, 26):
			var cell := Vector2i(x, y)
			if ground.get_cell_source_id(cell) == -1:
				ground.set_cell(cell, 0, Vector2i(1, 1))
