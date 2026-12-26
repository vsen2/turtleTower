extends "res://code/floorCode/floor.gd"

@onready var generator1 = $generator1
@onready var generator2 = $generator2
@onready var generator3 = $generator3
@onready var generator4 = $generator4
@onready var generator5 = $generator5
@onready var generator6 = $generator6
@onready var generator7 = $generator7
@onready var generator8 = $generator8


@onready var totalPower = $totalPowerLabel
@export var amountEarned: int = 0

func _ready() -> void:
	super()
	floorType = "workFloor"
	turtleType = "basic"
	workerScale = 0.4
	updateTotalPower.call_deferred()

func updateTotalPower() -> void:
	if not is_node_ready():
		return
	var total_watts: float = 0.0
	for generator in [generator1, generator2, generator3, generator4,
			generator5, generator6, generator7, generator8]:
		if generator and generator.unlocked and generator.on and generator.visible:
			total_watts += generator.powerOutput
	if totalPower:
		totalPower.text = "Output: " + GameManager.coinCount(total_watts) + "w"
	
func getUpgradesData() -> Dictionary:
	return {
		"upgrade1Cost": generator1.upgradeCost,
		"upgrade2Cost": generator2.upgradeCost,
		"upgrade3Cost": generator3.upgradeCost,
		"upgrade4Cost": generator4.upgradeCost,
		"upgrade5Cost": generator5.upgradeCost,
		"upgrade6Cost": generator6.upgradeCost,
		"upgrade7Cost": generator7.upgradeCost,
		"upgrade8Cost": generator8.upgradeCost,
		"upgrade1Multiplier": generator1.generatorLevel,
		"upgrade2Multiplier": generator2.generatorLevel,
		"upgrade3Multiplier": generator3.generatorLevel,
		"upgrade4Multiplier": generator4.generatorLevel,
		"upgrade5Multiplier": generator5.generatorLevel,
		"upgrade6Multiplier": generator6.generatorLevel,
		"upgrade7Multiplier": generator7.generatorLevel,
		"upgrade8Multiplier": generator8.generatorLevel,
		"generator1On": generator1.on,
		"generator2On": generator2.on,
		"generator3On": generator3.on,
		"generator4On": generator4.on,
		"generator5On": generator5.on,
		"generator6On": generator6.on,
		"generator7On": generator7.on,
		"generator8On": generator8.on,
	}

func loadUpgradesData(data: Dictionary) -> void:
	if data.has("upgrade1Cost"): generator1.upgradeCost = int(data["upgrade1Cost"])
	if data.has("upgrade2Cost"): generator2.upgradeCost = int(data["upgrade2Cost"])
	if data.has("upgrade3Cost"): generator3.upgradeCost = int(data["upgrade3Cost"])
	if data.has("upgrade4Cost"): generator4.upgradeCost = int(data["upgrade4Cost"])
	if data.has("upgrade5Cost"): generator5.upgradeCost = int(data["upgrade5Cost"])
	if data.has("upgrade6Cost"): generator6.upgradeCost = int(data["upgrade6Cost"])
	if data.has("upgrade7Cost"): generator7.upgradeCost = int(data["upgrade7Cost"])
	if data.has("upgrade8Cost"): generator8.upgradeCost = int(data["upgrade8Cost"])
	if data.has("upgrade1Multiplier"): generator1.generatorLevel = int(data["upgrade1Multiplier"])
	if data.has("upgrade2Multiplier"): generator2.generatorLevel = int(data["upgrade2Multiplier"])
	if data.has("upgrade3Multiplier"): generator3.generatorLevel = int(data["upgrade3Multiplier"])
	if data.has("upgrade4Multiplier"): generator4.generatorLevel = int(data["upgrade4Multiplier"])
	if data.has("upgrade5Multiplier"): generator5.generatorLevel = int(data["upgrade5Multiplier"])
	if data.has("upgrade6Multiplier"): generator6.generatorLevel = int(data["upgrade6Multiplier"])
	if data.has("upgrade7Multiplier"): generator7.generatorLevel = int(data["upgrade7Multiplier"])
	if data.has("upgrade8Multiplier"): generator8.generatorLevel = int(data["upgrade8Multiplier"])
	if data.has("generator1On"): generator1.setOn(bool(data["generator1On"]))
	if data.has("generator2On"): generator2.setOn(bool(data["generator2On"]))
	if data.has("generator3On"): generator3.setOn(bool(data["generator3On"]))
	if data.has("generator4On"): generator4.setOn(bool(data["generator4On"]))
	if data.has("generator5On"): generator5.setOn(bool(data["generator5On"]))
	if data.has("generator6On"): generator6.setOn(bool(data["generator6On"]))
	if data.has("generator7On"): generator7.setOn(bool(data["generator7On"]))
	if data.has("generator8On"): generator8.setOn(bool(data["generator8On"]))
	
	# Each generator only shows its labels if it's unlocked (see _updateLabels).
	for generator in [generator1, generator2, generator3, generator4,
			generator5, generator6, generator7, generator8]:
		generator._updateLabels()
	updateTotalPower()
	
