extends "res://code/workstationCode/workstation.gd"

@export var cart: PackedScene = preload("res://scenes/floorItems/cart.tscn")
@export var cartSpacing: float = 125.0

@onready var pickaxe: AnimatedSprite2D = $pickaxe
@onready var rock: AnimatedSprite2D = $rock

var activeCarts: int = 0
var cartDelay: float = randf_range(0.0, 1.5)  # random pause before the next cart, so tracks don't sync up

func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10

func _process(delta: float) -> void:
	pickaxe.speed_scale = get_parent().upgrade2Multiplier
	if hasWorker:
		pickaxe.visible = true
		if not pickaxe.is_playing():
			pickaxe.play("DEFAULT")
			rock.play("mining")
			# Start partway through the animation so pickaxes swing at different times.
			randomizeFrame(pickaxe)
			randomizeFrame(rock)
	else:
		pickaxe.pause()
		pickaxe.visible = false
		rock.pause()
	if not hasWorker:
		return
	if activeCarts > 0:
		cartDelay = randf_range(0.0, 1.5)
		return
	cartDelay -= delta
	if cartDelay <= 0.0:
		spawnCartTrain()

func randomizeFrame(anim: AnimatedSprite2D) -> void:
	var count: int = anim.sprite_frames.get_frame_count(anim.animation)
	if count > 1:
		anim.set_frame_and_progress(randi_range(0, count - 1), randf())
			
func spawnCartTrain() -> void:
	if not cart:
		return
	var count: int = maxi(1, int(get_parent().upgrade5Multiplier))
	var spawn_x: float = get_viewport_rect().size.x
	var spawn_y: float = global_position.y + 15
	for i in count:
		var offset: float = i * cartSpacing
		var newCart: Node2D = cart.instantiate()
		newCart.speedMultiplier = get_parent().upgrade1Multiplier
		newCart.gemMultiplier = get_parent().upgrade3Multiplier
		newCart.jackpotMultiplier = get_parent().upgrade4Multiplier
		newCart.cartMultiplier = count
		newCart.trainOffset = offset
		newCart.isLeadCart = (i == 0)
		newCart.z_index = 20
		newCart.top_level = true
		newCart.scale = Vector2(0.4, 0.4)
		newCart.global_position = Vector2(spawn_x + offset, spawn_y)
		add_child(newCart)
