extends Node

## The pop-up menus for turtles: give a job, send back to pen, give a hat.
## Lives as a child of the main scene.

enum TurtleAction { JOB, PEN, HAT }

var pending_spot: Node = null   # set when a spot's + button was pressed
var menu_turtle: Node = null    # the turtle the open menu is about 
var turtle_menu: PopupMenu = null
var hat_menu: PopupMenu = null
var floor_chooser: PopupMenu = null

@onready var main: Node = get_parent()

## Called by a spot's + button: open the turtle list so the player can pick a worker.
func beginSpotAssignment(spot: Node) -> void:
	pending_spot = spot
	main.ui.showTurtleUi()
	# Open the right list straight away (sea turtles for the beach, etc.) 
	var floor_node: Node = main.getFloorOf(spot)
	if floor_node != null and floor_node.turtleType == "sea":
		main.ui.onSeaTurtleScrollPressed()

## The kind of turtle this is ("basic", "sea"...), taken from the pen it lives in.
func getTurtleType(turtle: Node) -> String:
	var pen: Node = main.getFloorOf(turtle)
	return pen.turtleType if pen != null else ""

## True if this turtle is allowed to work on this floor.
## A floor with no turtleType set lets any turtle work there.
func canWorkOn(turtle: Node, floor_node: Node) -> bool:
	if floor_node == null or floor_node.turtleType == "":
		return true
	return getTurtleType(turtle) == floor_node.turtleType

## Called when a turtle's icon in the turtle list is clicked.
func onTurtleIconSelected(turtle: Node) -> void:
	if not is_instance_valid(turtle):
		return
	# Came here from a spot's + button: send this turtle straight there.
	if is_instance_valid(pending_spot) and not pending_spot.hasWorker:
		var spot_floor: Node = main.getFloorOf(pending_spot)
		if not canWorkOn(turtle, spot_floor):
			GameManager.spawnNopeLabel("Only %s turtles can work here!" % spot_floor.turtleType)
			return
		assignTurtleToSpot(turtle, pending_spot)
		pending_spot = null
		main.ui.turtleUI.visible = false
		main.saveGame()
		return
	showTurtleMenu(turtle)

# shows the turtl menu for when you click on a turtle in the turtl emenu
# shows options for different things
# options include move, put him back in the pen, and remove or add hat
func showTurtleMenu(turtle: Node) -> void:
	if turtle_menu == null:
		turtle_menu = PopupMenu.new()
		add_child(turtle_menu)
		turtle_menu.id_pressed.connect(onTurtleMenuChosen)
	turtle_menu.clear()
	menu_turtle = turtle
	if turtle.is_assigned_to_store:
		turtle_menu.add_item("Switch job", TurtleAction.JOB)
		turtle_menu.add_item("Send back to pen", TurtleAction.PEN)
	else:
		turtle_menu.add_item("Give a job", TurtleAction.JOB)
	turtle_menu.add_item("Give a hat", TurtleAction.HAT)
	popupAtMouse(turtle_menu)

# happens when you click the turtle menu and does the option you picked
func onTurtleMenuChosen(id: int) -> void:
	var turtle: Node = menu_turtle
	if not is_instance_valid(turtle):
		return
	match id:
		# shows the turtle jobs available
		TurtleAction.JOB:
			showFloorChooser.call_deferred(turtle)
		# sends the turtle back to its pen where it came from
		TurtleAction.PEN:
			sendTurtleToPen(turtle)
			main.saveGame()
		# opens the hat menu so you can pick a hat if you have any
		TurtleAction.HAT:
			showHatMenu.call_deferred(turtle)

# ------------------------------------------------------------ jobs

func assignTurtleToSpot(turtle: Node, spot: Node) -> void:
	var floor_node: Node = main.getFloorOf(spot)
	if floor_node == null:
		return
	var index: int = floor_node.getSpotIndex(spot)
	var target: Vector2 = floor_node.getWorkerPosition(spot)
	turtle.sendToStation(target, String(floor_node.floor_id), index, spot, floor_node.worker_flip)
	spot.hasWorker = true

