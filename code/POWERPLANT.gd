extends "res://code/floor.gd"

var upgrade1Cost = 5
var upgrade2Cost = 5
var upgrade3Cost = 5
var upgrade4Cost = 5
var upgrade5Cost = 100

@export var upgrade1Multiplier: float = 1
@export var upgrade2Multiplier: float = 1
@export var upgrade3Multiplier: float = 1.0
@export var upgrade4Multiplier: float = 1.0
@export var upgrade5Multiplier: int = 0

@export var amountEarned: int = 0

var max: String = ""

func _ready() -> void:
	super()
	floorType = "workFloor"
	turtleType = "basic"
	workerScale = 0.4
	
func _process(delta: float) -> void:
	return
	
func spawnProcessedWheat() -> void:
	# pay the player
	GameManager.addCoins(amountEarned)
	GameManager.spawnFloatingLabel(self, "+$%d" % amountEarned, global_position + Vector2(200, 1100), Color.BLACK, 25)
	
func onUpgrade1Pressed() -> void:
	if GameManager.spendCoins(upgrade1Cost):
		upgrade1Cost = upgrade1Cost * 2
		upgrade1Multiplier += 0.25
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
