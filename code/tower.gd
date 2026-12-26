extends Node

## Builds the tower: which floor type sits on which level.
## Empty levels show a + button and "Floor N"; pressing it opens a list of
## floor types to build there. Lives as a child of the main scene.

## Height of one level in pixels (same as the screen height in project settings).
const LEVEL_HEIGHT: float = 1280.0

## Lowest and highest level of the tower (100 floors each way).
## Level 0 is the turtle pen and is always there, so it can never be empty.
const MIN_LEVEL: int = -100
const MAX_LEVEL: int = 100
const FIXED_LEVEL: int = 0

## Maximum number of copies allowed for each floor type.
const MAX_PER_TYPE: int = 5

## Every floor type you can build.
##   name  = what the player sees in the menu
##   scene = the floor's own scene file
##   node  = node name it gets in the tower (this also makes its save id, so don't change it)
##   grid  = (pens / hat machine) the UI container this floor fills
const FLOOR_TYPES: Dictionary = {
	"turtlePen":      {"name": "Turtle Pen",       "scene": "res://scenes/floors/turtlePen.tscn",       "node": "TURTLE PEN",
		"grid": "CanvasLayer/TurtleUI/File1/scrollTurtles/turtleGrid"},
	"store":        {"name": "Store",         "scene": "res://scenes/floors/store.tscn",        "node": "STORE"},
	"mine":         {"name": "Mine",          "scene": "res://scenes/floors/mine.tscn",         "node": "MINE"},
	"hatMachine":   {"name": "Hat Machine",   "scene": "res://scenes/floors/hatMachine.tscn",   "node": "THE HAT MACHINE",
		"grid": "CanvasLayer/TurtleUI/File2/hatContainer/hatGrid"},
	"pool":         {"name": "Turtle Pool",   "scene": "res://scenes/floors/pool.tscn",         "node": "TURTLE PEN POOL",
		"grid": "CanvasLayer/TurtleUI/File1/scrollSeaTurtles/turtleGrid"},
	"office":       {"name": "Office",        "scene": "res://scenes/floors/office.tscn",       "node": "OFFICE"},
	"beach":        {"name": "Beach",         "scene": "res://scenes/floors/beach.tscn",        "node": "BEACH"},
	"wheatfields":  {"name": "Wheat Fields",  "scene": "res://scenes/floors/wheatfields.tscn",  "node": "WHEATFIELDS"},
	"powerplant":     {"name": "Power Plant",      "scene": "res://scenes/floors/powerplant.tscn",      "node": "POWERPLANT"},
	"pizzaStore":     {"name": "Pizza Store",      "scene": "res://scenes/floors/pizzaStore.tscn",      "node": "PIZZASTORE"},
	"arcade":       {"name": "Arcade",        "scene": "res://scenes/floors/arcade.tscn",       "node": "ARCADE"},
	"greenhouse":     {"name": "Greenhouse",       "scene": "res://scenes/floors/greenhouse.tscn",      "node": "GREENHOUSE"},
	"iceCreamParlor": {"name": "Ice Cream Parlor", "scene": "res://scenes/floors/iceCreamParlour.tscn", "node": "PARLOR"},
	"sushiShop": {"name": "Sushi Shop", "scene": "res://scenes/floors/sushiStore.tscn", "node": "SUSHI SHOP"},
	"harbour": {"name": "Harbour", "scene": "res://scenes/floors/harbour.tscn", "node": "HARBOUR"},
}

## The preset loadout: the tower as it used to be, level -> floor type.
## Used for a new game when usePresetFloors is on (in the Main node's Inspector).
const PRESET_LAYOUT: Dictionary = {
	-3: "arcade",
	-2: "mine",
	-1: "store",
	0: "turtlePen",
	1: "hatMachine",
	2: "pool",
	3: "office",
	4: "beach",
	5: "wheatfields",
	6: "powerplant",
	7: "pizzaStore",
	8: "greenhouse",
	9: "iceCreamParlor",
	10: "sushiShop",
	11: "harbour",
}

## Order the floors sit in the scene tree, which decides what draws on top.
## Same order they had back when they all lived in main.tscn.
const DRAW_ORDER: Array[String] = [
	"turtlePen", "pool", "hatMachine", "mine", "wheatfields", "powerplant",
	"store", "pizzaStore", "office", "beach", "arcade", "greenhouse", "iceCreamParlor", "sushiShop", "harbour"
]

const PLUS_NORMAL_TEXTURE = preload("res://assets/UI/UI-plusButtonWhite.png")
const PLUS_HOVER_TEXTURE = preload("res://assets/UI//UI-plusButtonGrey.png")

