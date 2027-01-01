extends Control
class_name Dialog
## A question over everything else.
##     var answer := await Dialog.ask(self, "Title", "Body", [["Yes", "PrimaryButton"]])
## returns the index of the button, or -1 if it was dismissed.

signal answered(index: int)

var body := UI.column([], 18)


static func ask(parent: Node, title: String, text: String, buttons: Array) -> int:
	var dialog := Dialog.new()
	dialog.body.add_child(UI.label(title, "Title", Color.TRANSPARENT, 30))
	if text:
		dialog.body.add_child(UI.wrap_label(text))
	var actions := UI.row()
	for i in buttons.size():
		actions.add_child(UI.expand(UI.button(
			buttons[i][0], buttons[i][1], "", dialog.answer.bind(i))))
	dialog.body.add_child(actions)
	return await dialog.open(parent)


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.13, 0.09, 0.06, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	body.custom_minimum_size.x = 520
	center.add_child(UI.panel("SidePanel", body))
	add_to_group("dialogs")


func open(parent: Node) -> int:
	# Own layer, so dialogs sit above the house and every panel.
	var layer := CanvasLayer.new()
	layer.layer = 50
	parent.add_child(layer)
	layer.add_child(self)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.12)
	var result: int = await answered
	layer.queue_free()
	return result


func answer(index: int) -> void:
	answered.emit(index)
