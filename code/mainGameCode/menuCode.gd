extends CanvasLayer

## The on-screen UI: coin counter, shop, and the turtle menu with its tabs (files).

var hatCoinCost: int = 100

@onready var shopUI: Control = $ShopUI
@onready var turtleUI: Control = $TurtleUI
@onready var hatCoin: Label = $ShopUI/Item1/hatCoin
@onready var hatCost: Label = $ShopUI/Item1/cost
@onready var turtleCoinsLabel: Label = $turtleCoins

@onready var turtleFile1: Sprite2D = $TurtleUI/File1
@onready var turtleFile2: Sprite2D = $TurtleUI/File2
@onready var turtleFile3: Sprite2D = $TurtleUI/File3

@onready var menu: Sprite2D = $menu
@onready var globalMulti: Label = $menu/globalMultiplierLabel

@onready var hatSpace1: Sprite2D = $menu/featuredHat1
@onready var hatSpace2: Sprite2D = $menu/featuredHat2
@onready var hatSpace3: Sprite2D = $menu/featuredHat3

@onready var allHatsScroll: ScrollContainer = $menu/showAllHats/hatBox/ScrollContainer
@onready var allHatsGrid: GridContainer = $menu/showAllHats/hatBox/ScrollContainer/GridContainer

var floorNumber

func _ready() -> void:
	hatCoin.text = "Hat Coins: %d" % GameManager.hat_coins
	hatCost.text = "COST: %d" % hatCoinCost
	
	GameManager.coins_spent.connect(spawnSpentCoinsLabel)
	GameManager.coins_changed.connect(_onCoinsChanged)
	GameManager.hats_changed.connect(_updateGlobalMultiLabel)
	_onCoinsChanged(GameManager.turtle_coins)
	_updateGlobalMultiLabel()
	populateAllHatsGrid()

func getFloorByNumber(number: int) -> Node:
	for f in get_parent().getFloors():
		if f.floorNumber == number:
			return f
	return null
	
func updateSpecialHats(new_floor: int) -> void:
	var floor_node: Node = getFloorByNumber(new_floor)
	if floor_node == null or not "floorSpecialHats" in floor_node or floor_node.floorSpecialHats.size() < 3:
		return
	hatSpace1.texture = GameManager.hatsCentered[floor_node.floorSpecialHats[0]]
	hatSpace2.texture = GameManager.hatsCentered[floor_node.floorSpecialHats[1]]
	hatSpace3.texture = GameManager.hatsCentered[floor_node.floorSpecialHats[2]]

func _onCoinsChanged(new_amount: float) -> void:
	turtleCoinsLabel.text = "Turtle Coins: " + GameManager.coinCount(new_amount)

func _updateGlobalMultiLabel() -> void:
	globalMulti.text = "Global Multiplier: %.2fx" % GameManager.getGlobalMultiplier()
	

func spawnSpentCoinsLabel(coins: float) -> void:
	# Same layer as the coin counter so it stays on screen.
	var pos: Vector2 = turtleCoinsLabel.position + Vector2(turtleCoinsLabel.size.x + 5, 0)
	GameManager.spawnFloatingLabel(self, "-" + GameManager.coinCount(coins), pos,
		Color(1.0, 0.26, 0.201, 1.0), 15, "SpentMoney")

# ------------------------------------------------------------ shop code code coed 

func onXButtonPressed() -> void:
	shopUI.visible = false
	turtleUI.visible = false

func onShopPressed() -> void:
	shopUI.visible = not shopUI.visible
	turtleUI.visible = false

func onBuyPressed() -> void:
	if GameManager.spendCoins(hatCoinCost):
		GameManager.hat_coins += 1
		print(GameManager.hat_coins)
		hatCoin.text = "Hat Coins: %d" % GameManager.hat_coins
		hatCost.text = "COST: " + GameManager.coinCount(hatCoinCost)

# ------------------------------------------------------------ turtle menu

func onChangeTurtlesPressed() -> void:
	if turtleUI.visible:
		turtleUI.visible = false
	else:
		showTurtleUi()

func showTurtleUi() -> void:
	turtleUI.visible = true
	shopUI.visible = false
	onFileButton1Pressed()

