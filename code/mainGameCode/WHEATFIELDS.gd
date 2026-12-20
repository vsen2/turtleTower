extends "res://code/floorCode/floor.gd"

@onready var wheatUI: Control = $wheatUI

@onready var upgrade1: TextureButton = $wheatUI/upgrade1 # FASTER SCYTHE SWING
@onready var upgrade2: TextureButton = $wheatUI/upgrade2 # FANCY WHEAT EFFECTS PRICE
@onready var upgrade3: TextureButton = $wheatUI/upgrade3 # MACHINE SPEED EFFECTS GEAR ROTATION
@onready var upgrade4: TextureButton = $wheatUI/upgrade4 # WHEAT NUTRIENTS EFFECTS PRICE
@onready var upgrade5: TextureButton = $wheatUI/upgrade5 # MORE WHEAT DOUBLE UP

@onready var upgrade1CostLabel: Label = $wheatUI/upgrade1Cost
@onready var upgrade2CostLabel: Label = $wheatUI/upgrade2Cost
@onready var upgrade3CostLabel: Label = $wheatUI/upgrade3Cost
@onready var upgrade4CostLabel: Label = $wheatUI/upgrade4Cost
@onready var upgrade5CostLabel: Label = $wheatUI/upgrade5Cost

@onready var upgrade1ValueLabel: Label = $wheatUI/upgrade1Value
@onready var upgrade2ValueLabel: Label = $wheatUI/upgrade2Value
@onready var upgrade3ValueLabel: Label = $wheatUI/upgrade3Value
@onready var upgrade4ValueLabel: Label = $wheatUI/upgrade4Value
@onready var upgrade5ValueLabel: Label = $wheatUI/upgrade5Value

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

var wheatCurrentlyProccessing = 0  # wheat waiting to go into the machine

## Seconds between each wheat dropping into the machine (stops them clumping into a blob). 
@export var dropGap: float = 0.35
var dropTimer := 0.0

@export var upgrade1Multiplier: float = 1
@export var upgrade2Multiplier: float = 1
@export var upgrade3Multiplier: float = 1.0
@export var upgrade4Multiplier: float = 1.0
@export var upgrade5Multiplier: int = 0

@export var codeCooldown: float = 10
@export var amountEarned: int = 0

@onready var gear1: Sprite2D = $WheatfieldsGear
@onready var gear2: Sprite2D = $WheatfieldsGear2
@onready var dropper: Sprite2D = $WheatfieldsDropper
@export var wheatTexture: Texture2D = preload("res://assets/wheatfields/wheatfields-wheat.png")
@export var flourTexture: Texture2D = preload("res://assets/wheatfields/wheatfields-flour.png")

var max: String = ""

func _ready() -> void:
	super()
	floorType = "workFloor"
	turtleType = "basic"
	updateLabels()
	
func _process(delta: float) -> void:
	gear1.rotation_degrees += upgrade3Multiplier/3
	gear2.rotation_degrees += upgrade3Multiplier/3
	# Send one waiting wheat into the machine every dropGap seconds.
	dropTimer -= delta
	if wheatCurrentlyProccessing > 0 and dropTimer <= 0.0:
		wheatCurrentlyProccessing -= 1
		dropTimer = dropGap
		spawnProcessedWheat()
		
		

func updateLabels() -> void:
	upgrade1CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade1Cost))
	upgrade2CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade2Cost))
	upgrade3CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade3Cost))
	upgrade4CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade4Cost))
	upgrade5CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade5Cost))
	upgrade1ValueLabel.text = "current power: %.2f" % upgrade1Multiplier
	upgrade2ValueLabel.text = "current multiplier: %.2fx" % upgrade2Multiplier
	upgrade3ValueLabel.text = "current multiplier: %.2fx" % upgrade3Multiplier
	upgrade4ValueLabel.text = "current multiplier: %.2fx" % upgrade4Multiplier
	if upgrade5Multiplier == 6:
		max = "(max)"
	upgrade5ValueLabel.text = "current multiplier: %dx %s" % [upgrade5Multiplier, max]
	amountEarned = 4 * upgrade2Multiplier * upgrade4Multiplier * (upgrade5Multiplier+1)
	
