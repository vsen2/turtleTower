extends Node2D

var level: int = 1
# Called when the node enters the scene tree for the first time.

@onready var plant1: Sprite2D = $Plant1
@onready var plant2: Sprite2D = $Plant2
@onready var plant3: Sprite2D = $Plant3
@onready var plant4: Sprite2D = $Plant4
@onready var plant5: Sprite2D = $Plant5
@onready var flowers: Control = $Plant5/Flowers
@onready var flower1: Sprite2D = $Plant5/Flowers/Flower1
@onready var flower2: Sprite2D = $Plant5/Flowers/Flower2
@onready var flower3: Sprite2D = $Plant5/Flowers/Flower3
@onready var flower1aura: Sprite2D = $Plant5/Flowers/OrangeAura
@onready var flower2aura: Sprite2D = $Plant5/Flowers/GreenAura
@onready var flower3aura: Sprite2D = $Plant5/Flowers/PinkAura
@onready var seed: Sprite2D = get_node_or_null("Seed")

var flowerNumber: int
var timerLength: float = 120.0
var timeLeft: float = 120.0

@onready var timerLabel: Label = $growthTimer

var grow_tween: Tween
var last_level: int = -1
var growing: bool = true
var base_scales: Array[Vector2] = []
var base_positions: Array[Vector2] = []
var baseEarnings: int = 64

var fertilized: bool = false
var selling: bool = false
var planting: bool = false
var workerInRange: bool = false
var rareSeed: bool = true

func _ready() -> void:
	# Normalize every pot's plant scales to pot1's normal size so duplicated pots
	# can never start oversized or compound across growth cycles.
	base_scales = [Vector2.ONE, Vector2.ONE, Vector2.ONE, Vector2(1.074, 1.172), Vector2.ONE]
	plant1.scale = base_scales[0]
	plant2.scale = base_scales[1]
	plant3.scale = base_scales[2]
	plant4.scale = base_scales[3]
	plant5.scale = base_scales[4]
	base_positions = [plant1.position, plant2.position, plant3.position, plant4.position, plant5.position]
	flowerNumber = randi_range(1,3)
	if growing:
		timeLeft = timerLength * randf_range(0.3, 1.0)
	refreshVis()

func getGrowthSpeed() -> float:
	var lamp: float = maxf(float(get_parent().sunlampMulti), 0.1)
	var fert: float = (1.0 + float(get_parent().fertilizerSpeed) / 100.0) if fertilized else 1.0
	return lamp + fert - 1

func _onGrowthFinished() -> void:
	if grow_tween and grow_tween.is_valid():
		grow_tween.kill()
	level = 5
	last_level = 5
	plant5.scale = base_scales[4]
	plant5.position = base_positions[4]
	growing = false
	timerLabel.visible = false
	if get_parent().rareSeedChance > (randi_range(0,100)):
		#print(get_parent().rareSeedChance)
		rareSeed = true
	refreshVis()
 
# Called every frame. 'delta' is the elapsed time since the previous frame. 
func _process(delta: float) -> void:
	if not visible:
		timerLabel.visible = false
		return

	var worker: Node2D = get_parent().worker if "worker" in get_parent() else null
	var touching: bool = worker != null and absf(worker.global_position.x - global_position.x) < 50.0
	if touching and not workerInRange:
		onWorkerHit()
	workerInRange = touching

	if growing:
		var speed_mult: float = getGrowthSpeed()
		timeLeft = maxf(timeLeft - delta * speed_mult, 0.0)
		if GameManager.isYOnScreen(global_position.y):
			timerLabel.visible = true
			timerLabel.text = "%.1fs" % (timeLeft / speed_mult)

		if timeLeft <= 0.0:
			_onGrowthFinished()
			return

		# growing plants
		if timeLeft <= timerLength * 0.2:
			level = 4
		elif timeLeft <= timerLength * 0.4:
			level = 3
		elif timeLeft <= timerLength * 0.6:
			level = 2
		elif timeLeft <= timerLength * 0.8:
			level = 1
		else:
			level = 0

		if level != last_level:
			last_level = level
			refreshVis()
			if level >= 1 and level <= 4:
				var stage_time: float = (timerLength * 0.2) / speed_mult  # time per stage at current speed
				var sprites: Array[Sprite2D] = [plant1, plant2, plant3, plant4, plant5]
				animateStageGrow(sprites[level - 1], base_scales[level - 1], base_positions[level - 1], stage_time)
	else:
		timerLabel.visible = false
		
func animateStageGrow(plant_sprite: Sprite2D, normal_scale: Vector2, normal_pos: Vector2, stage_duration: float) -> void:
	if grow_tween and grow_tween.is_valid():
		grow_tween.kill()

	plant_sprite.scale = normal_scale  # start at normal size 
	plant_sprite.position = normal_pos 

	# Move up by half the height increase so the bottom stays anchored in the pot.
	var height_increase: float = 0.0
	if plant_sprite.texture:
		height_increase = plant_sprite.texture.get_height() * normal_scale.y * 0.3
	var target_y: float = normal_pos.y - height_increase * 0.5

	grow_tween = create_tween().set_parallel(true)
	grow_tween.tween_property(plant_sprite, "scale", normal_scale * 1.3, stage_duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	grow_tween.tween_property(plant_sprite, "position:y", target_y, stage_duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

# when the worker hits the pot (fires once each time the turtle walks into the pot)
func onWorkerHit() -> void:
	# fertilizing the plant
	if growing and not fertilized:
		fertilized = true
	# first hit after fully grown: sell the flower
	elif not growing and not selling:
		selling = true
		var floor_node = get_parent().get_parent() if get_parent() else null
		var floor_mult: float = floor_node.getEarningsMultiplier() if floor_node and floor_node.has_method("getEarningsMultiplier") else 1.0
		var earned: float = baseEarnings * floor_mult
		if rareSeed:
			earned *= 40
		GameManager.addCoins(earned)
		GameManager.spawnFloatingLabel(self, "+SOLD $%s" % GameManager.coinCount(earned), global_position + Vector2(0, -150), Color.WEB_GREEN, 25, "", true)
		level = 0
		refreshVis()
	# next hit after selling: plant a new seed
	elif not growing and selling and not planting:
		planting = true
		if seed:
			seed.visible = true
			seed.global_position.y = global_position.y - 100
			var tween := create_tween()
			tween.tween_property(seed, "position:y", seed.position.y + 600, 1.0)
			await get_tree().create_timer(1.0).timeout
			seed.visible = false
		fertilized = false
		last_level = -1
		flowerNumber = randi_range(1, 3)
		growing = true
		selling = false
		planting = false
		rareSeed = false
		timeLeft = timerLength
	

func refreshVis() -> void:
	plant1.visible = (level == 1)
	plant2.visible = (level == 2)
	plant3.visible = (level == 3)
	plant4.visible = (level == 4)
	plant5.visible = (level == 5)
	flowers.visible = (level == 5)
	flower1.visible = (flowerNumber == 1)
	flower2.visible = (flowerNumber == 2)
	flower3.visible = (flowerNumber == 3) 
	flower1aura.visible = (flowerNumber == 1 and rareSeed)
	flower2aura.visible = (flowerNumber == 2 and rareSeed)
	flower3aura.visible = (flowerNumber == 3 and rareSeed) 
	