@onready var main: Node = get_parent()

var placedFloors: Dictionary = {}   # level -> floor node
var floorTypeAt: Dictionary = {}    # level -> floor type id
var floorIdAt: Dictionary = {}      # level -> unique floor_id (for saving duplicates)
var emptyLevels: Dictionary = {}    # level -> placeholder node
var currentMinLevel: int = -1       # lowest level currently reachable on the slider
var currentMaxLevel: int = 1        # highest level currently reachable on the slider
var buildMenu: PopupMenu = null
var buildMenuLevel: int = 0

# ------------------------------------------------------------ building

## Builds the whole tower at startup.
## layout = level -> type_id (String) or {"type": type_id, "id": floor_id}.
## Always leaves one extra empty unlock floor above the highest built floor
## and one below the lowest built floor (up to MIN_LEVEL / MAX_LEVEL).
func buildTower(layout: Dictionary) -> void:
	# Old saves didn't store level 0 because TURTLE PEN used to live in main.tscn.
	var build_layout: Dictionary = layout.duplicate()
	if not build_layout.has(FIXED_LEVEL):
		build_layout[FIXED_LEVEL] = "turtlePen"
	var levels: Array = build_layout.keys()
	levels.sort()
	for raw_level in levels:
		var level: int = int(raw_level)
		if level < MIN_LEVEL or level > MAX_LEVEL:
			continue
		var entry = build_layout[raw_level]
		var type_id: String = ""
		var saved_id: String = ""
		if entry is Dictionary:
			type_id = String(entry.get("type", ""))
			saved_id = String(entry.get("id", ""))
		else:
			type_id = String(entry)
		if canPlaceType(type_id):
			placeFloor(level, type_id, saved_id)
	refreshAvailableLevels()

## The layout to start with when there's no saved tower.
func getStartingLayout(use_preset: bool) -> Dictionary:
	return PRESET_LAYOUT.duplicate() if use_preset else {FIXED_LEVEL: "turtlePen"}

## One level below the lowest unlockable floor (holds the planning document).
func getPlanningLevel() -> int:
	return currentMinLevel - 1

## Ensures there is always one extra empty unlock floor on each end of the tower
## (within MIN_LEVEL..MAX_LEVEL), and updates the floor slider limits.
func refreshAvailableLevels() -> void:
	var highest_built: int = FIXED_LEVEL
	var lowest_built: int = FIXED_LEVEL
	for level in placedFloors:
		highest_built = maxi(highest_built, level)
		lowest_built = mini(lowest_built, level)

	currentMaxLevel = mini(highest_built + 1, MAX_LEVEL)
	currentMinLevel = maxi(lowest_built - 1, MIN_LEVEL)

	for level in range(currentMinLevel, currentMaxLevel + 1):
		if level == FIXED_LEVEL or placedFloors.has(level) or emptyLevels.has(level):
			continue
		showEmptyLevel(level)

	updateEmptyLevelCosts()

	var clear_btn: Control = main.get_node_or_null("clearDataButton")
	if clear_btn:
		clear_btn.position.y = -LEVEL_HEIGHT * currentMinLevel + 980.0
		clear_btn.z_index = 20

	if main and main.planningDocument != null:
		main.planningDocument.moveToLevel(getPlanningLevel())

	if main and main.floorNavigator != null:
		main.floorNavigator.setFloorLimits(getPlanningLevel(), currentMaxLevel)

## Puts a floor of this type on this level and returns it.
func placeFloor(level: int, type_id: String, saved_id: String = "") -> Node:
	var info: Dictionary = FLOOR_TYPES[type_id]
	var scene: PackedScene = load(info["scene"])
	var floor_node: Control = scene.instantiate()  # every floor scene's top node is a Control
	var chosen_id: String = pickFloorId(info["node"], saved_id)
	var base_id: String = String(info["node"]).to_snake_case()
	floor_node.name = info["node"] if chosen_id == base_id else "%s_%s" % [info["node"], chosen_id.trim_prefix(base_id + "_")]
	if "floor_id" in floor_node:
		floor_node.floor_id = chosen_id
	# Place at an exact multiple of LEVEL_HEIGHT BEFORE entering the tree,
	# because some floors remember positions in their _ready().
	floor_node.position.y = -LEVEL_HEIGHT * level
	if "floorNumber" in floor_node:
		floor_node.floorNumber = level
	if info.has("grid"):
		floor_node.grid = main.get_node(info["grid"])
	main.add_child(floor_node)
	placedFloors[level] = floor_node
	floorTypeAt[level] = type_id
	floorIdAt[level] = chosen_id
	sortFloors()
	return floor_node

