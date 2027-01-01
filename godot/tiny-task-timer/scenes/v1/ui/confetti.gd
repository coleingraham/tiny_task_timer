extends Control
class_name Confetti
## A short burst that removes itself.

const LIFETIME := 3.5

var _bits: Array = []
var _age := 0.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	for i in 130:
		_bits.append({
			"at": Vector2(randf() * size.x, randf_range(-size.y * 0.7, -10.0)),
			"speed": Vector2(randf_range(-40, 40), randf_range(190, 420)),
			"spin": randf_range(-6, 6), "size": randf_range(8, 16),
			"color": UI.SERIES[i % UI.SERIES.size()],
		})


func _process(delta: float) -> void:
	_age += delta
	if _age > LIFETIME:
		queue_free()
	for bit: Dictionary in _bits:
		bit.at += bit.speed * delta
	queue_redraw()


func _draw() -> void:
	var alpha := clampf(LIFETIME - _age, 0.0, 1.0)
	for bit: Dictionary in _bits:
		draw_set_transform(bit.at, bit.spin * _age)
		draw_rect(Rect2(-bit.size / 2, -bit.size / 4, bit.size, bit.size / 2),
			Color(bit.color, alpha))
