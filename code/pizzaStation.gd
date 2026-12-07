extends "res://code/workstation.gd"

@export var pizza: PackedScene = preload("res://scenes/pizza.tscn")
@export var waitTime: float = 5

var pizza_timer: Timer
var timer_label: Label

@onready var belt: AnimatedSprite2D = $conveyorBelt
@onready var chute: AnimatedSprite2D = $chute

func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10

	pizza_timer = Timer.new()
	pizza_timer.wait_time = waitTime
	pizza_timer.one_shot = false
	pizza_timer.autostart = false 
	pizza_timer.timeout.connect(spawnPizza)
	add_child(pizza_timer)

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
	
	belt.play("default")

func _process(_delta: float) -> void:
	if not (unlocked and hasWorker):
		pizza_timer.wait_time = waitTime
		return
	var timer_mult: float = 1.0
	pizza_timer.wait_time = waitTime ## / (get_parent().upgrade4Multiplier + 1)
	timer_label.z_index = 15
	timer_label.top_level = true
	timer_label.visible = true
	timer_label.text = "%.1fs" % pizza_timer.time_left
	timer_label.add_theme_font_size_override("font_size", 25) 
	timer_label.global_position = global_position + Vector2(340, -140)
	if pizza_timer.is_stopped() and hasWorker:
		# First wait is random so registers don't all send pizzas at once.
		pizza_timer.start(pizza_timer.wait_time * randf_range(0.3, 1.0))

func spawnPizza() -> void:
	if not pizza:
		return
	
	for i in 3: # SAVE FoR LATTER get_parent().upgrade5Multiplier:
		chute.play("default")
		await get_tree().create_timer(0.6).timeout 
		
		var new_pizza: Node2D = pizza.instantiate()
		# new_pizza.feedWorkersMultiplier = get_parent().upgrade2Multiplier s 
		# new_pizza.fruitMultiplier = get_parent().upgrade3Multiplier
		# new_pizza.appleMultiplier = get_parent().upgrade5Multipliercode code cpde
		
		get_parent().add_child(new_pizza)
		new_pizza.global_position = Vector2(global_position.x + 320, global_position.y - 120)
		await get_tree().create_timer(0.4).timeout 
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
