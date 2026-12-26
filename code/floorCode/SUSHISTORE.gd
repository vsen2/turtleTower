extends "res://code/floorCode/floor.gd"

@onready var SushiUI: Control = $SushiUI

@onready var upgrade1: TextureButton = $SushiUI/upgrade1
@onready var upgrade2: TextureButton = $SushiUI/upgrade2
@onready var upgrade3: TextureButton = $SushiUI/upgrade3 
@onready var upgrade4: TextureButton = $SushiUI/upgrade4
@onready var upgrade5: TextureButton = $SushiUI/upgrade5 

@onready var upgrade1CostLabel: Label = $SushiUI/upgrade1Cost
@onready var upgrade2CostLabel: Label = $SushiUI/upgrade2Cost
@onready var upgrade3CostLabel: Label = $SushiUI/upgrade3Cost
@onready var upgrade4CostLabel: Label = $SushiUI/upgrade4Cost
@onready var upgrade5CostLabel: Label = $SushiUI/upgrade5Cost

@onready var upgrade1ValueLabel: Label = $SushiUI/upgrade1Value
@onready var upgrade2ValueLabel: Label = $SushiUI/upgrade2Value
@onready var upgrade3ValueLabel: Label = $SushiUI/upgrade3Value
@onready var upgrade4ValueLabel: Label = $SushiUI/upgrade4Value
@onready var upgrade5ValueLabel: Label = $SushiUI/upgrade5Value

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

@export var upgrade1Multiplier: float = 1.0 # faster chopping speed for the knife and belt
@export var upgrade2Multiplier: float = 1.0 # bigger fish - better suppling fishing boats 
@export var upgrade3Multiplier: int = 0     # chance for a golden fish 
@export var upgrade4Multiplier: float = 1.0 # better quality ingredients
@export var upgrade5Multiplier: int = 1     # more sushi per fish

@onready var conveyorBelts: Array[AnimatedSprite2D] = [$beltTable1/conveyorBelt]

func _ready() -> void:
	super()
	floorType = "workFloor"
	turtleType = "sea"
	updateLabels()
	conveyorBelts[0].play("default")

func _process(delta: float) -> void:
	pass
	# checks if sushiTable 1 or 2 and so on is on to turn on the conveyor belts needs 4x
	if $sushiTable.hasWorker or $sushiTable2.hasWorker:
		conveyorBelts[0].play("default")
	else:
		conveyorBelts[0].stop()
	
func updateLabels() -> void:
	# sets all the different costs and multipliers, called after 
	upgrade1CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade1Cost))
	upgrade2CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade2Cost))
	upgrade3CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade3Cost))
	upgrade4CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade4Cost))
	upgrade5CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade5Cost))
	upgrade1ValueLabel.text = "current speed: %.2fx" % upgrade1Multiplier
	upgrade2ValueLabel.text = "current size: %.2fx" % upgrade2Multiplier
	upgrade3ValueLabel.text = "current chance: %d%%" % upgrade3Multiplier
	upgrade4ValueLabel.text = "current multiplier: %.2fx" % upgrade4Multiplier
	upgrade5ValueLabel.text = "current amount: %dx" % upgrade5Multiplier 

func onUpgradesStorePressed() -> void:
	SushiUI.visible = not SushiUI.visible

func onUpgrade1Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade1Cost)):
		upgrade1Cost = upgrade1Cost * 2
		upgrade1Multiplier += 0.25
		updateLabels()
		requestSave()

func onUpgrade2Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade2Cost)):
		upgrade2Cost = upgrade2Cost * 2
		upgrade2Multiplier += 0.05
		updateLabels()
		requestSave()

func onUpgrade3Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade3Cost)):
		upgrade3Cost = upgrade3Cost * 2
		upgrade3Multiplier += 1
		updateLabels()
		requestSave()

func onUpgrade4Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade4Cost)):
		upgrade4Cost = upgrade4Cost * 2
		upgrade4Multiplier += 0.25
		updateLabels()
		requestSave()

func onUpgrade5Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade5Cost)):
		upgrade5Cost = upgrade5Cost * 10
		upgrade5Multiplier += 1
		updateLabels()
		requestSave()

func getUpgradesData() -> Dictionary:
	# saves the 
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
	upgrade1Cost = int(data.get("upgrade1Cost", upgrade1Cost))
	upgrade2Cost = int(data.get("upgrade2Cost", upgrade2Cost))
	upgrade3Cost = int(data.get("upgrade3Cost", upgrade3Cost))
	upgrade4Cost = int(data.get("upgrade4Cost", upgrade4Cost))
	upgrade5Cost = int(data.get("upgrade5Cost", upgrade5Cost))
	upgrade1Multiplier = float(data.get("upgrade1Multiplier", upgrade1Multiplier))
	upgrade2Multiplier = float(data.get("upgrade2Multiplier", upgrade2Multiplier))
	upgrade3Multiplier = float(data.get("upgrade3Multiplier", upgrade3Multiplier))
	upgrade4Multiplier = int(data.get("upgrade4Multiplier", upgrade4Multiplier))
	upgrade5Multiplier = int(data.get("upgrade5Multiplier", upgrade5Multiplier))
	updateLabels()
