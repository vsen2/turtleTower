extends "res://code/workstation.gd"

# TO DO
# MAKE A FLOOR
# MAKE FONT SIZE FOR CUSTOM SIZE DRAWINGS LARGER (GENERATOR X)
# MAKE BUTTON TO UPGRADEs
# MAKE WATER FOR WATERWHEEL

var generatorType: int = 1
var upgradeCost: int = 256
var wheelSpeed: float = 0.3
var smokeSpeed: int = 3
var turbineSpeed: int = 1
var waterSpeed: float = 0.3
var nuclearSpeed: int = 1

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
	refresh()
	
func refresh() -> void:
	self_modulate = Color.WHITE if unlocked else Color.GRAY

func _process(delta: float) -> void:
	if not available():
		return
	activateGenerator(delta)
	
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
	smoke.global_position = global_position + Vector2(69,60)
	smoke.scale = Vector2(0.05, 0.05)
	
	var tween: Tween = smoke.create_tween().set_parallel(true)
	tween.tween_property(smoke, "global_position:y", smoke.global_position.y - 50, 2)
	tween.tween_property(smoke, "modulate:a", 0.0, 2)
	tween.chain().tween_callback(smoke.queue_free)
	

func available() -> bool:
	return unlocked and hasWorker
	
func _onUpgradePressed() -> void:
	if GameManager.spendCoins(upgradeCost):
		generatorType += 1
