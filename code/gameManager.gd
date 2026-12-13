extends Node

@export var hats: Array[Texture2D] = [
	preload("res://assets/hats/hat-Chef.png"),
	preload("res://assets/hats/hat-Dunce.png"),
	preload("res://assets/hats/hat-Egg.png"),
	preload("res://assets/hats/hat-FishingRod.png"),
	preload("res://assets/hats/hat-FunnyPropellor.png"),
	preload("res://assets/hats/hat-GooglyEyes.png"),
	preload("res://assets/hats/hat-KingCrown.png"),
	preload("res://assets/hats/hat-Leaf.png"),
	preload("res://assets/hats/hat-Plunger.png"),
	preload("res://assets/hats/hat-QueenCrown.png"),
	preload("res://assets/hats/hat-Sombrero.png"),
	preload("res://assets/hats/hat-Tophat.png"),
	preload("res://assets/hats/hat-TrafficCone.png"),
	preload("res://assets/hats/hat-Cowboy.png"),
	preload("res://assets/hats/hat-Christmas.png"),
	preload("res://assets/hats/hat-MagicChristmas.png"),
	preload("res://assets/hats/hat-SandBucket.png"),
	preload("res://assets/hats/hat-JackOlantern.png"),
	preload("res://assets/hats/hat-Halo.png"),
	preload("res://assets/hats/hat-Dino.png"),
	preload("res://assets/hats/hat-IceCream.png"),
	preload("res://assets/hats/hat-Beanie.png"),
	preload("res://assets/hats/hat-Banana.png"),
	preload("res://assets/hats/hat-Batman.png"),
	preload("res://assets/hats/hat-Drinks.png"),
	preload("res://assets/hats/hat-Skull.png"),
	preload("res://assets/hats/hat-Steampunk.png"),
	preload("res://assets/hats/hat-MagicSteampunk.png"),
	preload("res://assets/hats/hat-joystick.png"), 
	preload("res://assets/hats/hat-pixel.png"), 
	preload("res://assets/hats/hat-VR.png"), 
	]
	
signal hats_changed

var turtle_coins: float = 100000.0
var hat_coins: int = 0
var owned_hats: Array[int] = []
## How many special (magic) hats you've ever got. Goes up in addHat().
var special_hats: int = 0
## Hat numbers that count as special: 17 = Magic Christmas, 29 = Magic Steampunk.
const SPECIAL_HAT_IDS: Array[int] = [17, 29]

func coinCount(amount: float) -> String:
	var num = ""
	var multi = ""
	if (amount > 1000000000):
		return "%.2fb" % (amount / 1000000000.0)
	elif (amount > 1000000):
		return "%.2fm" % (amount / 1000000.0)
	elif(amount > 1000):
		return "%.2fk" % (amount / 1000.0)
	elif is_equal_approx(amount, round(amount)):
		return str(int(round(amount)))
	else:
		return "%.2f" % amount


	
@export var hatsCentered: Array[Texture2D] = [
	preload("res://assets/hats/hatCentered-Chef.png"),
	preload("res://assets/hats/hatCentered-Dunce.png"),
	preload("res://assets/hats/hatCentered-Egg.png"),
	preload("res://assets/hats/hatCentered-Fishbowl.png"),
	preload("res://assets/hats/hatCentered-FishingRod.png"),
	preload("res://assets/hats/hatCentered-FunnyPropellor.png"),
	preload("res://assets/hats/hatCentered-GooglyEyes.png"),
	preload("res://assets/hats/hatCentered-KingCrown.png"),
	preload("res://assets/hats/hatCentered-Leaf.png"),
	preload("res://assets/hats/hatCentered-Plunger.png"),
	preload("res://assets/hats/hatCentered-QueenCrown.png"),
	preload("res://assets/hats/hatCentered-Sombrero.png"),
	preload("res://assets/hats/hatCentered-Tophat.png"),
	preload("res://assets/hats/hatCentered-TrafficCone.png"),
	preload("res://assets/hats/hatCentered-Cowboy.png"),
	preload("res://assets/hats/hatCentered-Beard.png"),
	preload("res://assets/hats/hatCentered-Christmas.png"),
	preload("res://assets/hats/hatCentered-MagicChristmas.png"),
	preload("res://assets/hats/hatCentered-SandBucket.png"),
	preload("res://assets/hats/hatCentered-JackOLantern.png"),
	preload("res://assets/hats/hatCentered-Halo.png"),
	preload("res://assets/hats/hatCentered-Dino.png"),
	preload("res://assets/hats/hatCentered-IceCream.png"),
	preload("res://assets/hats/hatCentered-Beanie.png"),
	preload("res://assets/hats/hatCentered-Banana.png"),
	preload("res://assets/hats/hatCentered-Batman.png"),
	preload("res://assets/hats/hatCentered-Drinks.png"),
	preload("res://assets/hats/hatCentered-Skull.png"),
	preload("res://assets/hats/hatCentered-Steampunk.png"),
	preload("res://assets/hats/hatCentered-MagicSteampunk.png"), 
	preload("res://assets/hats/hatCentered-joystick.png"), 
	preload("res://assets/hats/hatCentered-pixel.png"), 
	preload("res://assets/hats/hatCentered-VR.png")]
	
