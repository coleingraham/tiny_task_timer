extends RefCounted
class_name UI
## Colours and small builders shared by every screen. Shapes and fonts live in
## assets/ttt_theme.tres, which can be edited in the theme editor.

const INK := Color("3b2a20")
const MUTED := Color("75604f")
const SURFACE := Color("fffaf0")
const LINE := Color("eddcbe")
const ACCENT := Color("c94f1b")
const AHEAD := Color("1f7a3d")
const BEHIND := Color("a83a1e")
const GOLD := Color("e09a00")
const EMPTY := Color("e3d3b6")
const BREAK := Color("b9a68d")

## Chart colours in a fixed, colour-blind-checked order. Index by color_idx, never reshuffle.
const SERIES: Array[Color] = [
	Color("257de0"), Color("f47230"), Color("00b894"), Color("f2a600"),
	Color("ee7fac"), Color("008a17"), Color("6a4ce2"), Color("ec4647"),
]
const OTHER := Color("8d7b6a")


static func series_color(idx: int) -> Color:
	return SERIES[idx] if idx >= 0 and idx < SERIES.size() else OTHER


static func icon(id: String) -> Texture2D:
	return load("res://assets/icons/%s.svg" % id)


static func label(text: String, variation := "", color := Color.TRANSPARENT, size := 0) -> Label:
	var node := Label.new()
	node.text = text
	node.theme_type_variation = variation
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if color.a > 0.0:
		node.add_theme_color_override("font_color", color)
	if size > 0:
		node.add_theme_font_size_override("font_size", size)
	return node


## A label that shortens with "…" instead of pushing its neighbours around.
static func stretch_label(text: String, variation := "", size := 0) -> Label:
	var node := label(text, variation, Color.TRANSPARENT, size)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	node.clip_text = true
	return node


static func wrap_label(text: String, variation := "") -> Label:
	var node := label(text, variation)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


static func button(text: String, variation: String, icon_id: String, on_press: Callable) -> Button:
	var node := Button.new()
	node.text = text
	node.theme_type_variation = variation
	node.custom_minimum_size = Vector2(56, 56)
	if icon_id:
		node.icon = icon(icon_id)
		if text == "":
			node.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.pressed.connect(func() -> void:
		Sfx.play("tap")
		on_press.call())
	return node


static func icon_button(icon_id: String, tooltip: String, on_press: Callable) -> Button:
	var node := button("", "IconButton", icon_id, on_press)
	node.tooltip_text = tooltip
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return node


static func picture(texture: Texture2D, size: float, color := Color.WHITE) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture
	node.custom_minimum_size = Vector2(size, size)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	node.modulate = color
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func avatar(avatar_id: int, size: float) -> TextureRect:
	var options: AvatarOptions = preload("res://resources/avatars.tres")
	var node := picture(options.get_icon(avatar_id), size)
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return node


static func swatch(color: Color, size := 16.0) -> Panel:
	var node := Panel.new()
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(size / 3.0))
	node.add_theme_stylebox_override("panel", box)
	node.custom_minimum_size = Vector2(size, size)
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func row(children: Array = [], gap := 12) -> HBoxContainer:
	var node := HBoxContainer.new()
	return _fill(node, children, gap)


static func column(children: Array = [], gap := 12) -> VBoxContainer:
	var node := VBoxContainer.new()
	return _fill(node, children, gap)


static func panel(variation: String, child: Control) -> PanelContainer:
	var node := PanelContainer.new()
	node.theme_type_variation = variation
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	node.add_child(child)
	return node


static func spacer() -> Control:
	var node := Control.new()
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func scroll(child: Control) -> ScrollContainer:
	var node := ScrollContainer.new()
	node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# Leaves room for the scrollbar so it never covers a button.
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_right", 10)
	margin.mouse_filter = Control.MOUSE_FILTER_PASS
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(child)
	node.add_child(margin)
	return node


static func expand(node: Control) -> Control:
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


static func clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


static func stars(count: int, size: float) -> HBoxContainer:
	var node := row([], 6)
	for i in 3:
		node.add_child(picture(icon("star"), size, GOLD if i < count else EMPTY))
	return node


## Places a panel against the right edge at a fixed width, house showing on the left.
static func dock_right(node: Control, width: float) -> void:
	node.anchor_left = 1.0
	node.anchor_right = 1.0
	node.anchor_bottom = 1.0
	node.offset_left = -width
	node.offset_right = -16
	node.offset_top = 16
	node.offset_bottom = -16


static func _fill(node: BoxContainer, children: Array, gap: int) -> BoxContainer:
	node.add_theme_constant_override("separation", gap)
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	for child: Control in children:
		node.add_child(child)
	return node
