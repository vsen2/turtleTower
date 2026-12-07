extends Node

## Builds the tower: which floor type sits on which level.
## Empty levels show a + button and "Floor N"; pressing it opens a list of
## floor types to build there. Lives as a child of the main scene.

## Height of one level in pixels (same as the screen height in project settings).
const LEVEL_HEIGHT: float = 1280.0

## Lowest and highest level of the tower. Level 0 is the turtle pen and is
## always there, so it can never be empty.
const MIN_LEVEL: int = -3
const MAX_LEVEL: int = 8
const FIXED_LEVEL: int = 0

## Every floor type you can build.
##   name  = what the player sees in the menu
##   scene = the floor's own scene file
##   node  = node name it gets in the tower (this also makes its save id, so don't change it)
##   grid  = (pens only) the turtle list in the UI that this pen fills
const FLOOR_TYPES: Dictionary = {
	"store":        {"name": "Store",         "scene": "res://scenes/floors/store.tscn",        "node": "STORE"},
	"mine":         {"name": "Mine",          "scene": "res://scenes/floors/mine.tscn",         "node": "MINE"},
	"hatMachine":   {"name": "Hat Machine",   "scene": "res://scenes/floors/hatMachine.tscn",   "node": "THE HAT MACHINE",
		"grid": "CanvasLayer/TurtleUI/File2/hatContainer/hatGrid"},
	"pool":         {"name": "Turtle Pool",   "scene": "res://scenes/floors/pool.tscn",         "node": "TURTLE PEN POOL",
		"grid": "CanvasLayer/TurtleUI/File1/scrollSeaTurtles/turtleGrid"},
	"office":       {"name": "Office",        "scene": "res://scenes/floors/office.tscn",       "node": "OFFICE"},
	"beach":        {"name": "Beach",         "scene": "res://scenes/floors/beach.tscn",        "node": "BEACH"},
	"wheatfields":  {"name": "Wheat Fields",  "scene": "res://scenes/floors/wheatfields.tscn",  "node": "WHEATFIELDS"},
	"powerplant":   {"name": "Power Plant",   "scene": "res://scenes/floors/powerplant.tscn",   "node": "POWERPLANT"},
	"mailDelivery": {"name": "Mail Delivery", "scene": "res://scenes/floors/mailDelivery.tscn", "node": "MAILDELIVERY"},
	"pizzaStore":   {"name": "Pizza Store",   "scene": "res://scenes/floors/pizzaStore.tscn",   "node": "PIZZASTORE"},
}

## The preset loadout: the tower as it used to be, level -> floor type.
## Used for a new game when usePresetFloors is on (in the Main node's Inspector).
const PRESET_LAYOUT: Dictionary = {
	-2: "mine",
	-1: "store",
	1: "hatMachine",
	2: "pool",
	3: "office",
	4: "beach",
	5: "wheatfields",
	6: "powerplant",
	7: "mailDelivery",
	8: "pizzaStore",
}

## Order the floors sit in the scene tree, which decides what draws on top.
## Same order they had back when they all lived in main.tscn.
const DRAW_ORDER: Array[String] = [
	"pool", "hatMachine", "mine", "wheatfields", "powerplant",
	"store", "pizzaStore", "office", "beach", "mailDelivery",
]

const PLUS_NORMAL_TEXTURE = preload("res://assets/UI-plusButtonWhite.png")
const PLUS_HOVER_TEXTURE = preload("res://assets/UI-plusButtonGrey.png")

@onready var main: Node = get_parent()

var placedFloors: Dictionary = {}   # level -> floor node
var floorTypeAt: Dictionary = {}    # level -> floor type id
var emptyLevels: Dictionary = {}    # level -> placeholder node
var buildMenu: PopupMenu = null
var buildMenuLevel: int = 0

# ------------------------------------------------------------ building

## Builds the whole tower at startup.
## layout = level -> floor type id. Levels not in it start empty.
func buildTower(layout: Dictionary) -> void:
	for level in range(MIN_LEVEL, MAX_LEVEL + 1):
		if level == FIXED_LEVEL:
			continue
		var type_id: String = String(layout.get(level, ""))
		if FLOOR_TYPES.has(type_id) and not isTypePlaced(type_id):
			placeFloor(level, type_id)
		else:
			showEmptyLevel(level)

## The layout to start with when there's no saved tower.
func getStartingLayout(use_preset: bool) -> Dictionary:
	return PRESET_LAYOUT.duplicate() if use_preset else {}