func pickFloorId(base_node_name: String, saved_id: String = "") -> String:
	var base_id: String = base_node_name.to_snake_case()
	if saved_id != "" and not isFloorIdUsed(saved_id):
		return saved_id
	if not isFloorIdUsed(base_id):
		return base_id
	var n: int = 2
	while isFloorIdUsed("%s_%d" % [base_id, n]):
		n += 1
	return "%s_%d" % [base_id, n]

func isFloorIdUsed(id: String) -> bool:
	return floorIdAt.values().has(id)

## Keeps the floors in DRAW_ORDER, right after Background.
func sortFloors() -> void:
	var index: int = main.get_node("Background").get_index() + 1
	for type_id in DRAW_ORDER:
		for level in floorTypeAt:
			if floorTypeAt[level] == type_id:
				main.move_child(placedFloors[level], index)
				index += 1

func countOfType(type_id: String) -> int:
	var count: int = 0
	for level in floorTypeAt:
		if floorTypeAt[level] == type_id:
			count += 1
	return count

func canPlaceType(type_id: String) -> bool:
	return FLOOR_TYPES.has(type_id) and countOfType(type_id) < MAX_PER_TYPE

## Floor types that haven't reached MAX_PER_TYPE yet.
func getAvailableTypes() -> Array[String]:
	var out: Array[String] = []
	for type_id in FLOOR_TYPES:
		if canPlaceType(type_id):
			out.append(type_id)
	return out

# ------------------------------------------------------------ empty levels

## Cost to buy the next floor: 10 * (2 ^ floors_owned), starting at 1 (level 0's Turtle Pen).
func getNextFloorCost() -> float:
	var floors_owned: int = maxi(1, placedFloors.size())
	return 10.0 * pow(2.0, float(floors_owned))

func updateEmptyLevelCosts() -> void:
	var cost_text: String = "Cost: $%s" % GameManager.coinCount(getNextFloorCost())
	for level in emptyLevels:
		var holder: Control = emptyLevels[level]
		if is_instance_valid(holder):
			var cost_label: Label = holder.get_node_or_null("CostLabel")
			if cost_label:
				cost_label.text = cost_text

## Shows "Floor N", its cost, and a + button on a level that has no floor yet.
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

	var cost_label := Label.new()
	cost_label.name = "CostLabel"
	cost_label.text = "Cost: $%s" % GameManager.coinCount(getNextFloorCost())
	cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_label.size = Vector2(720, 60)
	cost_label.position = Vector2(0, 790)
	cost_label.add_theme_font_size_override("font_size", 40)
	cost_label.add_theme_color_override("font_color", Color.BLACK)
	cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(cost_label)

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
		buildMenu.add_item("All floor types are maxed out!", 9999)
		buildMenu.set_item_disabled(0, true)
	for i in types.size():
		var type_id: String = types[i]
		var used: int = countOfType(type_id)
		var text: String = "%s (%d/%d)" % [FLOOR_TYPES[type_id]["name"], used, MAX_PER_TYPE]
		buildMenu.add_item(text, i)
		buildMenu.set_item_metadata(i, type_id)
	main.turtleMenus.popupAtMouse(buildMenu)

func onBuildMenuChosen(id: int) -> void:
	if id == 9999:
		return
	var type_id: String = buildMenu.get_item_metadata(buildMenu.get_item_index(id))
	buildFloor(buildMenuLevel, type_id)

## Builds a floor on an empty level while the game is running.
func buildFloor(level: int, type_id: String) -> void:
	if placedFloors.has(level) or not canPlaceType(type_id):
		return
	var cost: float = getNextFloorCost()
	if not GameManager.spendCoins(cost):
		GameManager.spawnNopeLabel("Not enough coins! Need $%s" % GameManager.coinCount(cost))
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
	refreshAvailableLevels()
	main.ui.updateSpecialHats(main.floorNavigator.floorLevel)
	main.saveGame()

# ------------------------------------------------------------ save / load

## level -> {"type": type_id, "id": floor_id}, with levels as text for JSON.
func getSaveData() -> Dictionary:
	var out: Dictionary = {}
	for level in floorTypeAt:
		out[str(level)] = {
			"type": floorTypeAt[level],
			"id": floorIdAt.get(level, ""),
		}
	return out

## Turns saved tower data back into level -> entry (supports old string format too).
func layoutFromSave(data: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key in data:
		var val = data[key]
		if val is Dictionary:
			out[int(key)] = {
				"type": String(val.get("type", "")),
				"id": String(val.get("id", "")),
			}
		else:
			out[int(key)] = String(val)
	return out
