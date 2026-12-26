extends "res://code/workstationCode/workstation.gd"

var generatorType: int = 1
var generatorLevel: int = 0
var upgradeCost: float = 4.0
var wheelSpeed: float = 0.3
var smokeSpeed: int = 3
var turbineSpeed: int = 1
var waterSpeed: float = 0.3
var nuclearSpeed: int = 1
var powerOutput: float = 0
var on: bool = true

@export var difficultyMultiplier = 1 # increases for each generator to make it more expensive

@export var upgradeBaseCost = 2

@onready var onOffButton = $onOffButton
@export var on1: Texture2D = preload("res://assets/powerPlant/powerPlant-buttonOn.png")
@export var on2: Texture2D = preload("res://assets/powerPlant/powerPlant-buttonOnHover.png")
@export var off1: Texture2D = preload("res://assets/powerPlant/powerPlant-buttonOff.png")
@export var off2: Texture2D = preload("res://assets/powerPlant/powerPlant-buttonOffHover.png")
var onPowerMulti: int = 1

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
@export var smokeTexture: Texture2D = preload("res://assets/powerPlant/powerPlant-furnaceClouds.png")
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
	# Put the on/off button on top of the generator pictures, so they can't block clicks on it.
	onOffButton.move_to_front()
	setOn(on)
	refresh()
	
	
func refresh() -> void:
	self_modulate = Color.WHITE if unlocked else Color.GRAY
	if is_node_ready():
		_updateLabels()  # show the labels as soon as this generator is unlocked

func _process(delta: float) -> void:
	if not available() or not GameManager.isYOnScreen(global_position.y):
		return
	activateGenerator(delta)

func _updateLabels() -> void:
	generatorType = (generatorLevel/5)+1
	powerOutput = roundi(2**(generatorLevel/2.0)*onPowerMulti)
	upgradeCost = upgradeBaseCost**generatorLevel * difficultyMultiplier * get_parent().getFloorMultiplier()
	# Only show the labels and button on generators that are unlocked.
	upgradeButton.visible = unlocked
	operatorLabel.visible = unlocked
	levelLabel.visible = unlocked
	wattLabel.visible = unlocked
	costLabel.visible = unlocked
	onOffButton.visible = unlocked
	levelLabel.text = ("Level: " + str(generatorLevel))
	wattLabel.text = (GameManager.coinCount(powerOutput) + "W")
	costLabel.text = ("cost: " + GameManager.coinCount(upgradeCost) + ' coins')
	if get_parent() and get_parent().has_method("updateTotalPower"):
		get_parent().updateTotalPower()
	
	
func activateGenerator(delta: float) -> void:
	if on: 
		onPowerMulti = 1
	else:
		onPowerMulti = 0
	if generatorType == 1: # hamster wheel
		hamsterWheel.visible = true
		if on: 
			hamster.play("default")
			wheel.rotation_degrees += -wheelSpeed
	elif generatorType == 2: # furnace
		furnace.visible = true
		hamsterWheel.visible = false
		$furnace/fire.visible = on
		if on: 
			smokeTimer -= delta
			if smokeTimer <= 0.0:
				smokeTimer = smokeSpeed
				spawnSmoke(delta)
	elif generatorType == 3: # wind turbine
		furnace.visible = false
		windTurbine.visible = true
		if on: 
			blade.rotation_degrees += turbineSpeed
	elif generatorType == 4: # water wheel
		windTurbine.visible = false
		waterWheel.visible = true
		waterWheelWater.visible = on
		if on: 
			waterWheelWater.play("default")
			waterWheelWheel.rotation_degrees += waterSpeed
	elif generatorType == 5: # portable generator
		portableGenerator.visible = true
		waterWheel.visible = false
		energy.visible = on
		if on:
			energy.play("default")
	elif generatorType == 6: # portable generator
		nuclearGenerator.visible = true
		portableGenerator.visible  = false
		nuclearEnergy.visible = on
		if on:
			nuclearEnergy.rotation_degrees += nuclearSpeed
		
func spawnSmoke(delta: float) -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam != null and absf(global_position.y - cam.get_screen_center_position().y) > 900.0:
		return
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
	### 

func available() -> bool:
	return unlocked and hasWorker
	
func _onUpgradePressed() -> void:
	if unlocked and hasWorker:
		if GameManager.spendCoins(upgradeCost):
			generatorLevel += 1
			_updateLabels()
			
func _on_on_off_button_pressed() -> void:
	setOn(not on)

## Turns the generator on or off and makes the button picture match.
## Also used when loading a save.
func setOn(value: bool) -> void:
	on = value
	onPowerMulti = 1 if on else 0
	if on:
		onOffButton.texture_normal = on1
		onOffButton.texture_hover = on2
	else:
		onOffButton.texture_normal = off1
		onOffButton.texture_hover = off2
	if is_node_ready():
		_updateLabels()
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