func spawnProcessedWheat() -> void:
	var wheat := Sprite2D.new()
	wheat.texture = wheatTexture
	wheat.scale = Vector2(0.07, 0.07)
	wheat.position = dropper.position + Vector2(0, 0)
	wheat.z_index = 20
	add_child(wheat)	

	# fall into the wheatmachine
	var dropIn := create_tween()
	dropIn.tween_property(wheat, "position", dropper.position + Vector2(0,60), 0.6)
	await dropIn.finished
	wheat.visible = false
	
	var processingTime = 2/upgrade3Multiplier
	await get_tree().create_timer(processingTime).timeout
	
	#post processing in the wheatmachine falling out
	wheat.texture = flourTexture
	wheat.global_position = global_position + Vector2(180 + randf_range(-6, 6), 1150)
	var dropOut := create_tween()
	wheat.visible = true
	dropOut.tween_property(wheat, "position:y", wheat.position.y + 60, 0.6)
	dropOut.parallel().tween_property(wheat, "modulate:a", 0.0, 0.6).set_delay(0.3)
	await dropOut.finished
	
	# pay the player
	var earned: float = amountEarned * getEarningsMultiplier()
	GameManager.addCoins(earned)
	GameManager.spawnFloatingLabel(self, "+$%s" % GameManager.coinCount(earned), global_position + Vector2(200, 1100), Color.BLACK, 25)
	
func onUpgradesWheatfieldPressed() -> void:
	wheatUI.visible = not wheatUI.visible

func onUpgrade1Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade1Cost)):
		upgrade1Cost = upgrade1Cost * 2
		upgrade1Multiplier += 0.25
		updateLabels()
		requestSave()
		
func onUpgrade2Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade2Cost)):
		upgrade2Cost = upgrade2Cost * 2
		upgrade2Multiplier += 0.25
		updateLabels()
		requestSave()
		
func onUpgrade3Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade3Cost)):
		upgrade3Cost = upgrade3Cost * 2
		upgrade3Multiplier += 0.25
		updateLabels()
		requestSave()
		
func onUpgrade4Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade4Cost)):
		upgrade4Cost = upgrade4Cost * 2
		upgrade4Multiplier += 0.25
		updateLabels()
		requestSave()
		
func onUpgrade5Pressed() -> void:
	if upgrade5Multiplier >= 6:
		GameManager.spawnNopeLabel("Desk is full of coffee!")
		return
	if GameManager.spendCoins(scaledCost(upgrade5Cost)):
		upgrade5Cost = upgrade5Cost * 2
		upgrade5Multiplier += 1 
		updateLabels()
		requestSave()
	
	
func getUpgradesData() -> Dictionary:
	return {
		"upgrade1Cost": upgrade1Cost,
		"upgrade2Cost": upgrade2Cost,
		"upgrade3Cost": upgrade3Cost,
		"upgrade4Cost": upgrade4Cost,
		"upgrade5Cost": upgrade5Cost,
		"upgrade1Multiplier": upgrade1Multiplier,
		"upgrade2Multiplier": upgrade2Multiplier,
		"upgrade3Multiplier": upgrade3Multiplier,
		"upgrade4Multiplier": upgrade4Multiplier,
		"upgrade5Multiplier": upgrade5Multiplier,
	}

func loadUpgradesData(data: Dictionary) -> void:
	if data.has("upgrade1Cost"): upgrade1Cost = int(data["upgrade1Cost"])
	if data.has("upgrade2Cost"): upgrade2Cost = int(data["upgrade2Cost"])
	if data.has("upgrade3Cost"): upgrade3Cost = int(data["upgrade3Cost"])
	if data.has("upgrade4Cost"): upgrade4Cost = int(data["upgrade4Cost"])
	if data.has("upgrade5Cost"): upgrade5Cost = int(data["upgrade5Cost"])
	if data.has("upgrade1Multiplier"): upgrade1Multiplier = float(data["upgrade1Multiplier"])
	if data.has("upgrade2Multiplier"): upgrade2Multiplier = float(data["upgrade2Multiplier"])
	if data.has("upgrade3Multiplier"): upgrade3Multiplier = float(data["upgrade3Multiplier"])
	if data.has("upgrade4Multiplier"): upgrade4Multiplier = float(data["upgrade4Multiplier"])
	if data.has("upgrade5Multiplier"): upgrade5Multiplier = int(data["upgrade5Multiplier"])
	updateLabels()