@export var hatNames: Array[String] = [
	"Chef Hat","Dunce Hat","Nest Hat","Fishbowl Hat","Fishing Rod Hat","Joyful Hat","Eyes Hat","King Crown","Leaf Hat","Plunger Hat",
	"Queen Crown","Sombrero Hat","Top Hat","Traffic Cone Hat","Cowboy Hat","Beard Hat","Christmas Tree Hat","Special Christmas Hat",
	"Sand Bucket Hat","Jack O Lantern","Halo","Dino Hat", "Ice Cream Hat", "Beanie", "Banana Hat", "Bat Hat", "Drink Hat", "Skull", 
	"Steampunk Hat", "Special Steampunk Hat", "Joystick hat", "Pixel hat", "VR headset" 
	]
		
@export var numHats = hats.size()
signal coins_changed(new_amount: float)
signal coins_spent(amount: float)
		
func addCoins(amount: float) -> void:
	turtle_coins += amount
	coins_changed.emit(turtle_coins)

func getGlobalMultiplier() -> float:
	return special_hats*0.10 + 1
	
func spendCoins(amount: float) -> bool:
	if turtle_coins >= amount:
		turtle_coins -= amount
		coins_spent.emit(amount)
		coins_changed.emit(turtle_coins)
		
		return true
	return false

func spendHatCoins(amount: int) -> bool:
	if hat_coins >= amount:
		hat_coins -= amount
		return true
	return false
	

func addHat(hat_id: int) -> void:
	owned_hats.append(hat_id)
	recountSpecialHats()
	hats_changed.emit()

func setOwnedHats(list: Array) -> void:
	owned_hats.clear()
	for h in list:
		owned_hats.append(int(h))  # JSON loads numbers as floats
	hats_changed.emit()

func isSpecialHat(hat_id: int) -> bool:
	if hat_id < 0 or hat_id >= hats.size():
		return false
	return "Magic" in hats[hat_id].resource_path

## Counts every magic hat: the ones in your hat inventory
## plus the ones turtles are wearing in every pen.
func recountSpecialHats() -> void:
	var count: int = 0
	for hat_id in owned_hats:
		if isSpecialHat(hat_id):
			count += 1
	for pen in get_tree().get_nodes_in_group("turtlePens"):
		for turtle in pen.getPenTurtles():
			if "random_hat" in turtle and isSpecialHat(turtle.random_hat):
				count += 1
	special_hats = count
	
func removeHat(hat_id: int) -> bool:
	var idx: int = owned_hats.find(hat_id)
	if idx == -1:
		return false
	owned_hats.remove_at(idx)
	hats_changed.emit()
	return true

func spawnNopeLabel(words: String) -> void:
	if has_node("cantBuyLabel"):
		return  # don't stack the same warning
	spawnFloatingLabel(self, words, get_viewport().get_mouse_position(), Color.BLACK, 25, "cantBuyLabel")

## Shared helper for every "+5 coins" / warning style popup text.
## Creates a label at globalPos, floats it up and fades it out, then deletes it.
func spawnFloatingLabel(parent: Node, text: String, globalPos: Vector2,
		color: Color = Color.BLACK, fontSize: int = 25, labelName: String = "",
		outline: bool = false, rise: float = 20.0, riseTime: float = 0.5, fadeTime: float = 0.8) -> Label:
	var label: Label = Label.new()
	if labelName != "":
		label.name = labelName
	label.text = text
	label.top_level = true
	label.z_index = 30
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", fontSize)
	if outline:
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 4)
	parent.add_child(label)
	label.global_position = globalPos

	# The tween belongs to the label, so it keeps going even if the node
	# that spawned it gets deleted.
	var tween: Tween = label.create_tween().set_parallel(true)
	tween.tween_property(label, "global_position:y", label.global_position.y - rise, riseTime)
	tween.tween_property(label, "modulate:a", 0.0, fadeTime)
	tween.chain().tween_callback(label.queue_free)
	return label
