extends "res://code/workstationCode/workstation.gd"

@export var customer_turtle_scene: PackedScene = preload("res://scenes/floorItems/customerTurtle.tscn")

@export var wait_time: float = 10.0

var customer_timer: Timer
var timer_label: Label


func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10

	customer_timer = Timer.new()
	customer_timer.wait_time = wait_time
	customer_timer.one_shot = false
	customer_timer.autostart = false
	customer_timer.timeout.connect(spawnCustomerTurtle)
	add_child(customer_timer)

	timer_label = Label.new()
	timer_label.text = ""
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	timer_label.size = Vector2(120, 24)
	timer_label.position = Vector2(-40, -45)
	timer_label.add_theme_color_override("font_color", Color.BLACK)
	timer_label.add_theme_constant_override("outline_size", 4)
	timer_label.visible = false
	add_child(timer_label)

func _process(_delta: float) -> void:
	if not (unlocked and hasWorker):
		customer_timer.wait_time = wait_time
		return
	var timer_mult: float = 1.0
	customer_timer.wait_time = wait_time / (get_parent().upgrade4Multiplier + 1)
	timer_label.z_index = 13
	timer_label.top_level = true
	timer_label.visible = true
	timer_label.text = "%.1fs" % customer_timer.time_left
	timer_label.add_theme_font_size_override("font_size", 25)
	timer_label.global_position = global_position + Vector2(230, -166)
	if customer_timer.is_stopped() and hasWorker:
		# First wait is random so registers don't all send customers at once.
		customer_timer.start(customer_timer.wait_time * randf_range(0.3, 1.0))

func spawnCustomerTurtle() -> void:
	if not customer_turtle_scene:
		return
	var customer: Node2D = customer_turtle_scene.instantiate()
	customer.speedMultiplier = get_parent().upgrade1Multiplier
	customer.feedWorkersMultiplier = get_parent().upgrade2Multiplier
	customer.fruitMultiplier = get_parent().upgrade3Multiplier
	customer.appleMultiplier = get_parent().upgrade5Multiplier
	get_parent().add_child(customer)
	customer.global_position = Vector2(get_viewport_rect().size.x, global_position.y)
