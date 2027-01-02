extends Control

@onready var spinner: TextureButton = $spinner
@onready var prizeBall: TextureButton = $HatMachinePrizeBall
@onready var hatCoinLabel: Label = $TheHatMachineCoins
var pressedAmount = 0
var isHolding: bool = false
var prize: bool = false
var prizeNo: int = -1
@export var hatCost = 1


@onready var balls: Array[Sprite2D] = [
	$HatMachineBall,
	$HatMachineBall2,
	$HatMachineBall3,
	$HatMachineBall4,
	$HatMachineBall5,
	$HatMachineBall6,
	$HatMachineBall7
]
var hat_scroll: Control = null
var grid: GridContainer = null

var hats = GameManager.hats
var hatsCentered = GameManager.hatsCentered
var numHats = GameManager.numHats
var hatNames = GameManager.hatNames

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if grid == null and get_tree().current_scene:
		grid = get_tree().current_scene.get_node_or_null("CanvasLayer/TurtleUI/File2/hatContainer/hatGrid")
	if grid != null:
		hat_scroll = grid.get_parent()
	for ball in balls:
		ball.rotation_degrees = randi_range(1, 360)
	spinner.rotation_degrees = 0
	GameManager.hats_changed.connect(rebuildHatGrid)
	rebuildHatGrid()

var _last_hat_coins: int = -1

# Called every frame. 'delta' is the elapsed time since the previous frame. wh
func _process(delta: float) -> void:
	if GameManager.hat_coins != _last_hat_coins:
		_last_hat_coins = GameManager.hat_coins
		hatCoinLabel.text = "HAT COINS: %d" % _last_hat_coins
	if prize and isHolding: 
		return
		
	elif isHolding:
		spinner.rotation_degrees += 3
		for ball in balls:
			ball.rotation_degrees +=1
		if spinner.rotation_degrees > 355 and GameManager.spendHatCoins(hatCost):
			spinner.rotation_degrees = 0
			prizeBall.visible = true
			prizeNo = GameManager.getRandomHatId(hatsCentered.size())
			# makes the invisible 
			$HatMachinePrizeBall/HatPrize.texture = hatsCentered[prizeNo]			
			prize = true
			# Magic hats are counted in GameManager.addHat() it adds to the global multiplier a 1.1x increase to all moneys
		
func onSpinnerButtonDown() -> void:
	if prize:
		return
	if GameManager.hat_coins > 0:
		isHolding = true
	elif not has_node("NotEnoughCoinsLabel"):
		spawnNotEnoughCoinsLabel()

func onSpinnerButtonUp() -> void:
	isHolding = false
		
func onHatMachinePrizeBallPressed() -> void:
	prizeBall.visible = false
	prize = false
	if prizeNo >= 0:
		GameManager.addHat(prizeNo)
	
func addHatIconToGrid(hat_id: int) -> void:
	var item_container: VBoxContainer = VBoxContainer.new()
	item_container.alignment = BoxContainer.ALIGNMENT_CENTER

	var button: TextureButton = TextureButton.new()
	button.texture_normal = hatsCentered[hat_id]
	button.custom_minimum_size = Vector2(80, 80)
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED

	var status_label: Label = Label.new()
	status_label.text = getHatName(hat_id)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", Color.BLACK)
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	var cell_w: float = getCellWidth()
	button.custom_minimum_size = Vector2(cell_w * 0.75, cell_w * 0.75)
	status_label.custom_minimum_size = Vector2(cell_w, 0)
	item_container.custom_minimum_size = Vector2(cell_w, 0)
	
	item_container.add_child(button)
	item_container.add_child(status_label)
	grid.add_child(item_container)
	
func getCellWidth() -> float:
	var sep: int = grid.get_theme_constant("h_separation")
	var available: float = hat_scroll.size.x - 20  # leave room for the vertical scrollbar
	return floor((available - sep * (grid.columns - 1)) / grid.columns)
	
func spawnNotEnoughCoinsLabel() -> void:
	GameManager.spawnFloatingLabel(self, "Not enough hat coins!", Vector2(450, -450), Color.BLACK, 25, "NotEnoughCoinsLabel")

func getHatName(hat_id: int) -> String:
	if hat_id < GameManager.hatNames.size():
		return GameManager.hatNames[hat_id]
	# Fallback: use the texture's file name, e.g. "res://hats/top_hat.png" -> "Top Hat"
	var tex: Texture2D = hatsCentered[hat_id]
	return tex.resource_path.get_file().get_basename().capitalize()

var _rebuild_queued: bool = false

func rebuildHatGrid() -> void:
	if grid == null or _rebuild_queued:
		return
	_rebuild_queued = true
	_doRebuildHatGrid.call_deferred()

func _doRebuildHatGrid() -> void:
	_rebuild_queued = false
	if grid == null:
		return
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	for hat_id in GameManager.owned_hats:
		if hat_id >= 0 and hat_id < hatsCentered.size():
			addHatIconToGrid(hat_id)

	
