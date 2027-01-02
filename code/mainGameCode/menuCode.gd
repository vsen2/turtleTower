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
@onready var allHatsTitle: Label = $menu/showAllHats/hatBox/allAvailableHats

var _hat_pokedex_queued: bool = false

var floorNumber
var cpsLabel: Label = null
var cornerCpsLabel: Label = null

func _ready() -> void:
	hatCoin.text = "Hat Coins: %d" % GameManager.hat_coins
	hatCost.text = "COST: %d" % hatCoinCost
	
	GameManager.coins_spent.connect(spawnSpentCoinsLabel)
	GameManager.coins_changed.connect(_onCoinsChanged)
	GameManager.hats_changed.connect(_updateGlobalMultiLabel)
	GameManager.hats_changed.connect(queueRefreshHatPokedex)
	_onCoinsChanged(GameManager.turtle_coins)
	_updateGlobalMultiLabel()
	_setupCpsLabel()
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

func _setupCpsLabel() -> void:
	if menu != null and globalMulti != null:
		cpsLabel = Label.new()
		cpsLabel.name = "coinsPerSecondLabel"
		cpsLabel.position = Vector2(globalMulti.position.x + 285.0, globalMulti.position.y)
		cpsLabel.size = Vector2(165.0, globalMulti.size.y)
		cpsLabel.scale = globalMulti.scale
		cpsLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		cpsLabel.add_theme_color_override("font_color", Color.WEB_GREEN)
		cpsLabel.add_theme_font_size_override("font_size", 28)
		menu.add_child(cpsLabel)

	# Bottom-right corner label sitting right next to each floor's HatMultiplierLabel (x = 585..705, y = 1235).
	cornerCpsLabel = Label.new()
	cornerCpsLabel.name = "cornerCoinsPerSecondLabel"
	cornerCpsLabel.position = Vector2(360, 1235)
	cornerCpsLabel.size = Vector2(220, 35)
	cornerCpsLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cornerCpsLabel.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	cornerCpsLabel.z_index = 25
	cornerCpsLabel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cornerCpsLabel.add_theme_color_override("font_color", Color.WEB_GREEN)
	cornerCpsLabel.add_theme_color_override("font_outline_color", Color.WHITE)
	cornerCpsLabel.add_theme_constant_override("outline_size", 3)
	cornerCpsLabel.add_theme_font_size_override("font_size", 24)
	add_child(cornerCpsLabel)

	_updateCpsLabel()

	var cps_timer := Timer.new()
	cps_timer.wait_time = 0.5
	cps_timer.autostart = true
	cps_timer.timeout.connect(_updateCpsLabel)
	add_child(cps_timer)

func _updateCpsLabel() -> void:
	var text: String = "+%s/s" % GameManager.coinCount(GameManager.getCoinsPerSecond())
	if cpsLabel and menu and menu.visible:
		cpsLabel.text = text
	if cornerCpsLabel:
		cornerCpsLabel.text = text
	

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
		_updateCpsLabel()

func queueRefreshHatPokedex() -> void:
	if _hat_pokedex_queued:
		return
	_hat_pokedex_queued = true
	_doRefreshHatPokedex.call_deferred()

func _doRefreshHatPokedex() -> void:
	_hat_pokedex_queued = false
	populateAllHatsGrid()

## Fills the "All available hats" GridContainer in the exact order of GameManager.hatsCentered.
## Unowned/undiscovered hats appear as dark silhouettes ("???") with a Collected X / Y counter.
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

	var total_hats: int = GameManager.hatsCentered.size()
	var collected_count: int = 0

	# variables for the hat grid like separation distance
	var sep: int = allHatsGrid.get_theme_constant("h_separation")
	var available: float = allHatsScroll.size.x - 60.0
	var cell_w: float = floor((available - sep * (allHatsGrid.columns - 1)) / allHatsGrid.columns)

	# for each hat in the game manager make a new box for it
	for hat_id in total_hats:
		var discovered: bool = GameManager.isHatDiscovered(hat_id)
		if discovered:
			collected_count += 1

		var item_container: VBoxContainer = VBoxContainer.new()
		item_container.alignment = BoxContainer.ALIGNMENT_CENTER
		item_container.custom_minimum_size = Vector2(cell_w, 0)

		var icon: TextureRect = TextureRect.new()
		icon.texture = GameManager.hatsCentered[hat_id]
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(cell_w * 0.85, cell_w * 0.85)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon.modulate = Color.WHITE if discovered else Color(0.06, 0.06, 0.06, 0.85)

		# setting up the label text saying what each hat is under the hat in the show all hats menu
		var name_label: Label = Label.new()
		if discovered:
			if hat_id < GameManager.hatNames.size():
				name_label.text = GameManager.hatNames[hat_id]
			else:
				name_label.text = GameManager.hatsCentered[hat_id].resource_path.get_file().get_basename().capitalize()
		else:
			name_label.text = "???"
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.custom_minimum_size = Vector2(cell_w, 0)
		name_label.add_theme_color_override("font_color", Color.BLACK if discovered else Color(0.35, 0.35, 0.35, 1.0))
		name_label.add_theme_font_size_override("font_size", 75)

		item_container.add_child(icon)
		item_container.add_child(name_label)
		allHatsGrid.add_child(item_container)

	if allHatsTitle:
		allHatsTitle.text = "Collected: %d / %d" % [collected_count, total_hats]

