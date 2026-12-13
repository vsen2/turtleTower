extends "res://code/floorCode/floor.gd"

@onready var ArcadeUI: Control = $ArcadeUI

@onready var upgrade1: TextureButton = $ArcadeUI/upgrade1
@onready var upgrade2: TextureButton = $ArcadeUI/upgrade2
@onready var upgrade3: TextureButton = $ArcadeUI/upgrade3 
@onready var upgrade4: TextureButton = $ArcadeUI/upgrade4
@onready var upgrade5: TextureButton = $ArcadeUI/upgrade5 

@onready var upgrade1CostLabel: Label = $ArcadeUI/upgrade1Cost
@onready var upgrade2CostLabel: Label = $ArcadeUI/upgrade2Cost
@onready var upgrade3CostLabel: Label = $ArcadeUI/upgrade3Cost
@onready var upgrade4CostLabel: Label = $ArcadeUI/upgrade4Cost
@onready var upgrade5CostLabel: Label = $ArcadeUI/upgrade5Cost

@onready var upgrade1ValueLabel: Label = $ArcadeUI/upgrade1Value
@onready var upgrade2ValueLabel: Label = $ArcadeUI/upgrade2Value
@onready var upgrade3ValueLabel: Label = $ArcadeUI/upgrade3Value
@onready var upgrade4ValueLabel: Label = $ArcadeUI/upgrade4Value
@onready var upgrade5ValueLabel: Label = $ArcadeUI/upgrade5Value

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

@export var upgrade1Multiplier: float = 1.0 # Gaming turtle speed
@export var upgrade2Multiplier: float = 1.0 # turbo buttons - faster gaming
@export var upgrade3Multiplier: int = 1     # high streak score
@export var upgrade4Multiplier: int = 0     # energy drinks
@export var upgrade5Multiplier: int = 1     # more games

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
	upgrade1ValueLabel.text = "Current multiplier: %.2fx" % upgrade1Multiplier
	upgrade2ValueLabel.text = "Current multiplier: %.2fx" % upgrade2Multiplier
	upgrade3ValueLabel.text = "Current Combo: %dx" % upgrade3Multiplier
	upgrade4ValueLabel.text = "Current Caffeine Level: %d%%" % (upgrade4Multiplier*100)
	upgrade5ValueLabel.text = "Game Library size: %d" % upgrade5Multiplier
	refreshMachines()

func refreshMachines() -> void:
	for machine in getSpots():
		if machine.has_method("refresh"):
			machine.refresh()

func onUpgradesArcadePressed() -> void:
	ArcadeUI.visible = not ArcadeUI.visible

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
		upgrade3Multiplier += 1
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


func _on_upgrades_arcade_pressed() -> void:
	pass # Replace with function body.