func assignTurtleToFloor(turtle: Node, floor_node: Node) -> void:
	var free: Array = floor_node.getFreeSpots()
	if free.is_empty():
		print("No free spots on ", floor_node.floor_id)
		return
	assignTurtleToSpot(turtle, free[0])

func showFloorChooser(turtle: Node) -> void:
	if floor_chooser == null:
		floor_chooser = PopupMenu.new()
		add_child(floor_chooser)
		floor_chooser.id_pressed.connect(onFloorChosen)
	floor_chooser.clear()
	var idx: int = 0
	for floor_node in main.getFloors():
		if not canWorkOn(turtle, floor_node):
			continue
		var free: Array = floor_node.getFreeSpots()
		if free.is_empty():
			continue
		floor_chooser.add_item("%s (%d free)" % [String(floor_node.floor_id).capitalize(), free.size()], idx)
		floor_chooser.set_item_metadata(idx, floor_node)
		idx += 1
	if idx == 0:
		floor_chooser.add_item("No free spots - unlock one first!", 9999)
		floor_chooser.set_item_disabled(0, true)
	floor_chooser.set_meta("turtle", turtle)
	popupAtMouse(floor_chooser)

func onFloorChosen(id: int) -> void:
	var turtle = floor_chooser.get_meta("turtle")
	var floor_node = floor_chooser.get_item_metadata(id)
	if is_instance_valid(turtle) and floor_node != null:
		assignTurtleToFloor(turtle, floor_node)
		main.saveGame()

## Turtles are children of the pen they were bought in, so that's their home.
func sendTurtleToPen(turtle: Node) -> void:
	var pen: Node = main.getFloorOf(turtle)
	if pen == null or not pen.has_method("getPenBounds"):
		print("sendTurtleToPen: couldn't find the turtle's pen")
		return
	var penBounds: Rect2 = pen.getPenBounds()
	turtle.returnToPen(penBounds)
	turtle.global_position = pen.randomPointIn(penBounds)

# ------------------------------------------------------------ hats

func showHatMenu(turtle: Node) -> void:
	if hat_menu == null:
		hat_menu = PopupMenu.new()
		hat_menu.add_theme_constant_override("icon_max_width", 40)
		add_child(hat_menu)
		hat_menu.id_pressed.connect(onHatChosen)
	hat_menu.clear()
	menu_turtle = turtle

	# Count how many of each hat you own.
	var counts: Dictionary = {}
	for hat_id in GameManager.owned_hats:
		counts[hat_id] = counts.get(hat_id, 0) + 1

	if counts.is_empty():
		hat_menu.add_item("No hats yet - try the Hat Machine!", 9999)
		hat_menu.set_item_disabled(0, true)
	else:
		var ids: Array = counts.keys()
		ids.sort()
		for hat_id in ids:
			var label: String = "Hat %d" % hat_id
			if hat_id < GameManager.hatNames.size():
				label = GameManager.hatNames[hat_id]
			if counts[hat_id] > 1:
				label += " (x%d)" % counts[hat_id]
			hat_menu.add_icon_item(GameManager.hatsCentered[hat_id], label, hat_id)
	popupAtMouse(hat_menu)

func onHatChosen(hat_id: int) -> void:
	var turtle: Node = menu_turtle
	if not is_instance_valid(turtle):
		return
	var old_hat: int = turtle.random_hat
	var had_hat: bool = old_hat >= 0 and old_hat < GameManager.hats.size() and turtle.turtleHat != null and turtle.turtleHat.visible and turtle.turtleHat.texture != null
	if had_hat and hat_id == old_hat:
		return  # already wearing that exact hat
	if not GameManager.removeHat(hat_id):
		return
	turtle.setHat(hat_id, true)
	if had_hat:
		GameManager.addHat(old_hat)  # return the old hat to the hat pile
	main.saveGame()

func popupAtMouse(menu: PopupMenu) -> void:
	menu.reset_size()
	menu.position = Vector2i(get_viewport().get_mouse_position())
	menu.popup()
