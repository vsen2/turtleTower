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

var floorNumber

func _ready() -> void:
	hatCoin.text = "Hat Coins: %d" % GameManager.hat_coins
	hatCost.text = "COST: %d" % hatCoinCost
	
	GameManager.coins_spent.connect(spawnSpentCoinsLabel)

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

func _process(_delta: float) -> void:
	turtleCoinsLabel.text = "Turtle Coins: " + GameManager.coinCount(GameManager.turtle_coins)
	globalMulti.text = "%.2fx" % GameManager.getGlobalMultiplier()
	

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
