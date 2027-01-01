extends Screen
class_name BadgesScreen
## Badges on the left, things to unlock for the house on the right.


func _ready() -> void:
	var body := build_page("Badges and rewards")
	var progress := Rewards.badge_progress(main.user, Utils.today())
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	for badge: Dictionary in Rewards.BADGES:
		grid.add_child(_badge_card(badge, progress[badge.stat]))

	var level := Rewards.level_for_xp(main.user.xp)
	var house := UI.column([UI.stretch_label("For your house", "Bold", 24)], 8)
	for item: Dictionary in Rewards.DECORATIONS:
		house.add_child(_decoration_row(item, level >= item.level))

	var left := UI.scroll(grid)
	left.size_flags_stretch_ratio = 2.4
	var columns := UI.row([left, UI.scroll(house)], 20)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(columns)


func _badge_card(badge: Dictionary, amount: float) -> Control:
	var earned: bool = badge.id in main.user.badges
	var title := UI.stretch_label(badge.name, "Bold", 20)
	var column := UI.column([
		UI.row([UI.picture(UI.icon(badge.icon), 40, UI.GOLD if earned else UI.EMPTY), title]),
		UI.stretch_label(badge.text, "Muted", 17),
	], 6)
	if earned:
		column.add_child(UI.label("Earned %s" % Utils.format_day(
			Utils.local_day(main.user.badges[badge.id])), "Muted", UI.AHEAD, 17))
	else:
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.step = 0.01
		bar.max_value = badge.goal
		bar.value = amount
		bar.custom_minimum_size = Vector2(0, 12)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		column.add_child(UI.row([bar, UI.label("%d of %d" % [int(amount), badge.goal], "Muted", UI.MUTED, 17)], 8))
	return UI.expand(UI.panel("CardPanel", column))


func _decoration_row(item: Dictionary, unlocked: bool) -> Control:
	var picture := UI.picture(House.tile_texture(item.tiles[0]), 40)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not unlocked:
		picture = UI.picture(UI.icon("lock"), 32, UI.EMPTY)
		picture.custom_minimum_size.x = 40
	return UI.panel("SunkenPanel", UI.row([picture, UI.column([
		UI.label(item.name, "Bold", UI.INK, 20),
		UI.label("In your house" if unlocked else "Reach level %d" % item.level, "Muted", UI.MUTED, 17),
	], 0)]))
