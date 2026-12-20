extends Control

@export var floorNumber: int = 0

# base for different floors
# ha stuff like id worker offset, worker direction, type of floor and typoe of turtle on the floor.


@export var floor_id: String = ""
@export var worker_offset: Vector2 = Vector2(-200, -60)
@export var worker_flip: bool = false
@export var floorType: String = ""
@export var turtleType: String = ""
## What kind of floor this is, e.g. "powerplant". Every floor of the same kind
## has the same value, even if there's more than one of it.

@export var floorSpecialHats: Array[int] = [0,0,0]
## Secret hat IDs that also give this floor's 1.5x hat bonus without showing in the menu.
@export var secretSpecialHats: Array[int] = []
@export var buttonOffset: Vector2
## Size of turtles while they work on this floor (1 = normal). They go back to
## normal size when they leave.
@export var workerScale: float = 1.0

##TEMPORARY
@export var floorDifficulty: int = 1 ## changes the prices of the floor and the earnings
# makes mor money if the correct hats are on the turtles th ehats are a export variable set in teh inspector
var hatMultiplierLabel: Label = null
var upgradeUiPanel: Control = null

func _ready() -> void:
	add_to_group("floors")
	if floor_id.is_empty():
		floor_id = String(name).to_snake_case()
	_setupHatMultiplierLabel.call_deferred()
	_setupUpgradeUiBlocker.call_deferred()

## Finds this floor's upgrade panel (*UI) and makes it block clicks to buttons behind it.
func _setupUpgradeUiBlocker() -> void:
	for child in get_children():
		if child is Control and String(child.name).ends_with("UI"):
			upgradeUiPanel = child
			break
	if upgradeUiPanel == null:
		return
	upgradeUiPanel.mouse_filter = Control.MOUSE_FILTER_STOP
	upgradeUiPanel.z_index = maxi(upgradeUiPanel.z_index, 200)
	move_child(upgradeUiPanel, -1)
	upgradeUiPanel.visibility_changed.connect(_onUpgradeUiVisibilityChanged)
	_onUpgradeUiVisibilityChanged()

func isUpgradeUiOpen() -> bool:
	return is_instance_valid(upgradeUiPanel) and upgradeUiPanel.visible

func closeUpgradeUi() -> void:
	if is_instance_valid(upgradeUiPanel):
		upgradeUiPanel.visible = false

func _onUpgradeUiVisibilityChanged() -> void:
	var blocked: bool = isUpgradeUiOpen()
	for spot in getSpots():
		if spot.has_method("setButtonsBlocked"):
			spot.setButtonsBlocked(blocked)

func isMoneyFloor() -> bool:
	return floorType == "workFloor" and not floor_id.begins_with("powerplant")

func _setupHatMultiplierLabel() -> void:
	if not isMoneyFloor() or hatMultiplierLabel != null:
		return
	hatMultiplierLabel = Label.new()
	hatMultiplierLabel.name = "HatMultiplierLabel"
	hatMultiplierLabel.position = Vector2(585, 1235)
	hatMultiplierLabel.size = Vector2(120, 35)
	hatMultiplierLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hatMultiplierLabel.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	hatMultiplierLabel.z_index = 25
	hatMultiplierLabel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hatMultiplierLabel.add_theme_color_override("font_color", Color.BLACK)
	hatMultiplierLabel.add_theme_color_override("font_outline_color", Color.WHITE)
	hatMultiplierLabel.add_theme_constant_override("outline_size", 3)
	hatMultiplierLabel.add_theme_font_size_override("font_size", 24)
	add_child(hatMultiplierLabel)
	GameManager.hats_changed.connect(updateHatMultiplierLabel)
	updateHatMultiplierLabel()

func updateHatMultiplierLabel() -> void:
	if not is_instance_valid(hatMultiplierLabel):
		return
	var mult: float = getFloorHatMultiplier()
	var text_num: String = ("%.2f" % mult).rstrip("0").rstrip(".")
	hatMultiplierLabel.text = "%sx" % text_num
		
## Scales costs and earnings exponentially with distance from floor 0: 1.25 ^ |floorNumber|.
func getFloorMultiplier() -> float:
	return pow(1.25, absf(float(floorNumber)))

## Multiplies earnings by 1.5x for each turtle on this floor wearing a featured or secret hat.
func getFloorHatMultiplier() -> float:
	var mult: float = 1.0
	for spot in getSpots():
		if spot.hasWorker and is_instance_valid(spot.worker) and "random_hat" in spot.worker:
			var hat_id: int = int(spot.worker.random_hat)
			if hat_id >= 0 and (floorSpecialHats.has(hat_id) or secretSpecialHats.has(hat_id)):
				mult *= 1.5
	return mult

## Total earnings multiplier for this floor (distance scaling * floor hat bonus * global multiplier).
func getEarningsMultiplier() -> float:
	return getFloorMultiplier() * getFloorHatMultiplier() * GameManager.getGlobalMultiplier()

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