## Puts a floor of this type on this level and returns it.
func placeFloor(level: int, type_id: String) -> Node:
	var info: Dictionary = FLOOR_TYPES[type_id]
	var scene: PackedScene = load(info["scene"])
	var floor_node: Control = scene.instantiate()  # every floor scene's top node is a Control
	floor_node.name = info["node"]
	# Move it up to its level BEFORE it enters the tree, because some floors
	# remember positions in their _ready().
	floor_node.position.y -= LEVEL_HEIGHT * level
	if "floorNumber" in floor_node:
		floor_node.floorNumber = level
	if info.has("grid"):
		floor_node.grid = main.get_node(info["grid"])
	main.add_child(floor_node)
	placedFloors[level] = floor_node
	floorTypeAt[level] = type_id
	sortFloors()
	return floor_node

## Keeps the floors in DRAW_ORDER, right after the turtle pen.
func sortFloors() -> void:
	var index: int = main.get_node("TURTLE PEN").get_index() + 1
	for type_id in DRAW_ORDER:
		for level in floorTypeAt:
			if floorTypeAt[level] == type_id:
				main.move_child(placedFloors[level], index)
				index += 1

func isTypePlaced(type_id: String) -> bool:
	return floorTypeAt.values().has(type_id)

## Floor types that haven't been built anywhere yet.
func getAvailableTypes() -> Array[String]:
	var out: Array[String] = []
	for type_id in FLOOR_TYPES:
		if not isTypePlaced(type_id):
			out.append(type_id)
	return out

# ------------------------------------------------------------ empty levels

## Shows "Floor N" and a + button on a level that has no floor yet.
func showEmptyLevel(level: int) -> void:
	var holder := Control.new()
	holder.name = "EmptyFloor%d" % level
	holder.position = Vector2(0, -LEVEL_HEIGHT * level)
	holder.size = Vector2(720, LEVEL_HEIGHT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE  # let the mouse wheel through

	var label := Label.new()
	label.text = "Floor %d" % level
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(720, 100)
	label.position = Vector2(0, 700)
	label.add_theme_font_size_override("font_size", 64)
	label.add_theme_color_override("font_color", Color.BLACK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(label)

	var plus := TextureButton.new()
	plus.texture_normal = PLUS_NORMAL_TEXTURE
	plus.texture_hover = PLUS_HOVER_TEXTURE
	plus.ignore_texture_size = true
	plus.stretch_mode = TextureButton.STRETCH_SCALE
	plus.custom_minimum_size = Vector2(160, 160)
	plus.size = Vector2(160, 160)
	plus.position = Vector2(280, 520)
	plus.pressed.connect(openBuildMenu.bind(level))
	holder.add_child(plus)

	main.add_child(holder)
	emptyLevels[level] = holder

## Opens the list of floor types for an empty level.
func openBuildMenu(level: int) -> void:
	if buildMenu == null:
		buildMenu = PopupMenu.new()
		add_child(buildMenu)
		buildMenu.id_pressed.connect(onBuildMenuChosen)
	buildMenu.clear()
	buildMenuLevel = level
	var types: Array[String] = getAvailableTypes()
	if types.is_empty():
		buildMenu.add_item("Every floor type is already built!", 9999)
		buildMenu.set_item_disabled(0, true)
	for i in types.size():
		buildMenu.add_item(FLOOR_TYPES[types[i]]["name"], i)
		buildMenu.set_item_metadata(i, types[i])
	main.turtleMenus.popupAtMouse(buildMenu)

func onBuildMenuChosen(id: int) -> void:
	if id == 9999:
		return
	var type_id: String = buildMenu.get_item_metadata(buildMenu.get_item_index(id))
	buildFloor(buildMenuLevel, type_id)

## Builds a floor on an empty level while the game is running.
func buildFloor(level: int, type_id: String) -> void:
	if placedFloors.has(level) or isTypePlaced(type_id):
		return
	if emptyLevels.has(level):
		emptyLevels[level].queue_free()
		emptyLevels.erase(level)
	var floor_node: Node = placeFloor(level, type_id)
	# Give its workstations their unlock buttons (loading does this at startup).
	if floor_node.has_method("getSpots"):
		for spot in floor_node.getSpots():
			if spot.has_method("updateUiState"):
				spot.updateUiState()
	main.ui.updateSpecialHats(main.floorNavigator.floorLevel)
	main.saveGame()

# ------------------------------------------------------------ save / load

## level -> floor type id, with the levels as text so it fits in JSON.
func getSaveData() -> Dictionary:
	var out: Dictionary = {}
	for level in floorTypeAt:
		out[str(level)] = floorTypeAt[level]
	return out

## Turns saved tower data back into level -> floor type id.
func layoutFromSave(data: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key in data:
		out[int(key)] = String(data[key])
	return out
