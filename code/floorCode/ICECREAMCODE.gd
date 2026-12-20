extends "res://code/floorCode/floor.gd"

@onready var IceCreamUI: Control = $IceCreamUI

@onready var upgrade1: TextureButton = $IceCreamUI/upgrade1
@onready var upgrade2: TextureButton = $IceCreamUI/upgrade2
@onready var upgrade3: TextureButton = $IceCreamUI/upgrade3 
@onready var upgrade4: TextureButton = $IceCreamUI/upgrade4
@onready var upgrade5: TextureButton = $IceCreamUI/upgrade5 

@onready var upgrade1CostLabel: Label = $IceCreamUI/upgrade1Cost
@onready var upgrade2CostLabel: Label = $IceCreamUI/upgrade2Cost
@onready var upgrade3CostLabel: Label = $IceCreamUI/upgrade3Cost
@onready var upgrade4CostLabel: Label = $IceCreamUI/upgrade4Cost
@onready var upgrade5CostLabel: Label = $IceCreamUI/upgrade5Cost

@onready var upgrade1ValueLabel: Label = $IceCreamUI/upgrade1Value
@onready var upgrade2ValueLabel: Label = $IceCreamUI/upgrade2Value
@onready var upgrade3ValueLabel: Label = $IceCreamUI/upgrade3Value
@onready var upgrade4ValueLabel: Label = $IceCreamUI/upgrade4Value
@onready var upgrade5ValueLabel: Label = $IceCreamUI/upgrade5Value

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

@export var upgrade1Multiplier: float = 1.0  # worker/scooping speed
@export var upgrade2Multiplier: float = 1.0  # faster customer speed
@export var upgrade3Multiplier: int = 1      # more flavors
@export var upgrade4Multiplier: float = 12.0 # cooldown
@export var upgrade5Multiplier: int = 1      # more scoops 

func _ready() -> void:
	super()
	floorType = "workFloor"
	turtleType = "basic"
	updateLabels()

func updateLabels() -> void:
	# sets all the different costs and multipliers, called after the start
	upgrade1CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade1Cost))
	upgrade2CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade2Cost))
	upgrade3CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade3Cost))
	upgrade4CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade4Cost))
	upgrade5CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade5Cost))
	upgrade1ValueLabel.text = "current speed: %.2fx" % upgrade1Multiplier
	upgrade2ValueLabel.text = "current speed: %.2fx" % upgrade2Multiplier
	upgrade3ValueLabel.text = "flavors available: %d" % upgrade3Multiplier
	upgrade4ValueLabel.text = "time (seconds): %.2f" % upgrade4Multiplier
	upgrade5ValueLabel.text = "amount: %d" % upgrade5Multiplier

func onUpgradesIceCreamPressed() -> void:
	IceCreamUI.visible = not IceCreamUI.visible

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
	if upgrade4Multiplier <= 0.5:
		GameManager.spawnNopeLabel("Timer is already at max speed (0.5s)!")
		return
	if GameManager.spendCoins(scaledCost(upgrade4Cost)):
		upgrade4Cost = upgrade4Cost * 2
		upgrade4Multiplier = maxf(0.5, upgrade4Multiplier - 0.5)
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
	upgrade3Multiplier = int(data.get("upgrade3Multiplier", upgrade3Multiplier))
	upgrade4Multiplier = maxf(0.5, float(data.get("upgrade4Multiplier", upgrade4Multiplier)))
	upgrade5Multiplier = int(data.get("upgrade5Multiplier", upgrade5Multiplier))
	updateLabels()
