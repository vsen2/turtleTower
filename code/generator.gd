extends "res://code/workstation.gd"

var generatorType: int = 1
var generatorLevel: int = 0
var upgradeCost: int = 4
var wheelSpeed: float = 0.3
var smokeSpeed: int = 3
var turbineSpeed: int = 1
var waterSpeed: float = 0.3
var nuclearSpeed: int = 1
var powerOutput: float = 0

@export var difficultyMultiplier = 1 # increases for each generator to make it more expensive

@export var upgradeBaseCost = 2

@onready var levelLabel = $levelLabel
@onready var wattLabel = $wattLabel
@onready var costLabel = $cost
@onready var operatorLabel = $temporary
@onready var upgradeButton = $upgradeButton2

# Hamster wheel items 
@onready var hamsterWheel: Control = $hamsterWheel
@onready var wheel: = $hamsterWheel/hamsterWheel
@onready var hamster = $hamsterWheel/hamster

# furnace items 
@onready var furnace = $furnace
@export var smokeTexture: Texture2D = preload("res://assets/powerPlant-furnaceClouds.png")
var smokeTimer: float = 0.0

# wind turbine items
@onready var windTurbine = $windTurbine
@onready var blade = $windTurbine/blade

# water wheel items 
@onready var waterWheel: Control = $waterWheel
@onready var waterWheelWheel: Sprite2D = $waterWheel/wheel
@onready var waterWheelWater: AnimatedSprite2D = $waterWheel/water

# portable generator items
@onready var portableGenerator: Control = $portableGenerator
@onready var energy: AnimatedSprite2D = $portableGenerator/energy

# nuclear generator items
@onready var nuclearGenerator: Control = $nuclearGenerator
@onready var nuclearEnergy: Sprite2D = $nuclearGenerator/PowerPlantNuclearEnergy

func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10
	upgradeButton.pressed.connect(_onUpgradePressed)
	refresh()
	
	
func refresh() -> void:
	self_modulate = Color.WHITE if unlocked else Color.GRAY
	if is_node_ready():
		_updateLabels()  # show the labels as soon as this generator is unlocked

func _process(delta: float) -> void:
	if not available():
		return
	if unlocked:
		_updateLabels()
	activateGenerator(delta)

func _updateLabels() -> void:
	generatorType = (generatorLevel/5)+1
	powerOutput = roundi(2**(generatorLevel/2.0))
	upgradeCost = upgradeBaseCost**generatorLevel*difficultyMultiplier
	# Only show the labels and button on generators that are unlocked.
	upgradeButton.visible = unlocked
	operatorLabel.visible = unlocked
	levelLabel.visible = unlocked
	wattLabel.visible = unlocked
	costLabel.visible = unlocked
	levelLabel.text = ("Level: " + str(generatorLevel))
	wattLabel.text = (GameManager.coinCount(powerOutput) + "W")
	costLabel.text = ("cost: " + GameManager.coinCount(upgradeCost) + ' coins')
	
	
func activateGenerator(delta: float) -> void:
	if generatorType == 1: # hamster wheel
		hamsterWheel.visible = true
		hamster.play("default")
		wheel.rotation_degrees += -wheelSpeed
	elif generatorType == 2: # furnace
		furnace.visible = true
		hamsterWheel.visible = false
		smokeTimer -= delta
		if smokeTimer <= 0.0:
			smokeTimer = smokeSpeed
			spawnSmoke(delta)
	elif generatorType == 3: # wind turbine
		furnace.visible = false
		windTurbine.visible = true
		blade.rotation_degrees += turbineSpeed
	elif generatorType == 4: # water wheel
		windTurbine.visible = false
		waterWheel.visible = true
		waterWheelWater.play("defualt")
		waterWheelWheel.rotation_degrees += waterSpeed
	elif generatorType == 5: # portable generator
		portableGenerator.visible = true
		waterWheel.visible = false
		energy.play("default")
	elif generatorType == 6: # portable generator
		nuclearGenerator.visible = true
		portableGenerator.visible  = false
		nuclearEnergy.rotation_degrees += nuclearSpeed
		
func spawnSmoke(delta: float) -> void:
	var smoke: Sprite2D = Sprite2D.new()
	smoke.texture = smokeTexture
	smoke.top_level = true
	smoke.z_index = 30
	add_child(smoke)
	smoke.global_position = global_position + Vector2(90,40)
	smoke.scale = Vector2(0.05, 0.05)
	
	var tween: Tween = smoke.create_tween().set_parallel(true)
	tween.tween_property(smoke, "global_position:y", smoke.global_position.y - 50, 2)
	tween.tween_property(smoke, "modulate:a", 0.0, 2)
	tween.chain().tween_callback(smoke.queue_free)
	### code code code code cod e ocde oadsasd

func available() -> bool:
	return unlocked and hasWorker
	
func _onUpgradePressed() -> void:
	if unlocked and hasWorker:
		if GameManager.spendCoins(upgradeCost):
			generatorLevel += 1
			_updateLabels()
			
			
