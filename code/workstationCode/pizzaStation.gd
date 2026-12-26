extends "res://code/workstationCode/workstation.gd"

@export var pizza: PackedScene = preload("res://scenes/floorItems/pizza.tscn")
@export var timerLength: float = 5

var pizza_timer: Timer
var timer_label: Label
var is_spawning: bool = false
var hasSmoke: bool = false

@onready var belt: AnimatedSprite2D = $conveyorBelt
@onready var chute: AnimatedSprite2D = $chute
@export var smokeTexture: Texture2D = preload("res://assets/powerPlant/powerPlant-furnaceClouds.png") 

# pizza kitchen
# makes pizzas based off the timer
# here doesnt actually effect the pizzas 
# pizzas move from their own code and slowly add toppings from their own code and self delete once they get too far

func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10
	pizza_timer = Timer.new()
	pizza_timer.wait_time = timerLength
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
	timer_label.add_theme_font_size_override("font_size", 25)
	timer_label.z_index = 15
	timer_label.top_level = true
	timer_label.visible = false
	add_child(timer_label)
	
	

func _process(_delta: float) -> void:
	# chekcs if its unlocked and has a worker if not then turns off the timer to spawn in pizzas
	if not (unlocked and hasWorker):
		if not pizza_timer.is_stopped():
			pizza_timer.stop()
		pizza_timer.wait_time = timerLength
		timer_label.visible = false
		return
		
	# makes sure not to keep turning the belt animation on
	if not belt.is_playing():
		belt.play("default")
	var target_wait: float = maxf(0.5, timerLength / maxf(get_parent().upgrade1Multiplier, 0.1))
	pizza_timer.wait_time = target_wait
	if pizza_timer.is_stopped() and hasWorker:
		# First wait is random so registers don't all send pizzas at once.
		pizza_timer.start(pizza_timer.wait_time * randf_range(0.3, 1.0))
	elif pizza_timer.time_left > target_wait:
		pizza_timer.start(target_wait)
	if GameManager.isYOnScreen(global_position.y):
		timer_label.visible = true
		timer_label.text = "%.1fs" % pizza_timer.time_left
		timer_label.global_position = global_position + Vector2(200, -140)
		
	if not hasSmoke:
		spawnSmoke(_delta)
		hasSmoke = true
	
		
func spawnSmoke(delta: float) -> void:
	await get_tree().create_timer(randi_range(0,2)).timeout
	var smoke: Sprite2D = Sprite2D.new()
	smoke.texture = smokeTexture
	smoke.top_level = true
	smoke.z_index = 30
	add_child(smoke)
	smoke.global_position = global_position + Vector2(-150,-100)
	#print(smoke.global_position)
	smoke.scale = Vector2(0.05, 0.05)
	
	var tween: Tween = smoke.create_tween().set_parallel(true)
	tween.tween_property(smoke, "global_position:y", smoke.global_position.y - 50, 2)
	tween.tween_property(smoke, "modulate:a", 0.0, 2)
	hasSmoke = false
	tween.chain().tween_callback(smoke.queue_free)
	
	### 

func getDropperBottomY() -> float:
	# The chute sprite's visible mouth sits right at its vertical center in the PNG,
	# so chute.global_position.y is the exact bottom opening of the dropper.
	return chute.global_position.y

func spawnPizza() -> void:
	if not pizza or is_spawning:
		return
	is_spawning = true

	var count: int = maxi(1, int(get_parent().upgrade5Multiplier))
	var current_wait: float = maxf(0.5, timerLength / maxf(get_parent().upgrade1Multiplier, 0.1))
	var drop_duration: float = maxf(0.15, (current_wait - 0.1) / float(count))
	var base_fps: float = chute.sprite_frames.get_animation_speed("default")
	var frame_count: int = chute.sprite_frames.get_frame_count("default")
	var base_duration: float = float(frame_count) / maxf(base_fps, 0.01)
	chute.speed_scale = base_duration / drop_duration
 
	var drop_frame: int = frame_count / 2  # middle frame where the dropper opens widest then it opens aniotehr tab or something all my hours are cooked... 
	for i in count:
		chute.frame = 0
		chute.play("default")
		while chute.is_playing() and chute.frame < drop_frame:
			await chute.frame_changed

		var new_pizza: Node2D = pizza.instantiate()
		new_pizza.beltSpeedMulti = get_parent().upgrade1Multiplier
		new_pizza.toppingsAmount = get_parent().upgrade2Multiplier
		new_pizza.ingredientQuality = get_parent().upgrade3Multiplier
		new_pizza.tips = get_parent().upgrade4Multiplier
		new_pizza.pizzaAmount = get_parent().upgrade5Multiplier
		new_pizza.top_level = true
		add_child(new_pizza)
		new_pizza.global_position = Vector2(global_position.x + 320.0, getDropperBottomY())
		new_pizza.beltY = global_position.y + 16.0

		if chute.is_playing():
			await chute.animation_finished

	is_spawning = false
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
