extends Screen
class_name ProfileScreen

const MAX_NAME := 20
const AVATARS: AvatarOptions = preload("res://resources/avatars.tres")

var _list := UI.row([], 20)


func _ready() -> void:
	add_child(Backdrop.new())
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var title := UI.label("Tiny Task Timer", "Title", Color.TRANSPARENT, 56)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var question := UI.label("Who's playing?", "", UI.MUTED, 26)
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(900, 290)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list.alignment = BoxContainer.ALIGNMENT_CENTER
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	center.add_child(UI.panel("SidePanel", UI.column([title, question, scroll], 14)))
	_fill()


func go_back() -> void:
	get_tree().quit()


func _fill() -> void:
	UI.clear(_list)
	for user: User in main.state.user_profiles.values():
		_list.add_child(_card(user))
	var add := UI.button("New player", "Button", "plus", _new_player)
	add.custom_minimum_size = Vector2(190, 270)
	add.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	add.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add.add_theme_constant_override("icon_max_width", 64)
	_list.add_child(add)


func _card(user: User) -> Control:
	var level := Rewards.level_for_xp(user.xp)
	var name_label := UI.stretch_label(user.user_name, "Bold", 24)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var level_label := UI.label("Level %d" % level, "Muted")
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var play := UI.expand(UI.button("Play", "PrimaryButton", "", main.choose_user.bind(user)))
	var remove := UI.icon_button("trash", "Delete player", _delete_player.bind(user))
	var card := UI.panel("CardPanel", UI.column([
		UI.avatar(user.avatar_id, 96), name_label, level_label, UI.spacer(),
		UI.row([play, remove], 8),
	], 4))
	card.custom_minimum_size = Vector2(220, 270)
	return card


func _delete_player(user: User) -> void:
	var answer := await Dialog.ask(self, "Delete %s?" % user.user_name,
		"All of their quests, times and badges will be gone for good.",
		[["Cancel", "Button"], ["Delete", "DangerButton"]])
	if answer == 1:
		main.state.user_profiles.erase(user.user_name)
		main.save()
		_fill()


func _new_player() -> void:
	var dialog := Dialog.new()
	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "Your name"
	name_edit.max_length = MAX_NAME
	var problem := UI.label("", "Muted", UI.BEHIND)

	var group := ButtonGroup.new()
	var choices := UI.row([], 14)
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in AVATARS.options.size():
		var choice := Button.new()
		choice.theme_type_variation = "SplitRow"
		choice.toggle_mode = true
		choice.button_group = group
		choice.button_pressed = i == 0
		choice.custom_minimum_size = Vector2(120, 120)
		choice.icon = AVATARS.get_icon(i)
		choice.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		choice.expand_icon = true
		choice.add_theme_constant_override("icon_max_width", 96)
		choice.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# The theme tints icons to match text; these are full-colour pictures.
		for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			choice.add_theme_color_override("icon_%s_color" % state, Color.WHITE)
		choices.add_child(choice)

	var create := func() -> void:
		var player_name := name_edit.text.strip_edges()
		if player_name == "":
			problem.text = "Type a name first."
		elif main.state.user_profiles.has(player_name):
			problem.text = "%s is already playing. Pick another name." % player_name
		else:
			dialog.answer(1)
			return
		name_edit.grab_focus()
	name_edit.text_submitted.connect(func(_text: String) -> void: create.call())
	dialog.body.add_child(UI.label("New player", "Title", Color.TRANSPARENT, 30))
	dialog.body.add_child(name_edit)
	dialog.body.add_child(choices)
	dialog.body.add_child(problem)
	dialog.body.add_child(UI.row([
		UI.expand(UI.button("Cancel", "Button", "", dialog.answer.bind(0))),
		UI.expand(UI.button("Let's go!", "PrimaryButton", "", create)),
	]))
	name_edit.grab_focus.call_deferred()
	if await dialog.open(self) != 1:
		return

	var user := User.new()
	user.user_name = name_edit.text.strip_edges()
	user.avatar_id = group.get_pressed_button().get_index()
	main.state.user_profiles[user.user_name] = user
	main.save()
	main.choose_user(user)
