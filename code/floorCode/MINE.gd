extends "res://code/floorCode/floor.gd"

@onready var mineUI: Control = $mineUI

@onready var upgrade1: TextureButton = $mineUI/upgrade1 # FASTER CARTS
@onready var upgrade2: TextureButton = $mineUI/upgrade2 # FEED WORKERS (FASTER PICKAXES)
@onready var upgrade3: TextureButton = $mineUI/upgrade3 # GEMS
@onready var upgrade4: TextureButton = $mineUI/upgrade4 # JACKPOT CHANCE
@onready var upgrade5: TextureButton = $mineUI/upgrade5 # EXTRA CART

@onready var upgrade1CostLabel: Label = $mineUI/upgrade1Cost
@onready var upgrade2CostLabel: Label = $mineUI/upgrade2Cost
@onready var upgrade3CostLabel: Label = $mineUI/upgrade3Cost
@onready var upgrade4CostLabel: Label = $mineUI/upgrade4Cost
@onready var upgrade5CostLabel: Label = $mineUI/upgrade5Cost

@onready var upgrade1ValueLabel: Label = $mineUI/upgrade1Value
@onready var upgrade2ValueLabel: Label = $mineUI/upgrade2Value
@onready var upgrade3ValueLabel: Label = $mineUI/upgrade3Value
@onready var upgrade4ValueLabel: Label = $mineUI/upgrade4Value
@onready var upgrade5ValueLabel: Label = $mineUI/upgrade5Value

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

@export var upgrade1Multiplier: float = 1.0 # cart speed
@export var upgrade2Multiplier: float = 1.0 # pickaxe speed
@export var upgrade3Multiplier: float = 1.0 # gems
@export var upgrade4Multiplier: int = 1     # jackpot chance (%)
@export var upgrade5Multiplier: int = 1     # number of carts

func _ready() -> void:
	super()
	floorType = "workFloor"
	turtleType = "basic"
	updateLabels()

func updateLabels() -> void:
	upgrade1CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade1Cost))
	upgrade2CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade2Cost))
	upgrade3CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade3Cost))
	upgrade4CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade4Cost))
	upgrade5CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade5Cost))
	upgrade1ValueLabel.text = "current multiplier: %.2fx" % upgrade1Multiplier
	upgrade2ValueLabel.text = "current multiplier: %.2fx" % upgrade2Multiplier
	upgrade3ValueLabel.text = "current multiplier: %.2fx" % upgrade3Multiplier
	upgrade4ValueLabel.text = "chance of jackpot: %d%" % upgrade4Multiplier
	upgrade5ValueLabel.text = "current multiplier: %dx" % upgrade5Multiplier

func onUpgradesMinePressed() -> void:
	mineUI.visible = not mineUI.visible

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
		upgrade4Multiplier += 1
		updateLabels()
		requestSave()

func onUpgrade5Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade5Cost)):
		upgrade5Cost = upgrade5Cost * 10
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

## Reads the new key, or the old name from saves made before the rename.
func _read(data: Dictionary, key: String, oldKey: String, fallback):
	return data.get(key, data.get(oldKey, fallback))

func loadUpgradesData(data: Dictionary) -> void:
	upgrade1Cost = int(_read(data, "upgrade1Cost", "cartSpeedCost", upgrade1Cost))
	upgrade2Cost = int(_read(data, "upgrade2Cost", "feedWorkersCost", upgrade2Cost))
	upgrade3Cost = int(_read(data, "upgrade3Cost", "gemsCost", upgrade3Cost))
	upgrade4Cost = int(_read(data, "upgrade4Cost", "jackpotCost", upgrade4Cost))
	upgrade5Cost = int(_read(data, "upgrade5Cost", "extraCartCost", upgrade5Cost))
	upgrade1Multiplier = float(_read(data, "upgrade1Multiplier", "cartSpeedMultiplier", upgrade1Multiplier))
	upgrade2Multiplier = float(_read(data, "upgrade2Multiplier", "feedWorkersMultiplier", upgrade2Multiplier))
	upgrade3Multiplier = float(_read(data, "upgrade3Multiplier", "gemsMultiplier", upgrade3Multiplier))
	upgrade4Multiplier = int(_read(data, "upgrade4Multiplier", "jackpotMultiplier", upgrade4Multiplier))
	upgrade5Multiplier = int(_read(data, "upgrade5Multiplier", "extraCartMultiplier", upgrade5Multiplier))
	updateLabels()
