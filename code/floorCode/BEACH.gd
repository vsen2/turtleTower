extends "res://code/floorCode/floor.gd"

@onready var officeUI: Control = $BeachUI

# setting all the texture buttons for the beach UI
@onready var upgrade1: TextureButton = $BeachUI/upgrade1
@onready var upgrade2: TextureButton = $BeachUI/upgrade2
@onready var upgrade3: TextureButton = $BeachUI/upgrade3
@onready var upgrade4: TextureButton = $BeachUI/upgrade4
@onready var upgrade5: TextureButton = $BeachUI/upgrade5 # why is it not work CODE COE CODE DOE DEDODOEEODOCODE coding coding coding 


@onready var upgrade1CostLabel: Label = $BeachUI/upgrade1Cost
@onready var upgrade2CostLabel: Label = $BeachUI/upgrade2Cost
@onready var upgrade3CostLabel: Label = $BeachUI/upgrade3Cost
@onready var upgrade4CostLabel: Label = $BeachUI/upgrade4Cost
@onready var upgrade5CostLabel: Label = $BeachUI/upgrade5Cost

@onready var upgrade1ValueLabel: Label = $BeachUI/upgrade1Value
@onready var upgrade2ValueLabel: Label = $BeachUI/upgrade2Value
@onready var upgrade3ValueLabel: Label = $BeachUI/upgrade3Value
@onready var upgrade4ValueLabel: Label = $BeachUI/upgrade4Value
@onready var upgrade5ValueLabel: Label = $BeachUI/upgrade5Value

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

@export var upgrade1Multiplier: float = 1.0
@export var upgrade2Multiplier: float = 1.0
@export var upgrade3Multiplier: float = 1.0
@export var upgrade4Multiplier: int = 0
@export var upgrade5Multiplier: int = 0

@export var codeCooldown: float = 10
@export var amountEarned: int = 0

func _ready() -> void:
	super()

	floorType = "workFloor"
	turtleType = "sea"
	updateLabels()

func updateLabels() -> void:
	upgrade1CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade1Cost))
	upgrade2CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade2Cost))
	upgrade3CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade3Cost))
	upgrade4CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade4Cost))
	upgrade5CostLabel.text = "Cost: $%s" % GameManager.coinCount(scaledCost(upgrade5Cost))
	upgrade1ValueLabel.text = "current multiplier: %dx" % upgrade1Multiplier # turtle walk speed
	upgrade2ValueLabel.text = "current multiplier: %.2fx" % upgrade2Multiplier # more better garbage (cans and stuff)
	upgrade3ValueLabel.text = "current multiplier: %.2fx" % upgrade3Multiplier # stronger turtle for the carry portion
	upgrade4ValueLabel.text = "current multiplier: %dx" % upgrade4Multiplier
	upgrade5ValueLabel.text = "current multiplier: %dx" % upgrade5Multiplier
	codeCooldown = 10 / ((upgrade1Multiplier + upgrade3Multiplier)/2)
	amountEarned = 2 * upgrade4Multiplier * (upgrade5Multiplier+1)
	

func onUpgradesOfficePressed() -> void:
	officeUI.visible = not officeUI.visible

func onUpgrade1Pressed() -> void:
	if GameManager.spendCoins(scaledCost(upgrade1Cost)):
		upgrade1Cost = upgrade1Cost * 10
		upgrade1Multiplier += 1
	else:
		GameManager.spawnNopeLabel("Not enough coins! (brokie haha)")
	#change label
	updateLabels()
	requestSave()
		
func onUpgrade2Pressed() -> void: # button for doing what
	if GameManager.spendCoins(scaledCost(upgrade2Cost)):
		upgrade2Cost = upgrade2Cost * 2
		upgrade2Multiplier += 0.5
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
