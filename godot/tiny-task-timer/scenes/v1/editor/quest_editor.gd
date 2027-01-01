extends Screen
class_name QuestEditor
## Creates or changes a quest. Nothing is touched until Save.

const MAX_PARTS := 8

var _task: TaskData
var _name := LineEdit.new()
var _mode := OptionButton.new()
var _parts := UI.column([], 10)
var _add: Button
var _problem := UI.label("", "", UI.BEHIND)


func _init(task: TaskData = null) -> void:
	super()
	_task = task


func _ready() -> void:
	var body := build_page("Change quest" if _task else "New quest", 900)
	_name.placeholder_text = "Quest name, like Homework"
	_name.max_length = 40
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mode.add_item("Beat the clock", TaskData.GoalMode.RACE)
	_mode.add_item("Practice longer", TaskData.GoalMode.PRACTICE)
	_mode.custom_minimum_size = Vector2(230, 56)
	_mode.item_selected.connect(func(_i: int) -> void: _explain_mode())
	body.add_child(UI.row([_name, _mode]))
	var hint := UI.wrap_label("", "Muted")
	hint.name = "Hint"
	body.add_child(hint)
	body.add_child(UI.label("Parts, in order", "Bold"))
	body.add_child(UI.scroll(_parts))

	_add = UI.button("Add part", "Button", "plus", _on_add_pressed)
	var footer := UI.row([_add, _problem, UI.spacer()])
	if _task:
		footer.add_child(UI.button("Remove quest", "DangerButton", "trash", _remove_quest))
	footer.add_child(UI.button("Save", "GreenButton", "check", _save))
	body.add_child(footer)

	if _task:
		_name.text = _task.task_name
		_mode.select(_task.goal_mode)
		for subtask in _task.subtasks:
			_add_row(subtask)
	else:
		_add_row(null)
		_name.grab_focus.call_deferred()
	_explain_mode()


func _explain_mode() -> void:
	(find_child("Hint", true, false) as Label).text = (
		"The quickest finished run is the one to beat. Good for chores and homework."
		if _mode.selected == TaskData.GoalMode.RACE else
		"The run with the most time is the one to beat. Good for reading and music.")


func _add_row(subtask: SubtaskData) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = "Part name, like Reading"
	edit.max_length = 30
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var spot := OptionButton.new()
	spot.custom_minimum_size = Vector2(140, 56)
	spot.tooltip_text = "Where to do it"
	for id: String in House.SPOTS:
		spot.add_item(House.SPOTS[id])
	if subtask:
		edit.text = subtask.task_name
		spot.select(maxi(House.SPOTS.keys().find(subtask.spot), 0))
	var row := UI.row([], 10)
	row.add_child(edit)
	row.add_child(spot)
	row.add_child(UI.icon_button("up", "Move up", func() -> void:
		_parts.move_child(row, maxi(row.get_index() - 1, 0))))
	row.add_child(UI.icon_button("trash", "Remove part", func() -> void:
		_parts.remove_child(row)
		row.queue_free()
		_add.disabled = false))
	row.set_meta("subtask", subtask)
	row.set_meta("edit", edit)
	row.set_meta("spot", spot)
	_parts.add_child(row)
	_add.disabled = _parts.get_child_count() >= MAX_PARTS
	edit.text_submitted.connect(func(_text: String) -> void:
		if not _add.disabled:
			_on_add_pressed())
	return edit


func _on_add_pressed() -> void:
	_add_row(null).grab_focus.call_deferred()


func _save() -> void:
	var quest_name := _name.text.strip_edges()
	var rows := _parts.get_children().filter(
		func(row: Node) -> bool: return row.get_meta("edit").text.strip_edges() != "")
	if quest_name == "":
		_problem.text = "Give your quest a name."
		return
	if rows.is_empty():
		_problem.text = "Add at least one part."
		return

	var task := _task if _task else TaskData.new()
	task.task_name = quest_name
	task.goal_mode = _mode.selected as TaskData.GoalMode
	# Keep the parts that stayed first, so new ones get colours nobody is using.
	var kept := rows.map(func(row: Node) -> SubtaskData: return row.get_meta("subtask"))
	task.subtasks = task.subtasks.filter(func(s: SubtaskData) -> bool: return s in kept)
	var ordered: Array[SubtaskData] = []
	for row: Node in rows:
		var subtask: SubtaskData = row.get_meta("subtask")
		if not subtask:
			subtask = task.add_subtask("")
		subtask.task_name = row.get_meta("edit").text.strip_edges()
		subtask.spot = House.SPOTS.keys()[row.get_meta("spot").selected]
		ordered.append(subtask)
	task.subtasks = ordered
	if not _task:
		main.user.add_task(task)
	main.save()
	main.show_home()


func _remove_quest() -> void:
	var answer := await Dialog.ask(self, "Remove %s?" % _task.task_name,
		"It leaves your quest list. The time you spent on it still counts in your stats.",
		[["Cancel", "Button"], ["Remove", "DangerButton"]])
	if answer == 1:
		_task.archived = true
		main.save()
		main.show_home()
