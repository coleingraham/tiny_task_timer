extends Screen
class_name ResultsScreen

const PANEL_WIDTH := 620.0

## From Rewards.finish_session().
var _summary: Dictionary


func _init(summary: Dictionary) -> void:
	super()
	_summary = summary


func _ready() -> void:
	var task: TaskData = _summary.task
	var session: SessionRecord = _summary.session
	main.house.make_room_for(PANEL_WIDTH)

	var clock := TimeLabel.new(64)
	clock.text = Utils.format_time(session.focus_seconds())
	var compare := UI.wrap_label(_compare_text(), "Bold")
	compare.add_theme_color_override("font_color", UI.AHEAD if _summary.beat_best else UI.MUTED)

	var details := UI.column([_split_table()], 12)
	if session.laps.size() > 1:
		details.add_child(UI.column([
			UI.label("How it went, start to finish", "Muted"),
			SegmentBar.timeline_of(task, session, 16)], 4))
	for item in _unlocked():
		details.add_child(item)

	var panel := UI.panel("SidePanel", UI.column([
		UI.row([UI.stretch_label(_headline(), "Title", 32), UI.stars(_summary.stars, 40)]),
		UI.row([clock, compare], 18),
		UI.scroll(details), _xp_panel(),
		UI.row([
			UI.expand(UI.button("Stats", "Button", "chart", main.show_stats.bind(task))),
			UI.expand(UI.button("Done", "PrimaryButton", "check", main.show_home)),
		]),
	], 14))
	add_child(panel)
	UI.dock_right(panel, PANEL_WIDTH)

	Sfx.play("finish")
	if session.is_complete():
		main.house.celebrate()
		add_child(Confetti.new())
	if _summary.level_after > _summary.level_before:
		main.house.show_decorations(_summary.level_after)
		get_tree().create_timer(1.0).timeout.connect(Sfx.play.bind("unlock"))


func _headline() -> String:
	if _summary.beat_best:
		return "New best run!"
	return "Quest complete!" if _summary.session.is_complete() else "Good effort!"


func _compare_text() -> String:
	var best: SessionRecord = _summary.previous_best
	if not _summary.session.is_complete():
		return "Saved. Tick off every part next time for more stars."
	if not best:
		return "Your first time! Now there's a run to beat."
	var difference: int = _summary.session.focus_seconds() - best.focus_seconds()
	if difference == 0:
		return "Exactly the same as your best. Wow!"
	var race: bool = _summary.task.goal_mode == TaskData.GoalMode.RACE
	return "%s %s than your best of %s" % [
		Utils.format_time(absi(difference)),
		("faster" if difference < 0 else "slower") if race
			else ("longer" if difference > 0 else "shorter"),
		Utils.format_time(best.focus_seconds())]


func _split_table() -> Control:
	var task: TaskData = _summary.task
	var session: SessionRecord = _summary.session
	var best: SessionRecord = _summary.previous_best
	var table := UI.column([], 6)
	for subtask in task.subtasks:
		var gold: bool = subtask.uid in _summary.golds
		var secs: int = session.splits[subtask.uid]
		var row := UI.row([
			UI.swatch(UI.series_color(subtask.color_idx)), UI.stretch_label(subtask.task_name, "Bold")])
		if gold:
			row.add_child(UI.picture(UI.icon("star"), 24, UI.GOLD))
			row.add_child(UI.label("Best ever", "Muted"))
		elif subtask.uid not in session.done:
			row.add_child(UI.label("Not finished", "Muted"))
		if best and subtask.uid in best.splits and subtask.uid in session.done:
			var difference: int = secs - best.splits[subtask.uid]
			var good := difference == 0 or Stats.is_better(task, difference, 0)
			row.add_child(UI.label(Utils.format_delta(difference), "Bold",
				UI.AHEAD if good else UI.BEHIND))
		row.add_child(_right(Utils.format_time(secs)))
		table.add_child(row)
	if session.break_seconds > 0:
		table.add_child(UI.row([UI.swatch(UI.BREAK), UI.stretch_label("Breaks"),
			_right(Utils.format_time(session.break_seconds))]))
	return UI.panel("SunkenPanel", table)


func _right(text: String) -> Label:
	var label := UI.label(text, "Bold")
	label.custom_minimum_size.x = 80
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return label


func _unlocked() -> Array[Control]:
	var out: Array[Control] = []
	for item: Dictionary in Rewards.DECORATIONS:
		if item.level > _summary.level_before and item.level <= _summary.level_after:
			var picture := UI.picture(House.tile_texture(item.tiles[0]), 48)
			picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			out.append(_prize(picture, "New in your house: %s" % item.name.to_lower(),
				"You reached level %d" % item.level))
	for badge: Dictionary in _summary.new_badges:
		out.append(_prize(UI.picture(UI.icon(badge.icon), 44, UI.GOLD),
			"Badge: %s" % badge.name, badge.text))
	return out


func _prize(picture: Control, title: String, text: String) -> Control:
	return UI.panel("CardPanel", UI.row([picture, UI.expand(UI.column([
		UI.stretch_label(title, "Bold"), UI.stretch_label(text, "Muted")], 0))], 16))


func _xp_panel() -> Control:
	var level: int = _summary.level_after
	var base := Rewards.xp_for_level(level)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.step = 0.1
	bar.custom_minimum_size.y = 20
	bar.max_value = Rewards.xp_for_level(level + 1) - base
	bar.value = maxi(_summary.xp_before - base, 0)
	create_tween().tween_property(bar, "value", float(_summary.xp_after - base), 1.2) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).set_delay(0.4)
	var level_text := "Level %d" % level
	if level > _summary.level_before:
		level_text = "Level up! You're level %d" % level
	return UI.column([
		UI.row([UI.stretch_label(level_text, "Bold"),
			UI.label("+%d XP" % _summary.session.xp, "Bold", UI.ACCENT)]),
		bar,
	], 6)
