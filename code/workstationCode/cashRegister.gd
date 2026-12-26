extends "res://code/workstationCode/workstation.gd"

@export var customer_turtle_scene: PackedScene = preload("res://scenes/floorItems/customerTurtle.tscn")

@export var timerLength: float = 10.0

var customer_timer: Timer
@onready var timer_label: Label = $timer_label


func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10 

	customer_timer = Timer.new()
	customer_timer.wait_time = timerLength
	customer_timer.one_shot = false
	customer_timer.autostart = false
	customer_timer.timeout.connect(spawnCustomerTurtle)
	add_child(customer_timer)

	timer_label.visible = false 

func _process(_delta: float) -> void:
	if not (unlocked and hasWorker):
		if not customer_timer.is_stopped():
			customer_timer.stop()
		customer_timer.wait_time = timerLength
		timer_label.visible = false
		return
	var target_wait: float = maxf(0.5, get_parent().upgrade4Multiplier)
	customer_timer.wait_time = target_wait
	if customer_timer.is_stopped() and hasWorker:
		# First wait is random so registers don't all send customers at once.
		customer_timer.start(customer_timer.wait_time * randf_range(0.3, 1.0))
	elif customer_timer.time_left > target_wait:
		customer_timer.start(target_wait)
	if GameManager.isYOnScreen(global_position.y):
		timer_label.visible = true
		timer_label.text = "%.1fs" % customer_timer.time_left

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
