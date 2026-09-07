extends GridContainer

@export var y_ticks: int = 5

@onready var x_tick_container = $XTickHBoxContainer
@onready var y_tick_container = $YTickVBoxContainer
@onready var line_container = $Chart/LineContainer


class SubBar:
	var x_start: float
	var y_start: float
	var x_end: float
	var y_end: float
	var color: Color

class Bar:
	var values: Array[float]
	var colors: Array[Color]
	var x_start: float
	var x_end: float
	var y_end: float
	
	func make_subbars() -> Array[SubBar]:
		var out: Array[SubBar] = []
		var y_start: float = 0
		var tmp: SubBar
		
		for i in range(values.size()):
			tmp = SubBar.new()
			tmp.x_start = x_start
			tmp.x_end = x_end
			tmp.y_start = y_start
			tmp.y_end = values[i] + y_start
			tmp.color = colors[i]
			y_start = tmp.y_end
			y_end = y_start
			out.append(tmp)
		
		return out


class BarChart:
	var y_max: float = 0
	var bars: Array[Bar] = []
	
	func create(input: Dictionary) -> void:
		var values: Array = []
		var colors: Array = []
		
		var tmp = {}
		
		for k in input.keys():
			tmp[k] = []


var example_data = {
	"one": {
		"color": random_color(),
		"values": [5, 2, 3, 1, 4]
	},
	"two": {
		"color": random_color(),
		"values": [0, 0, 1, 3, 10]
	}
}


var test_data = [
	[5, 2, 3, 1, 4],
	[0, 0, 1, 3, 10]
]

func add_line_plot(data, y_max, x_scale, y_scale, color):
	#var line = Line2D.new()
	#line.width = 5.0
	#line.default_color = color
	#for i in range(data.size()):
		#line.add_point(Vector2(i*x_scale, y_max * y_scale))
		#line.add_point(Vector2(i*x_scale, (y_max - data[i])*y_scale))
		#line.add_point(Vector2((i+1)*x_scale, (y_max - data[i])*y_scale))
		#line.add_point(Vector2((i+1)*x_scale, y_max * y_scale))
		#
	#line_container.add_child(line)
	
	var plot = Polygon2D.new()
	plot.color = color
	var verticies: PackedVector2Array = []
	for i in range(data.size()):
		verticies.append(Vector2(i*x_scale, y_max * y_scale))
		verticies.append(Vector2(i*x_scale, (y_max - data[i])*y_scale))
		verticies.append(Vector2((i+1)*x_scale, (y_max - data[i])*y_scale))
		verticies.append(Vector2((i+1)*x_scale, y_max * y_scale))
	plot.polygon = verticies
	
	line_container.add_child(plot)

enum DIRECTION {Y_LABEL, X_LABEL}

func new_tick_label(text: String, direction: DIRECTION) -> Label:
	var label
	label = Label.new()
	label.text = text
	if direction == DIRECTION.Y_LABEL:
		label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	elif direction == DIRECTION.X_LABEL:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


func random_color() -> Color:
	var random_hue = randf()
	var saturation = 1.0
	var value = 1.0
	var alpha = 1.0
	return Color.from_hsv(random_hue, saturation, value, alpha)


func add_line_plots(data):
	var x_scale: float = line_container.size.x / (data[0].size())
	var y_max: float = 0
	
	for line in data:
		y_max = max(y_max, line.max())
		
	var y_min: float = y_max
	
	for line in data:
		y_min = min(y_min, line.min())
	
	var y_tick_count = data[0].size()
	for i in range(y_ticks):
		y_tick_container.add_child(new_tick_label(str(y_tick_count - i), DIRECTION.Y_LABEL))
	y_tick_container.add_child(new_tick_label("0", DIRECTION.Y_LABEL))

	x_tick_container.add_child(new_tick_label("0", DIRECTION.X_LABEL))
	for i in range(y_tick_count):
		x_tick_container.add_child(new_tick_label(str(i+1), DIRECTION.X_LABEL))
	
	await get_tree().process_frame
	var y_scale: float = line_container.size.y / y_max
	for line in data:
		add_line_plot(line, y_max, x_scale, y_scale, random_color())


func _ready() -> void:
	randomize()
	get_tree().root.connect("size_changed", _on_viewport_size_changed)
	await get_tree().process_frame
	add_line_plots(test_data)


func _on_viewport_size_changed():
	for child in line_container.get_children():
		child.queue_free()
	for child in x_tick_container.get_children():
		child.queue_free()
	for child in y_tick_container.get_children():
		child.queue_free()
	add_line_plots(test_data)
