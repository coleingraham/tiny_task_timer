extends Control
class_name Screen
## Base for everything Main can show. Leaves clicks for the house unless a child takes them.

var main: Main


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Android's back button and Escape.
func go_back() -> void:
	main.show_home()


## Full-screen menu: meadow behind, one big panel in front. Returns the panel's column.
func build_page(title: String, max_width := 1180.0) -> VBoxContainer:
	add_child(Backdrop.new())
	var body := UI.column([], 16)
	body.add_child(UI.row([
		UI.icon_button("back", "Back", go_back), UI.stretch_label(title, "Title"),
	], 16))
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)
	var page := UI.panel("SidePanel", body)
	page.custom_minimum_size.x = max_width
	page.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	margin.add_child(page)
	return body