func onShowHatGridPressed() -> void:
	GameManager.syncDiscoveredHats()
	populateAllHatsGrid()
	$menu/showAllHats/hatBox.visible = true
	
func onAddAllHatsPressed() -> void:
	for i in GameManager.hats.size():
		GameManager.addHat(i)

## Shows the "Welcome Back!" offline earnings popup when returning after >= 60s away.
func showWelcomeBackPopup(away_seconds: float, earned: float) -> void:
	if has_node("WelcomeBackPopup"):
		return

	var overlay := ColorRect.new()
	overlay.name = "WelcomeBackPopup"
	overlay.color = Color(0, 0, 0, 0.45)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.size = Vector2(720, 1280)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 250
	add_child(overlay)

	var card := PanelContainer.new()
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.97, 0.96, 0.92, 1.0)
	card_style.border_color = Color.BLACK
	card_style.set_border_width_all(6)
	card_style.set_corner_radius_all(20)
	card_style.content_margin_left = 32
	card_style.content_margin_right = 32
	card_style.content_margin_top = 28
	card_style.content_margin_bottom = 28
	card.add_theme_stylebox_override("panel", card_style)
	card.custom_minimum_size = Vector2(540, 360)
	card.position = Vector2(90, 440)
	overlay.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	card.add_child(vbox)

	var title := Label.new()
	title.text = "Welcome Back!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color.BLACK)
	title.add_theme_font_size_override("font_size", 46)
	vbox.add_child(title)

	var away_label := Label.new()
	away_label.text = "While you were away (%s),\nyour turtles earned:" % _formatDuration(away_seconds)
	away_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	away_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	away_label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2, 1.0))
	away_label.add_theme_font_size_override("font_size", 26)
	vbox.add_child(away_label)

	var coins_label := Label.new()
	coins_label.text = "+%s coins" % GameManager.coinCount(earned)
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coins_label.add_theme_color_override("font_color", Color.WEB_GREEN)
	coins_label.add_theme_font_size_override("font_size", 44)
	vbox.add_child(coins_label)

	var btn := Button.new()
	btn.text = "Collect!"
	btn.custom_minimum_size = Vector2(240, 68)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_size_override("font_size", 32)
	btn.add_theme_color_override("font_color", Color.BLACK)
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color(0.85, 0.96, 0.82, 1.0)
	btn_style.border_color = Color.BLACK
	btn_style.set_border_width_all(4)
	btn_style.set_corner_radius_all(12)
	btn.add_theme_stylebox_override("normal", btn_style)
	var btn_hover := btn_style.duplicate()
	btn_hover.bg_color = Color(0.72, 0.92, 0.68, 1.0)
	btn.add_theme_stylebox_override("hover", btn_hover)
	btn.pressed.connect(func() -> void:
		GameManager.addCoins(earned, false)
		if get_parent() and get_parent().has_method("saveGame"):
			get_parent().saveGame()
		overlay.queue_free()
	)
	vbox.add_child(btn)

func _formatDuration(seconds: float) -> String:
	var total: int = int(seconds)
	var hours: int = total / 3600
	var mins: int = (total % 3600) / 60
	var secs: int = total % 60
	if hours > 0:
		return "%dh %dm" % [hours, mins]
	elif mins > 0:
		return "%dm %ds" % [mins, secs]
	return "%ds" % secs
