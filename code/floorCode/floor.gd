extends Control

@export var floorNumber: int = 0

# base for different floors
@export var floor_id: String = ""
@export var worker_offset: Vector2 = Vector2(-200, -60)
@export var worker_flip: bool = false
@export var floorType: String = ""
@export var turtleType: String = ""
## What kind of floor this is, e.g. "powerplant". Every floor of the same kind
## has the same value, even if there's more than one of it.

@export var floorSpecialHats: Array[int] = [0,0,0]
@export var buttonOffset: Vector2
## Size of turtles while they work on this floor (1 = normal). They go back to
## normal size when they leave.
@export var workerScale: float = 1.0

##TEMPORARY
@export var floorDifficulty: int = 1 ## priceChange do you ever think about code 
func _ready() -> void:
	add_to_group("floors")
	if floor_id.is_empty():
		floor_id = String(name).to_snake_case()
		
## Scales costs and earnings with distance from floor 0: 1 + |floorNumber| / 4.
func getFloorMultiplier() -> float:
	return 1.0 + absf(float(floorNumber)) / 4.0

func scaledCost(base_cost: float) -> float:
	return base_cost * getFloorMultiplier()

func getDifficulty() -> float:
	return floorDifficulty * getFloorMultiplier()
	
func getButtonOffset() -> Vector2:
	return buttonOffset
	
## Ask the main scene to save the game (shared by every floor).
func requestSave() -> void:
	var main_node = get_tree().current_scene
	if main_node and main_node.has_method("saveGame"):
		main_node.saveGame()

## A random point inside bounds, kept pad pixels away from the edges.
func randomPointIn(bounds: Rect2, pad: float = 24.0) -> Vector2:
	var min_x: float = bounds.position.x + pad
	var max_x: float = max(min_x, bounds.end.x - pad)
	var min_y: float = bounds.position.y + pad
	var max_y: float = max(min_y, bounds.end.y - pad)
	return Vector2(randf_range(min_x, max_x), randf_range(min_y, max_y))

## Every descendant node that belongs to the "job_spots" group, in scene order.
func getSpots() -> Array[Node]:
	var out: Array[Node] = []
	collectSpots(self, out)
	return out

func collectSpots(node: Node, out: Array[Node]) -> void:
	for child in node.get_children():
		if child.is_in_group("job_spots"):
			out.append(child)
		collectSpots(child, out)

## Where a spot is in this floor's list (used for saving which turtle works where).
func getSpotIndex(spot: Node) -> int:
	return getSpots().find(spot)

## Where a turtle stands when it works at this spot.
func getWorkerPosition(spot: Node) -> Vector2:
	return spot.global_position + worker_offset

## Unlocked spots that don't currently have a turtle working them.
func getFreeSpots() -> Array[Node]:
	var out: Array[Node] = []
	for spot in getSpots():
		if spot.unlocked and not spot.hasWorker:
			out.append(spot)
	return out

# ------------------------------------------------------------ save / load

## This floor's full state, keyed under floor_id by the game manager.
func getSaveData() -> Dictionary:
	var spots_data: Array = []
	for spot in getSpots():
		if spot.has_method("getSpotSaveData"):
			spots_data.append(spot.getSpotSaveData())
	return {
		"floor_id": floor_id,
		"spots": spots_data,
		"upgrades": getUpgradesData(),
	}

## Restore this floor from its slice of the save file.
func loadSaveData(data: Dictionary) -> void:
	var spots: Array[Node] = getSpots()
	var spots_data: Array = data.get("spots", [])
	for i in mini(spots.size(), spots_data.size()):
		var spot: Node = spots[i]
		if spot.has_method("loadSpotSaveData"):
			spot.loadSpotSaveData(spots_data[i])
	loadUpgradesData(data.get("upgrades", {}))

# Override these in floors that have upgrade stats.
func getUpgradesData() -> Dictionary:
	return {}

func loadUpgradesData(_data: Dictionary) -> void:
	pass
