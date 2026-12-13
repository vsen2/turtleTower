extends "res://code/floorCode/floor.gd"

@onready var PizzaUI: Control = $PizzaUI

@onready var upgrade1: TextureButton = $PizzaUI/upgrade1
@onready var upgrade2: TextureButton = $PizzaUI/upgrade2
@onready var upgrade3: TextureButton = $PizzaUI/upgrade3 
@onready var upgrade4: TextureButton = $PizzaUI/upgrade4
@onready var upgrade5: TextureButton = $PizzaUI/upgrade5 

@onready var upgrade1CostLabel: Label = $PizzaUI/upgrade1Cost
@onready var upgrade2CostLabel: Label = $PizzaUI/upgrade2Cost
@onready var upgrade3CostLabel: Label = $PizzaUI/upgrade3Cost
@onready var upgrade4CostLabel: Label = $PizzaUI/upgrade4Cost
@onready var upgrade5CostLabel: Label = $PizzaUI/upgrade5Cost

@onready var upgrade1ValueLabel: Label = $PizzaUI/upgrade1Value
@onready var upgrade2ValueLabel: Label = $PizzaUI/upgrade2Value
@onready var upgrade3ValueLabel: Label = $PizzaUI/upgrade3Value
@onready var upgrade4ValueLabel: Label = $PizzaUI/upgrade4Value
@onready var upgrade5ValueLabel: Label = $PizzaUI/upgrade5Value

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

@export var upgrade1Multiplier: float = 1.0 # coonveyor belt speed
@export var upgrade2Multiplier: float = 1.0 # add topping then just pizza cost upgrade
@export var upgrade3Multiplier: float = 1.0 # higher quality ingredients (organic... ) pizza money upgrade
@export var upgrade4Multiplier: int = 10    # tip jar + 10% eeach time
@export var upgrade5Multiplier: int = 1     # another pizza at once, pizza pizza is bad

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
	upgrade1ValueLabel.text = "current multiplier: %.2fx" % upgrade1Multiplier
	upgrade2ValueLabel.text = "current multiplier: %.2fx" % upgrade2Multiplier
	upgrade3ValueLabel.text = "current multiplier: %.2fx" % upgrade3Multiplier
	upgrade4ValueLabel.text = "current multiplier: %d%%" % upgrade4Multiplier
	upgrade5ValueLabel.text = "current multiplier: %dx" % upgrade5Multiplier

func onUpgradesStorePressed() -> void:
	PizzaUI.visible = not PizzaUI.visible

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
		upgrade4Multiplier += 7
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
