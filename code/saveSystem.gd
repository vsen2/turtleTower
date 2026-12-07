extends Node

## Saves and loads the whole game. Lives as a child of the main scene.

const SAVE_PATH: String = "user://savegame.json"

# Stays false until loadGame() finishes, so nothing can overwrite the save
# file with a blank game while the scene is still starting up.
var _save_loaded: bool = false

@onready var main: Node = get_parent()

func saveGame() -> void:
	if not _save_loaded:
		return
	GameManager.recountSpecialHats()  # make sure the saved number is up to date
	print("saved game")
	var allTurtlesData: Dictionary = {}
	var penData: Dictionary = {}
	for turtlePen in main.getTurtlePens():
		var turtleData: Array = []
		for turtle in turtlePen.getPenTurtles():
			if is_instance_valid(turtle) and turtle.has_method("saveData"):
				turtleData.append(turtle.saveData())
		allTurtlesData[turtlePen.floor_id] = turtleData
		penData[String(turtlePen.floor_id)] = turtlePen.getSaveData()

	var floors_data: Dictionary = {}
	for floor_node in main.getFloors():
		floors_data[String(floor_node.floor_id)] = floor_node.getSaveData()

	var data: Dictionary = {
		"turtle_coins": GameManager.turtle_coins,
		"hat_coins": GameManager.hat_coins,
		"special_hats": GameManager.special_hats,
		"owned_hats": GameManager.owned_hats,
		"pens": penData,
		"tower": main.tower.getSaveData(),
		"floors": floors_data,
		"allTurtleData": allTurtlesData,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "	"))
		file.close()

## The save file as a Dictionary (empty if there's no save yet).
func readSaveData() -> Dictionary:
	if FileAccess.file_exists(SAVE_PATH):
		var text := FileAccess.get_file_as_string(SAVE_PATH)
		if text.strip_edges() != "":
			var json := JSON.new()
			if json.parse(text) == OK and json.data is Dictionary:
				return json.data
	return {}

## Which floor goes on which level, for building the tower before loading.
## use_preset only matters for a brand-new game.
func getTowerLayout(data: Dictionary, use_preset: bool) -> Dictionary:
	if data.has("tower"):
		return main.tower.layoutFromSave(data["tower"])
	if data.has("floors"):
		# Save from before floors could be picked: it had every floor, so keep them.
		return main.tower.getStartingLayout(true)
	return main.tower.getStartingLayout(use_preset)

## The tower must already be built (see mainGame.gd) so the floors exist.
func loadGame(data: Dictionary) -> void:
	if data.has("turtle_coins"):
		GameManager.turtle_coins = int(data["turtle_coins"])
	if data.has("hat_coins"):
		GameManager.hat_coins = int(data["hat_coins"])
	GameManager.special_hats = int(data.get("special_hats", 0))

	GameManager.setOwnedHats(data.get("owned_hats", []))

	# Restore each floor's own slice, then clear its spot staffing so the
	# turtles we rebuild below are the single source of truth.
	var floors_data: Dictionary = data.get("floors", {})
	for floor_node in main.getFloors():
		var key := String(floor_node.floor_id)
		if floors_data.has(key):
			floor_node.loadSaveData(floors_data[key])
		for spot in floor_node.getSpots():
			spot.hasWorker = false
			if spot.has_method("updateUiState"):
				spot.updateUiState()

	var penData: Dictionary = data.get("pens", {})
	for turtlePen in main.getTurtlePens():
		var key := String(turtlePen.floor_id)
		if penData.has(key):
			turtlePen.loadSaveData(penData[key])

	var allTurtles_data: Dictionary = data.get("allTurtleData", {})
	for pen in main.getTurtlePens():
		var list: Array = allTurtles_data.get(pen.floor_id, [])
		for t_data in list:
			var pos := Vector2(float(t_data.get("pos_x", 0.0)), float(t_data.get("pos_y", 0.0)))
			var hat: int = int(t_data.get("random_hat", -1))
			var assigned_floor: String = String(t_data.get("assigned_floor_id", ""))
			var assigned_spot: int = int(t_data.get("assigned_spot_index", -1))
			var t: Node2D = pen.instantiateTurtle(pos, hat, assigned_floor, assigned_spot)
			if t != null:
				t.hat_from_inventory = bool(t_data.get("hat_from_inventory", false))
		pen.turtleCount = list.size()
		pen.updateLabels()

	GameManager.recountSpecialHats()  # all hats and turtles are loaded now
	_save_loaded = true

## Wipes the save and restarts the scene.
func clearData() -> void:
	GameManager.setOwnedHats([])
	GameManager.hat_coins = 0
	GameManager.special_hats = 0
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	get_tree().reload_current_scene()
	GameManager.turtle_coins = 10000000
