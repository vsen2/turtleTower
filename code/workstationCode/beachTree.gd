extends "res://code/workstationCode/workstation.gd"

@export var timerLength: float = 2

var nodeReady: bool = true

enum Phase { WALK_TO_GARBAGE, PICKING_UP, CARRYING }
var phase := Phase.WALK_TO_GARBAGE

## How fast the turtle walks to the garbage (pixels per second).
@export var walkSpeed: float = 120.0
## How fast the turtle drags the garbage off screen (pixels per second).
@export var carrySpeed: float = 60.0
## How long the turtle stops to pick up the garbage (seconds).
@export var pickupTime: float = 1.0

var pickupTimer: float = 0.0
var amountEarned

@onready var allGarbage: Array[Node2D] = [$garbagePile/BeachGarbage1, $garbagePile/BeachGarbage2, $garbagePile/BeachGarbage3, $garbagePile/BeachGarbage4, 
$garbagePile/BeachGarbage5, $garbagePile/BeachGarbage6, $garbagePile/BeachGarbage7, $garbagePile/BeachGarbage8, 
$garbagePile/BeachGarbage9, $garbagePile/BeachGarbage10, $garbagePile/BeachGarbage11, $garbagePile/BeachGarbage12]

@onready var coinsInGarbage: Array[Node2D] = [$garbagePile/Coins/Coin1, $garbagePile/Coins/Coin2, $garbagePile/Coins/Coin3, $garbagePile/Coins/Coin4, 
$garbagePile/Coins/Coin5, $garbagePile/Coins/Coin6, $garbagePile/Coins/Coin7, $garbagePile/Coins/Coin8, $garbagePile/Coins/Coin9, $garbagePile/Coins/Coin10, $garbagePile/Coins/Coin11, $garbagePile/Coins/Coin12]

@export var garbageTextures: Array[Texture2D] = [
	preload("res://assets/beach/beach-trash2.png"),
	preload("res://assets/beach/beach-trash3.png"),
	preload("res://assets/beach/beach-trash4.png"),
	preload("res://assets/beach/beach-trash5.png")]

@onready var centerGarbage: Control = $garbagePile


func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10
	# Garbage pile draws at 9 (10 - 1), so the worker goes on top of it.
	workerZIndex = z_index + 4
	for i in mini(get_parent().upgrade2Multiplier + 1, allGarbage.size()):
		allGarbage[i].texture = garbageTextures[randi_range(0, 3)]
	refresh()

func refresh() -> void:
	if not is_node_ready():
		return  # _ready() calls this once the child nodes exist
	if unlocked:
		self_modulate = Color.WHITE
	else:
		self_modulate = Color.GRAY

func _process(delta: float) -> void:
	if unlocked and hasWorker and nodeReady and worker:
		_cleanBeach(delta)

func _cleanBeach(delta: float) -> void:
	if not worker.sprite.is_playing():
		worker.sprite.play("default")
	for i in mini(get_parent().upgrade5Multiplier + 1, allGarbage.size()):
		allGarbage[i].visible = true
	
	worker.rotation_degrees = -5

	match phase:
		Phase.WALK_TO_GARBAGE:
			# Walk left until the turtle reaches the garbage. The garbage stays still.
			worker.global_position.x -= walkSpeed * delta * get_parent().upgrade1Multiplier
			if worker.global_position.x <= centerGarbage.global_position.x + 130:
				worker.global_position.x = centerGarbage.global_position.x + 130
				pickupTimer = pickupTime
				phase = Phase.PICKING_UP

		Phase.PICKING_UP:
			# Stop for a moment to pick it up.
			pickupTimer -= delta
			if pickupTimer <= 0.0:
				phase = Phase.CARRYING

		Phase.CARRYING:
			# Turtle and garbage move off screen together.
			worker.global_position.x -= carrySpeed * delta * get_parent().upgrade3Multiplier
			centerGarbage.global_position.x -= carrySpeed * delta * get_parent().upgrade3Multiplier
			if worker.global_position.x < -100:
				# Start again: turtle back at its spot, new garbage on the beach.
				worker.global_position = global_position + get_parent().worker_offset
				centerGarbage.global_position.x = randf_range(200, 600)
				phase = Phase.WALK_TO_GARBAGE
				amountEarned = 2 * get_parent().upgrade2Multiplier * get_parent().upgrade4Multiplier/8 * (get_parent().upgrade5Multiplier+1) * get_parent().getEarningsMultiplier()
				GameManager.addCoins(amountEarned)
				GameManager.spawnFloatingLabel(self, "+$%s" % GameManager.coinCount(amountEarned), global_position+ Vector2(-520,-30), Color.BLACK, 25)
				if get_parent().upgrade4Multiplier > 0:
					GameManager.spawnFloatingLabel(self, "+$%d from extra coins!" % int(get_parent().upgrade4Multiplier*get_parent().upgrade2Multiplier), global_position+ Vector2(-520,0), Color.GOLDENROD, 25)
				for i in mini(get_parent().upgrade2Multiplier, allGarbage.size()):
					allGarbage[randi_range(0, mini(get_parent().upgrade5Multiplier + 1, allGarbage.size() - 1))].texture = garbageTextures.pick_random()
				for i in mini(get_parent().upgrade4Multiplier, coinsInGarbage.size()):
					coinsInGarbage[i].visible = true





### hello coding asfjsdfsdfsdf beach garbage what even is garbage code code cod ecoe doeodoed oedooonotes appa skdljasdljk;sljfksjdfkjsdhhhcide cied ciedd assdjkaskldjenadnsjsdjdjdncjdjediedejdiejn
