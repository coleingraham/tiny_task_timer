extends Screen
class_name HomeScreen

const PANEL_WIDTH := 640.0
## Starter quests for a new player: [name, goal mode, parts as [name, spot]].
const TEMPLATES := [
	["Homework", TaskData.GoalMode.RACE, [["Reading", "bed"], ["Writing", "desk"], ["Math", "desk"]]],
	["Morning routine", TaskData.GoalMode.RACE, [["Get dressed", "bed"], ["Brush teeth", "desk"], ["Pack bag", "desk"]]],
	["Piano practice", TaskData.GoalMode.PRACTICE, [["Warm-up", "piano"], ["Songs", "piano"]]],
]


func _ready() -> void:
	main.house.make_room_for(PANEL_WIDTH)
	main.house.wandering = true

	var corner := UI.row([UI.button("Switch player", "Button", "people", main.show_profiles), _sound_button()], 10)
	corner.position = Vector2(16, 16)
	add_child(corner)

	var quests := UI.column([], 12)
	for task in main.user.open_tasks():
		quests.add_child(_quest_card(task))
	if quests.get_child_count() == 0:
		_add_templates(quests)
	var panel := UI.panel("SidePanel", UI.column([
		_player_header(), _week_row(), UI.scroll(quests),
		UI.row([
			UI.expand(UI.button("New quest", "Button", "plus", main.show_editor.bind(null))),
			UI.expand(UI.button("Stats", "Button", "chart", main.show_stats.bind(null))),
			UI.expand(UI.button("Badges", "Button", "medal", main.show_badges)),
		], 10),
	], 14))
	add_child(panel)
	UI.dock_right(panel, PANEL_WIDTH)


func go_back() -> void:
	main.show_profiles()


func _sound_button() -> Button:
	var button: Button
	button = UI.icon_button("sound_on" if main.state.sound_on else "sound_off", "Sound",
		func() -> void:
			button.icon = UI.icon("sound_on" if main.toggle_sound() else "sound_off"))
	return button


func _player_header() -> Control:
	var level := Rewards.level_for_xp(main.user.xp)
	var base := Rewards.xp_for_level(level)
	var needed := Rewards.xp_for_level(level + 1) - base
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 18
	bar.max_value = needed
	bar.value = main.user.xp - base
	var text := "%d XP to level %d" % [needed - int(bar.value), level + 1]
	var unlock := Rewards.next_decoration(level)
	if unlock and unlock.level == level + 1:
		text += " and the %s" % unlock.name.to_lower()
	return UI.row([
		UI.avatar(main.user.avatar_id, 84),
		UI.expand(UI.column([
			UI.row([UI.stretch_label(main.user.user_name, "Title", 30),
				UI.label("Level %d %s" % [level, Rewards.title_for_level(level)], "Bold")]),
			bar, UI.stretch_label(text, "Muted"),
		], 4)),
	], 16)


## Monday to Sunday, with a tick for each day something got done.
func _week_row() -> Control:
	var today := Utils.today()
	var monday := today - Utils.weekday(today)
	var days := Stats.active_days(main.user)
	var streak := Stats.streak(main.user, today)
	var dots := UI.row([], 8)
	for i in 7:
		var day := monday + i
		var done := day in days
		var dot := UI.swatch(UI.GOLD if done else UI.EMPTY, 30)
		var box: StyleBoxFlat = dot.get_theme_stylebox("panel")
		box.set_corner_radius_all(15)
		if day == today:
			box.set_border_width_all(3)
			box.border_color = UI.ACCENT
		if done:
			var tick := UI.picture(UI.icon("check"), 18, UI.INK)
			tick.position = Vector2(6, 6)
			dot.add_child(tick)
		else:
			var letter := UI.label("MTWTFSS"[i], "Muted", UI.MUTED, 15)
			letter.set_anchors_preset(Control.PRESET_FULL_RECT)
			letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			dot.add_child(letter)
		dots.add_child(dot)
	var streak_text := "%d day streak" % streak if streak > 0 else "Start a streak!"
	return UI.panel("SunkenPanel", UI.row([
		UI.picture(UI.icon("flame"), 30, UI.ACCENT if streak > 0 else UI.EMPTY),
		UI.stretch_label(streak_text, "Bold"), dots,
	]))


func _quest_card(task: TaskData) -> Control:
	var best := Stats.best_session(task)
	var facts: Array[String] = []
	if best:
		var word := "Best" if task.goal_mode == TaskData.GoalMode.RACE else "Longest"
		facts.append("%s %s" % [word, Utils.format_time(best.focus_seconds())])
	if not task.sessions.is_empty():
		var count := task.sessions.size()
		facts.append("Last %s" % Utils.format_time(task.sessions[-1].focus_seconds()))
		facts.append("%d run%s" % [count, "" if count == 1 else "s"])
	else:
		facts.append("%d part%s, not played yet" % [
			task.subtasks.size(), "" if task.subtasks.size() == 1 else "s"])

	var info := UI.column([
		UI.stretch_label(task.task_name, "Bold", 24),
		UI.stretch_label("  ·  ".join(facts), "Muted"),
	], 4)
	if not task.sessions.is_empty():
		info.add_child(SegmentBar.splits_of(task, task.sessions[-1]))
	return UI.panel("CardPanel", UI.row([
		UI.swatch(UI.series_color(task.color_idx), 20), UI.expand(info),
		UI.icon_button("pencil", "Change quest", main.show_editor.bind(task)),
		UI.button("Start", "PrimaryButton", "play", main.show_session.bind(task, null)),
	], 14))


func _add_templates(list: Container) -> void:
	list.add_child(UI.wrap_label(
		"Pick a quest to get going. You can change its parts any time, or make your own."))
	for template: Array in TEMPLATES:
		var parts := ", ".join(template[2].map(func(p: Array) -> String: return p[0]))
		list.add_child(UI.panel("CardPanel", UI.row([
			UI.expand(UI.column([
				UI.stretch_label(template[0], "Bold", 24), UI.stretch_label(parts, "Muted")], 2)),
			UI.button("Add", "PrimaryButton", "plus", _use_template.bind(template)),
		])))


func _use_template(template: Array) -> void:
	var task := TaskData.new()
	task.task_name = template[0]
	task.goal_mode = template[1]
	for part: Array in template[2]:
		task.add_subtask(part[0], part[1])
	main.user.add_task(task)
	main.save()
	main.show_home()