## Brings one turtle-menu tab (file) to the front. 0 = none on top.
func selectFile(fileNumber: int) -> void:
	turtleFile1.z_index = 50 if fileNumber == 1 else 49
	turtleFile2.z_index = 50 if fileNumber == 2 else 49
	turtleFile3.z_index = 50 if fileNumber == 3 else 49
	updateTurtleUiPages()

func onFileButton1Pressed() -> void:
	selectFile(1)
	onTurtleScrollPressed()

func onFileButton2Pressed() -> void:
	selectFile(2)

func onFileButton3Pressed() -> void:
	selectFile(0)  # file 3 has no page yet, so nothing comes to the front

## Shows one of the turtle lists (land, sea or space) on file 1.
func showTurtleScroll(scrollName: String) -> void:
	$TurtleUI/File1/scrollTurtles.visible = (scrollName == "scrollTurtles")
	$TurtleUI/File1/scrollSeaTurtles.visible = (scrollName == "scrollSeaTurtles")
	$TurtleUI/File1/scrollSpaceTurtles.visible = (scrollName == "scrollSpaceTurtles")

func onTurtleScrollPressed() -> void:
	showTurtleScroll("scrollTurtles")

func onSeaTurtleScrollPressed() -> void:
	showTurtleScroll("scrollSeaTurtles")

func onSpaceTurtleScrollPressed() -> void:
	showTurtleScroll("scrollSpaceTurtles")

func updateTurtleUiPages() -> void:
	var file1OnTop: bool = turtleFile1.z_index == 50
	$TurtleUI/File1/scrollTurtles.visible = file1OnTop
	$TurtleUI/File1/scrollSpaceTurtles.visible = file1OnTop
	$TurtleUI/File1/scrollSeaTurtles.visible = file1OnTop
	$TurtleUI/File1/textTurtles.visible = file1OnTop

	var file2OnTop: bool = turtleFile2.z_index == 50
	$TurtleUI/File2/TextHats.visible = file2OnTop
	$TurtleUI/File2/hatContainer.visible = file2OnTop
	
func _onPressedMenu() -> void:
	menu.visible = not menu.visible
	if menu.visible:
		_updateGlobalMultiLabel()

## Fills the "All available hats" GridContainer in the exact order of GameManager.hatsCentered.
# for showing all available hats in the menu
func populateAllHatsGrid() -> void:
	if allHatsGrid == null or allHatsScroll == null:
		return

	allHatsScroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	if allHatsGrid.columns <= 1:
		allHatsGrid.columns = 5
	allHatsGrid.add_theme_constant_override("h_separation", 40)
	allHatsGrid.add_theme_constant_override("v_separation", 40)

	for child in allHatsGrid.get_children():
		allHatsGrid.remove_child(child)
		child.queue_free()
	
	# variables for the hat grid lik seperation distance
	var sep: int = allHatsGrid.get_theme_constant("h_separation")
	var available: float = allHatsScroll.size.x - 60.0
	var cell_w: float = floor((available - sep * (allHatsGrid.columns - 1)) / allHatsGrid.columns)

# for each hat in the game manager make a new box fo rit 
	for hat_id in GameManager.hatsCentered.size():
		var item_container: VBoxContainer = VBoxContainer.new()
		item_container.alignment = BoxContainer.ALIGNMENT_CENTER
		item_container.custom_minimum_size = Vector2(cell_w, 0)

		var icon: TextureRect = TextureRect.new()
		icon.texture = GameManager.hatsCentered[hat_id]
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(cell_w * 0.85, cell_w * 0.85)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		
		# setting up the label text saying what each hat is under the hat in the show all hats menu
		var name_label: Label = Label.new()
		if hat_id < GameManager.hatNames.size():
			name_label.text = GameManager.hatNames[hat_id]
		else:
			name_label.text = GameManager.hatsCentered[hat_id].resource_path.get_file().get_basename().capitalize()
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.custom_minimum_size = Vector2(cell_w, 0)
		name_label.add_theme_color_override("font_color", Color.BLACK)
		name_label.add_theme_font_size_override("font_size", 75)

		item_container.add_child(icon)
		item_container.add_child(name_label)
		allHatsGrid.add_child(item_container)

func onShowHatGridPressed() -> void:
	$menu/showAllHats/hatBox.visible = true
	
func onAddAllHatsPressed() -> void:
	for i in GameManager.hats.size():
		GameManager.addHat(i)
