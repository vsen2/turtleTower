extends "res://code/floorCode/floor.gd"

@onready var GreenhouseUI: Control = $GreenhouseUI

@onready var upgrade1: TextureButton = $GreenhouseUI/upgrade1
@onready var upgrade2: TextureButton = $GreenhouseUI/upgrade2
@onready var upgrade3: TextureButton = $GreenhouseUI/upgrade3 
@onready var upgrade4: TextureButton = $GreenhouseUI/upgrade4
@onready var upgrade5: TextureButton = $GreenhouseUI/upgrade5 

@onready var upgrade1CostLabel: Label = $GreenhouseUI/upgrade1Cost
@onready var upgrade2CostLabel: Label = $GreenhouseUI/upgrade2Cost
@onready var upgrade3CostLabel: Label = $GreenhouseUI/upgrade3Cost
@onready var upgrade4CostLabel: Label = $GreenhouseUI/upgrade4Cost
@onready var upgrade5CostLabel: Label = $GreenhouseUI/upgrade5Cost

@onready var upgrade1ValueLabel: Label = $GreenhouseUI/upgrade1Value
@onready var upgrade2ValueLabel: Label = $GreenhouseUI/upgrade2Value
@onready var upgrade3ValueLabel: Label = $GreenhouseUI/upgrade3Value
@onready var upgrade4ValueLabel: Label = $GreenhouseUI/upgrade4Value
@onready var upgrade5ValueLabel: Label = $GreenhouseUI/upgrade5Value

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

@export var upgrade1Multiplier: float = 1.0 # worker movement speed
@export var upgrade2Multiplier: int = 0     # rare plant chance
@export var upgrade3Multiplier: float = 1.0 # sunlight grow speed up
@export var upgrade4Multiplier: int = 1    # fertilizer activation
@export var upgrade5Multiplier: int = 1     # more pots

		
func _ready() -> void:
	super()
	floorType = "workFloor"
	turtleType = "basic"
	updateLabels()


func updateLabels() -> void:
	# sets all the different costs and multipliers, called after 
	upgrade1CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade1Cost))
	upgrade2CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade2Cost))
	upgrade3CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade3Cost))
	upgrade4CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade4Cost))
	upgrade5CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade5Cost))
	upgrade1ValueLabel.text = "current speed: %.2fx" % upgrade1Multiplier
	upgrade2ValueLabel.text = "current chance: %d%%" % upgrade2Multiplier
	upgrade3ValueLabel.text = "current multiplier: %.2fx" % upgrade3Multiplier
	upgrade4ValueLabel.text = "current speedup: %d%%" % upgrade4Multiplier
	upgrade5ValueLabel.text = "current pots: %dx" % upgrade5Multiplier

func onUpgradesGreenhousePressed() -> void:
	GreenhouseUI.visible = not GreenhouseUI.visible

func onUpgrade1Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade1Cost)):
		upgrade1Cost = upgrade1Cost * 2
		upgrade1Multiplier += 0.25
		updateLabels()
		requestSave()

func onUpgrade2Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade2Cost)):
		upgrade2Cost = upgrade2Cost * 2
		upgrade2Multiplier += 2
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
		upgrade4Multiplier += 5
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

## Reads the new key, or the old name from saves made before the rename. 
func _read(data: Dictionary, key: String, oldKey: String, fallback):
	return data.get(key, data.get(oldKey, fallback))

func loadUpgradesData(data: Dictionary) -> void:
	upgrade1Cost = int(_read(data, "upgrade1Cost", "customerSpeedCost", upgrade1Cost))
	upgrade2Cost = int(_read(data, "upgrade2Cost", "feedWorkersCost", upgrade2Cost))
	upgrade3Cost = int(_read(data, "upgrade3Cost", "betterFruitCost", upgrade3Cost))
	upgrade4Cost = int(_read(data, "upgrade4Cost", "timerCost", upgrade4Cost))
	upgrade5Cost = int(_read(data, "upgrade5Cost", "extraAppleCost", upgrade5Cost))
	upgrade1Multiplier = float(_read(data, "upgrade1Multiplier", "customerSpeedMultiplier", upgrade1Multiplier))
	upgrade2Multiplier = float(_read(data, "upgrade2Multiplier", "feedWorkersMultiplier", upgrade2Multiplier))
	upgrade3Multiplier = float(_read(data, "upgrade3Multiplier", "betterFruitMultiplier", upgrade3Multiplier))
	upgrade4Multiplier = float(_read(data, "upgrade4Multiplier", "timerMultiplier", upgrade4Multiplier))
	upgrade5Multiplier = int(_read(data, "upgrade5Multiplier", "appleMultiplier", upgrade5Multiplier))
	updateLabels()
