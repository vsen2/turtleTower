extends Sprite2D

@export var baseCost: int 
@onready var unlockCostMultiplier = get_parent().getDifficulty()
@onready var buttonOffset = get_parent().getButtonOffset()

@export var spot_id: String = ""
@export var unlocked: bool = false
@export var hasWorker: bool = false:
	
	
	set(value):
		hasWorker = value
		if not value:
			worker = null
		if is_node_ready():
			refresh()
			updateUiState()  # show/hide the + button whenever a worker comes or goes
			if get_parent() and get_parent().has_method("updateHatMultiplierLabel"):
				get_parent().updateHatMultiplierLabel()
	
## The turtle working here right now (null if nobody).
## Move it around from a station script, e.g. worker.global_position.x -= 2
var worker: Node2D = null
## Screen layer for the worker while it works here. -1 = keep its normal layer.
var workerZIndex: int = -1

var unlockButton: TextureButton
var addButton: TextureButton
var unlockCost
var unlockCostLabel: Label
	
const BUTTON_NORMAL_TEXTURE = preload("res://assets/UI/UI-plusButtonWhite.png")
const BUTTON_HOVER_TEXTURE = preload("res://assets/UI/UI-plusButtonGrey.png")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	unlockCost = (baseCost*unlockCostMultiplier)

func createUnlockButton() -> void:
	unlockButton = TextureButton.new()
	unlockButton.texture_normal = BUTTON_NORMAL_TEXTURE
	unlockButton.texture_hover = BUTTON_HOVER_TEXTURE
	unlockButton.z_index = 19
	unlockButton.top_level = true
	unlockButton.ignore_texture_size = true
	unlockButton.stretch_mode = TextureButton.STRETCH_SCALE
	unlockButton.custom_minimum_size = Vector2(100, 100)
	unlockButton.size = Vector2(100, 100) 
	add_child(unlockButton)
	unlockButton.global_position = (global_position + buttonOffset)
	#print("globalpos" + str(global_position) + " " + str(buttonOffset)) 
	
	unlockButton.pressed.connect(onSpotPlusPressed)
	if get_parent() and get_parent().has_method("isUpgradeUiOpen") and get_parent().isUpgradeUiOpen():
		setButtonsBlocked(true)
	
func createAddButton() -> void:
	addButton = TextureButton.new()
	addButton.texture_normal = BUTTON_NORMAL_TEXTURE
	addButton.texture_hover = BUTTON_HOVER_TEXTURE 
	addButton.z_index = 19
	addButton.top_level = true
	addButton.ignore_texture_size = true
	addButton.stretch_mode = TextureButton.STRETCH_SCALE
	addButton.custom_minimum_size = Vector2(60, 60)
	addButton.size = Vector2(60, 60)
	add_child(addButton)
	addButton.global_position = (global_position + buttonOffset + Vector2(30,30))
	
	addButton.pressed.connect(onSpotPlusPressed)
	if get_parent() and get_parent().has_method("isUpgradeUiOpen") and get_parent().isUpgradeUiOpen():
		setButtonsBlocked(true)

func setButtonsBlocked(blocked: bool) -> void:
	var filter: Control.MouseFilter = Control.MOUSE_FILTER_IGNORE if blocked else Control.MOUSE_FILTER_STOP
	if is_instance_valid(unlockButton):
		unlockButton.mouse_filter = filter
		unlockButton.disabled = blocked
	if is_instance_valid(addButton):
		addButton.mouse_filter = filter
		addButton.disabled = blocked
	
func onSpotPlusPressed() -> void:
	var main: Node = get_tree().current_scene
	if is_instance_valid(unlockButton) and GameManager.spendCoins(unlockCost):
		unlockButton.queue_free()
		unlockButton = null
		unlockCostLabel.queue_free()
		unlockCostLabel = null
		unlocked = true
		modulate = Color.WHITE
		refresh()
		updateUiState()  # swap the unlock button for the add-worker button
		# Save right away so the unlock isn't lost if no turtle gets assigned
		if main and main.has_method("saveGame"):
			main.saveGame()
		if main and main.get("turtleMenus"):
			main.turtleMenus.beginSpotAssignment(self)
	elif is_instance_valid(addButton):
		# Keep the button until a turtle is actually assigned;
		# the hasWorker setter removes it then.
		if main and main.get("turtleMenus"):
			main.turtleMenus.beginSpotAssignment(self)

## Override in spots that change how they look when unlocked (desks, trees).
func refresh() -> void:
	pass

func updateUiState() -> void:
	if unlocked:
		modulate = Color.WHITE
		if is_instance_valid(unlockButton):
			unlockButton.queue_free()
			unlockButton = null
		if is_instance_valid(unlockCostLabel):
			unlockCostLabel.queue_free()
			unlockCostLabel = null
		if hasWorker:
			if is_instance_valid(addButton):
				addButton.queue_free()
				addButton = null
		elif not is_instance_valid(addButton):
			createAddButton()
	else:
		if not is_instance_valid(unlockButton):
			# print("yes")
			createUnlockButton()
		if not is_instance_valid(unlockCostLabel):
			# print("no")
			createUnlockCostLabel()
			
func createUnlockCostLabel() -> void: # creates an unlock cost label
	# first it instantiates a new label
	unlockCostLabel = Label.new() 
	unlockCostLabel.name = "unlockCostLabel"
	unlockCostLabel.text = "Cost: %s" % GameManager.coinCount(unlockCost)
	unlockCostLabel.top_level = true
	unlockCostLabel.global_position.x = global_position.x + buttonOffset.x + 2
	unlockCostLabel.global_position.y = global_position.y + buttonOffset.y - 40
	unlockCostLabel.z_index = 100
	unlockCostLabel.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 1.0)) # color
	unlockCostLabel.add_theme_font_size_override("font_size", 25)

	unlockButton.add_child(unlockCostLabel)
	
func getSpotSaveData() -> Dictionary:
	# saves data to the main file then
	return {"spot_id": spot_id, "unlocked": unlocked, "has_worker": hasWorker} ## code code coed dioajdfoifjasoupjhgfoia

func loadSpotSaveData(data: Dictionary) -> void:
	unlocked = bool(data.get("unlocked", false))
	hasWorker = bool(data.get("has_worker", false))
	# Update how the spot looks now that we know if it's unlocked
	# (otherwise it stays grey from when _ready() ran with unlocked = false).
	if is_node_ready():
		refresh()
		updateUiState()
	
