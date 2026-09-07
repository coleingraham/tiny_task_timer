extends GridContainer

@onready var x_tick_container = $XTickHBoxContainer
@onready var y_tick_container = $YTickVBoxContainer
@onready var bar_container = $Chart/BarContainer

var y_ticks = 5

var test_data = [
	#[5, 2, 3, 1, 4],
	[0, 0, 1, 3, 10]
]


func add_bar_plot(data, y_max, x_scale, y_scale, color):
	var bar: ProgressBar
	for i in range(data.size()):
		bar = ProgressBar.new()
		bar.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		#bar.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(25, 0)
		bar.value = data[i] / y_max * 100.
		bar_container.add_child(bar)
		#line.add_point(Vector2(i*x_scale, (y_max - data[i])*y_scale))


func add_bar_plots(data):
	var x_scale: float = bar_container.size.x / (data[0].size()-1)
	var y_max: float = 0
	
	for line in data:
		y_max = max(y_max, line.max())
		
	var y_min: float = y_max
	
	for line in data:
		y_min = min(y_min, line.min())
	
	var y_label
	y_label = Label.new()
	y_label.text = "0"
	y_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	y_tick_container.add_child(y_label)
	for i in range(y_ticks):
		y_label = Label.new()
		y_label.text = str(i+1)
		y_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		y_tick_container.add_child(y_label)
	
	var x_label
	x_label = Label.new()
	x_label.text = "0"
	x_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x_tick_container.add_child(x_label)
	for i in range(data[0].size()):
		x_label = Label.new()
		x_label.text = str(i+1)
		x_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		x_tick_container.add_child(x_label)
	
	await get_tree().process_frame
	var y_scale: float = bar_container.size.y / y_max
	for line in data:
		add_bar_plot(line, y_max, x_scale, y_scale, Color.WHITE)


func _ready() -> void:
	get_tree().root.connect("size_changed", _on_viewport_size_changed)
	await get_tree().process_frame
	add_bar_plots(test_data)


func _on_viewport_size_changed():
	for child in bar_container.get_children():
		child.queue_free()
	for child in x_tick_container.get_children():
		child.queue_free()
	for child in y_tick_container.get_children():
		child.queue_free()
	add_bar_plots(test_data)
