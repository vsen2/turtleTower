extends Node2D

## The main scene. It only sets things up now; the real work lives in:
##   saveSystem.gd     - saving and loading the game
##   turtleMenus.gd    - the job / hat / send-to-pen menus for turtles
##   floorNavigator.gd - the floor slider, mouse wheel and camera
##   shopUI.gd         - the on-screen UI (coins, shop, turtle menu tabs)
##   floor.gd          - worker position / spot index for each floor
##   tower.gd          - which floor is on which level, and the + build buttons
##   scenes/floors/    - every floor (except the turtle pen) has its own scene now

const SaveSystem = preload("res://code/mainGameCode/saveSystem.gd")
const TurtleMenus = preload("res://code/turtleMenus.gd")
const FloorNavigator = preload("res://code/mainGameCode/floorNavigator.gd")
const Tower = preload("res://code/tower.gd")
const PlanningDocument = preload("res://comingSoon.gd")
const BonusEvents = preload("res://code/mainGameCode/bonusEvents.gd")

## Preset loadout: a NEW game starts with every floor in the old order (no progress).
## Turn off to start with only the turtle pen, and pick each floor with the + buttons.
## Existing saves keep whatever tower they already have.
@export var usePresetFloors: bool = true

@onready var camera: Camera2D = $Camera2D
@onready var ui: CanvasLayer = $CanvasLayer
@onready var background: Sprite2D = $Background

var saveSystem: Node
var turtleMenus: Node
var floorNavigator: Node
var tower: Node
var planningDocument: Control

func _ready() -> void:
	print("mainGame _ready...")

	saveSystem = SaveSystem.new()
	saveSystem.name = "SaveSystem"
	add_child(saveSystem)

	# Must exist before loadGame(), because loading turtles hooks up their menu buttons.
	turtleMenus = TurtleMenus.new()
	turtleMenus.name = "TurtleMenus"
	add_child(turtleMenus)

	planningDocument = PlanningDocument.new()
	planningDocument.name = "PlanningDocument"
	add_child(planningDocument)

	# Build the floors before anything looks for them (floor navigator, loading).
	tower = Tower.new()
	tower.name = "Tower"
	add_child(tower)
	var saveData: Dictionary = saveSystem.readSaveData()
	tower.buildTower(saveSystem.getTowerLayout(saveData, usePresetFloors))

	floorNavigator = FloorNavigator.new()
	floorNavigator.name = "FloorNavigator"
	floorNavigator.floorLimits = Vector2(tower.currentMaxLevel, tower.getPlanningLevel())
	floorNavigator.camera = camera
	floorNavigator.slider = $CanvasLayer/floorSlider
	floorNavigator.label = $CanvasLayer/floorLabel
	add_child(floorNavigator)
	floorNavigator.floor_changed.connect(ui.updateSpecialHats)
	floorNavigator.floor_changed.connect(closeAllFloorUis)
	ui.updateSpecialHats(floorNavigator.floorLevel)

	# Loads the save AND builds every spot's unlock/add buttons (via updateUiState).
	saveSystem.loadGame(saveData)
	GameManager.hats_changed.connect(saveGame)

	# Occasional clickable bonus events (placeholder seagull) flying across the screen.
	var bonus_events := BonusEvents.new()
	bonus_events.name = "BonusEvents"
	ui.add_child(bonus_events)

	# Autosave every 5 seconds so earned coins aren't lost.
	var autosave := Timer.new()
	autosave.wait_time = 5.0
	autosave.autostart = true
	autosave.timeout.connect(saveGame)
	add_child(autosave)

func _process(_delta: float) -> void:
	# Keep the backdrop centered on the camera so it covers all 100 floors each way.
	if background and camera:
		background.position.y = camera.position.y

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if saveSystem:
			saveSystem.saveGame()

var _save_queued: bool = false

## Other scripts call this (floors, workstations), so it stays here as a shortcut.
## Coalesces multiple save requests in the same frame into a single disk write.
func saveGame() -> void:
	if not saveSystem or _save_queued:
		return
	_save_queued = true
	_flushSaveGame.call_deferred()

func _flushSaveGame() -> void:
	_save_queued = false
	if saveSystem:
		saveSystem.saveGame()

func onClearDataButtonPressed() -> void:
	saveSystem.clearData()

func closeAllFloorUis(_new_floor: int) -> void:
	for f in getFloors():
		if f.has_method("closeUpgradeUi"):
			f.closeUpgradeUi()

# ------------------------------------------------------------ finding floors

func getFloors() -> Array[Node]:
	return get_tree().get_nodes_in_group("floors")

func getTurtlePens() -> Array[Node]:
	return get_tree().get_nodes_in_group("turtlePens")

func getFloorById(id: String) -> Node:
	for f in getFloors():
		if String(f.floor_id) == id:
			return f
	return null

## The floor (or pen) a node is inside of.
func getFloorOf(node: Node) -> Node:
	var n: Node = node
	while n != null:
		if n.is_in_group("floors"):
			return n
		n = n.get_parent()
	return null

	
