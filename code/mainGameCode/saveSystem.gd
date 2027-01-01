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
	GameManager.syncDiscoveredHats()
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
	
	# gets the save file from each floor 
	for floor_node in main.getFloors():
		floors_data[String(floor_node.floor_id)] = floor_node.getSaveData()
	# saves each file to the dictionary variable then writes to the save json file
	var data: Dictionary = {
		"turtle_coins": GameManager.turtle_coins,
		"hat_coins": GameManager.hat_coins,
		"special_hats": GameManager.special_hats,
		"owned_hats": GameManager.owned_hats,
		"discovered_hats": GameManager.discovered_hats,
		"last_saved_time": Time.get_unix_time_from_system(),
		"last_cps": GameManager.getCoinsPerSecond(),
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
		GameManager.turtle_coins = float(data["turtle_coins"])
	if data.has("hat_coins"):
		GameManager.hat_coins = int(data["hat_coins"])
	GameManager.special_hats = int(data.get("special_hats", 0))

	GameManager.setDiscoveredHats(data.get("discovered_hats", []))
	GameManager.saved_cps = float(data.get("last_cps", 0.0))
	GameManager.setOwnedHats(data.get("owned_hats", []))

	# Restore each floor's own slice, then clear its spot staffing so the
	# turtles we rebuild below are the single source of truth.
	# WHY IS ALL MY HOURS GETTING DEFLATED
	var floors_data: Dictionary = data.get("floors", {})
	for floor_node in main.getFloors():
		var key := String(floor_node.floor_id)
		if floors_data.has(key):
			floor_node.loadSaveData(floors_data[key])
		for spot in floor_node.getSpots():
			spot.hasWorker = false
			if spot.has_method("updateUiState"):
				spot.updateUiState()
	# gets all the data from the save file and then loads each floor
	var penData: Dictionary = data.get("pens", {})
	for turtlePen in main.getTurtlePens():
		var key := String(turtlePen.floor_id)
		if penData.has(key):
			turtlePen.loadSaveData(penData[key])

	var allTurtles_data: Dictionary = data.get("allTurtleData", {})
	for pen in main.getTurtlePens():
		var list: Array = allTurtles_data.get(pen.floor_id, [])
		# for each saved pen get the values into variables to create a new version of the turtle so the old one is actually gone its just a new one with the same statistics
		for t_data in list:
			# creates a the current position variable for saving
			var pos := Vector2(float(t_data.get("pos_x", 0.0)), float(t_data.get("pos_y", 0.0)))
			# saves the hat the turtle was wearing
			var hat: int = int(t_data.get("random_hat", -1))
			# saves the assigned floor of each turtle so it can be used for saving to the file
			var assigned_floor: String = String(t_data.get("assigned_floor_id", ""))
			# saved the workstation for the saving file of each turtle
			var assigned_spot: int = int(t_data.get("assigned_spot_index", -1))
			#finally creates a turlle with the old stats in the position (Theseus's ship?)
			var t: Node2D = pen.instantiateTurtle(pos, hat, assigned_floor, assigned_spot)
			if t != null:
				# if the hat is available give it the hat
				t.hat_from_inventory = bool(t_data.get("hat_from_inventory", false))
		pen.turtleCount = list.size()
		pen.updateLabels()

	GameManager.recountSpecialHats()  # all hats and turtles are loaded now
	GameManager.syncDiscoveredHats()
	_save_loaded = true

	# Calculate offline earnings if the player was away for at least 60 seconds.
	if data.has("last_saved_time"):
		var away_seconds: float = Time.get_unix_time_from_system() - float(data["last_saved_time"])
		if away_seconds >= 60.0:
			var capped_seconds: float = minf(away_seconds, 28800.0)  # cap at 8 hours
			var rate: float = GameManager.saved_cps
			if rate <= 0.0:
				var working_turtles: int = 0
				for floor_node in main.getFloors():
					for spot in floor_node.getSpots():
						if spot.hasWorker:
							working_turtles += 1
				rate = float(working_turtles) * 1.5
			var offline_earned: float = rate * capped_seconds * 0.5
			if offline_earned >= 1.0 and main and main.ui and main.ui.has_method("showWelcomeBackPopup"):
				main.ui.showWelcomeBackPopup.call_deferred(away_seconds, offline_earned)

## Wipes the save and restarts the scene.
func clearData() -> void:
	#sets the owned hats to a empty string
	GameManager.discovered_hats.clear()
	GameManager.saved_cps = 0.0
	GameManager.setOwnedHats([])
	# sets hat coins to 0
	GameManager.hat_coins = 0
	# sets special hats to 0 to reset the global multiploier
	GameManager.special_hats = 0
	# gets ride of the rest of the save data
	if FileAccess.file_exists(SAVE_PATH):
		# the line that actually removes the data
		DirAccess.remove_absolute(SAVE_PATH)
	get_tree().reload_current_scene()
	# sets some starting coins
	GameManager.turtle_coins = 1000000000000.0
