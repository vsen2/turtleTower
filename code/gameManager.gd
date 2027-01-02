extends Node

# hats with corresponding full textures and names
@export var hats: Array[Texture2D] = [
	preload("res://assets/hats/hat-Chef.png"), #HAT NO. 0 chef
	preload("res://assets/hats/hat-Dunce.png"), #HAT NO. 1 dunce cone
	preload("res://assets/hats/hat-Egg.png"), #HAT NO. 2 egg
	preload("res://assets/hats/hat-Fishbowl.png"), #HAT NO. 3 fishbowl
	preload("res://assets/hats/hat-FishingRod.png"), #HAT NO. 4 fishing rod
	preload("res://assets/hats/hat-FunnyPropellor.png"), #HAT NO. 5 propellor
	preload("res://assets/hats/hat-GooglyEyes.png"), #HAT NO. 6 googly eyes
	preload("res://assets/hats/hat-KingCrown.png"), #HAT NO. 7 king crown
	preload("res://assets/hats/hat-Leaf.png"), #HAT NO. 8 leaf
	preload("res://assets/hats/hat-Plunger.png"), #HAT NO. 9 plunger
	preload("res://assets/hats/hat-QueenCrown.png"), #HAT NO. 10 queen crown
	preload("res://assets/hats/hat-Sombrero.png"), #HAT NO. 11 sombrero
	preload("res://assets/hats/hat-Tophat.png"), #HAT NO. 12 top hat
	preload("res://assets/hats/hat-TrafficCone.png"), #HAT NO. 13 traffic
	preload("res://assets/hats/hat-Cowboy.png"), #HAT NO. 14 cowboy
	preload("res://assets/hats/hat-Beard.png"), #HAT NO. 15 beard
	preload("res://assets/hats/hat-Christmas.png"), #HAT NO. 16 christmas tree
	preload("res://assets/hats/hat-MagicChristmas.png"), #HAT NO. 17 CHRISTMAS TREE
	preload("res://assets/hats/hat-SandBucket.png"), #HAT NO. 18 sand bucket
	preload("res://assets/hats/hat-JackOlantern.png"), #HAT NO. 19 jack o lantern
	preload("res://assets/hats/hat-Halo.png"), #HAT NO. 20 halo
	preload("res://assets/hats/hat-Dino.png"), #HAT NO. 21 dino
	preload("res://assets/hats/hat-IceCream.png"), #HAT NO. 22 iceCream
	preload("res://assets/hats/hat-Beanie.png"), #HAT NO. 23 beanie
	preload("res://assets/hats/hat-Banana.png"), #HAT NO. 24 banana
	preload("res://assets/hats/hat-Batman.png"), #HAT NO. 25 batman
	preload("res://assets/hats/hat-Drinks.png"), #HAT NO. 26 drinks hat with straw
	preload("res://assets/hats/hat-Skull.png"), #HAT NO. 27 skull
	preload("res://assets/hats/hat-Steampunk.png"), #HAT NO. 28 steampunk
	preload("res://assets/hats/hat-MagicSteampunk.png"), #HAT NO. 29 STEAMPUNK
	preload("res://assets/hats/hat-joystick.png"), #HAT NO. 30 joystick
	preload("res://assets/hats/hat-pixel.png"), #HAT NO. 31 pixel
	preload("res://assets/hats/hat-VR.png"), #HAT NO. 32 VR
	preload("res://assets/hats/hat-cherry.png"), #HAT NO. 33 cherry
	preload("res://assets/hats/hat-sprinkleCone.png"), #HAT NO. 34 sprinkle cone
	preload("res://assets/hats/hat-bigFlower.png"), #HAT NO. 35 big flower
	preload("res://assets/hats/hat-bigFlowerSpecial.png"), #HAT NO. 36 BIG FLOWER
	preload("res://assets/hats/hat-flowerPot.png"), #HAT NO. 37 flower pot
	preload("res://assets/hats/hat-bumbleBee.png"), #HAT NO. 38 bee 
	preload("res://assets/hats/hat-goggles.png"), #HAT NO. 39 goggles
	preload("res://assets/hats/hat-hardHat.png"), #HAT NO. 40 hard hat
	preload("res://assets/hats/hat-minerLight.png"), #HAT NO. 41 miner light
	preload("res://assets/hats/hat-strawHat.png"), #HAT NO. 42 straw hat
	preload("res://assets/hats/hat-tie.png"), #HAT NO. 43 tie
	preload("res://assets/hats/hat-wheatCone.png"), #HAT NO. 44 wheat cone hat 
	preload("res://assets/hats/hat-sunHat.png"), #HAT NO. 45 sunhat
	preload("res://assets/hats/hat-pizza.png"), #HAT NO. 46 pizza hat
	preload("res://assets/hats/hat-tomatoSauce.png"), #HAT NO. 47 tomato sauce light
	preload("res://assets/hats/hat-beachBall.png"), #HAT NO. 48 beach ball hat
	preload("res://assets/hats/hat-umbrella.png"), #HAT NO. 49 umbrella hat
	preload("res://assets/hats/hat-gasMask.png"), #HAT NO. 50 gas mask
	preload("res://assets/hats/hat-oni.png"), #HAT NO. 51 oni mask
	preload("res://assets/hats/hat-specialOni.png"), #HAT NO. 52 special oni mask
	preload("res://assets/hats/hat-salmonNigiri.png"), #HAT NO. 53 salmon nigiri hat
	preload("res://assets/hats/hat-chopstick.png"), #HAT NO. 54 chopstick hat
	preload("res://assets/hats/hat-fish.png"), #HAT NO. 55 fish hat
	preload("res://assets/hats/hat-MagicChristmasColor.png"), #HAT NO. 56 magic christmas colored
	preload("res://assets/hats/hat-CaptainHat.png"), #HAT NO. 57 Captain Hat
	preload("res://assets/hats/hat-MagicCaptainHat.png"), #HAT NO. 58 Magic Captain Hat
	preload("res://assets/hats/hat-Parrot.png"), #HAT NO. 59 Parrot
	preload("res://assets/hats/hat-Pirate.png"), #HAT NO. 60 Pirate
	preload("res://assets/hats/hat-PaperBoat.png"), #HAT NO. 61 Origami Boat
	preload("res://assets/hats/hat-Ducky.png"), #HAT NO. 62 Ducky
	preload("res://assets/hats/hat-LookOut.png"), #HAT NO. 63 Look out
	preload("res://assets/hats/hat-BottleShip.png"), #HAT NO. 64 ship in a bottle
	preload("res://assets/hats/hat-TestHat.png"), #HAT NO. 65 testing
	]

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
	preload("res://assets/hats/hatCentered-VR.png"),
	preload("res://assets/hats/hatCentered-cherry.png"),
	preload("res://assets/hats/hatCentered-sprinkleCone.png"),
	preload("res://assets/hats/hatCentered-bigFlower.png"),
	preload("res://assets/hats/hatCentered-bigFlowerSpecial.png"),
	preload("res://assets/hats/hatCentered-flowerPot.png"),
	preload("res://assets/hats/hatCentered-bumbleBee.png"),
	preload("res://assets/hats/hatCentered-goggles.png"),
	preload("res://assets/hats/hatCentered-hardHat.png"),
	preload("res://assets/hats/hatCentered-minerLight.png"),
	preload("res://assets/hats/hatCentered-strawHat.png"),
	preload("res://assets/hats/hatCentered-tie.png"),
	preload("res://assets/hats/hatCentered-wheatCone.png"),
	preload("res://assets/hats/hatCentered-sunHat.png"),
	preload("res://assets/hats/hatCentered-pizza.png"),
	preload("res://assets/hats/hatCentered-tomatoSauce.png"),
	preload("res://assets/hats/hatCentered-beachBall.png"),
	preload("res://assets/hats/hatCentered-umbrella.png"),
	preload("res://assets/hats/hatCentered-gasMask.png"),
	preload("res://assets/hats/hatCentered-oni.png"),
	preload("res://assets/hats/hatCentered-specialOni.png"),
	preload("res://assets/hats/hatCentered-salmonNigiri.png"),
	preload("res://assets/hats/hatCentered-chopstick.png"),
	preload("res://assets/hats/hatCentered-fish.png"),
	preload("res://assets/hats/hatCentered-MagicChristmasColor.png"),
	preload("res://assets/hats/hatCentered-CaptainHat.png"), 
	preload("res://assets/hats/hatCentered-MagicCaptainHat.png"),
	preload("res://assets/hats/hatCentered-Parrot.png"),
	preload("res://assets/hats/hatCentered-Pirate.png"),
	preload("res://assets/hats/hatCentered-PaperBoat.png"),
	preload("res://assets/hats/hatCentered-Ducky.png"),
	preload("res://assets/hats/hatCentered-LookOut.png"),
	preload("res://assets/hats/hatCentered-BottleShip.png"),
	preload("res://assets/hats/hatCentered-TestHat.png")
	]
	
@export var hatNames: Array[String] = [
	"Chef Hat","Dunce Hat","Nest Hat","Fishbowl Hat","Fishing Rod Hat","Joyful Hat","Eyes Hat","King Crown","Leaf Hat","Plunger Hat",
	"Queen Crown","Sombrero Hat","Top Hat","Traffic Cone Hat","Cowboy Hat","Beard Hat","Christmas Tree Hat","Special Christmas Hat",
	"Sand Bucket Hat","Jack O Lantern","Halo","Dino Hat", "Ice Cream Hat", "Beanie", "Banana Hat", "Bat Hat", "Drink Hat", "Skull", 
	"Steampunk Hat", "Special Steampunk Hat", "Joystick hat", "Pixel hat", "VR headset", "Cherry Hat", "Sprinkle Cone", "Big Flower Hat", 
	"Special Big Flower Hat", "Flower Pot Hat", "Bee Hat", "Safety Goggles", "Hard Hat", "Mining Hat", "Straw Hat", "Tie", "Cone Straw Hat",
	"Sun Hat", "Pizza Hat", "Tomato Sauce Hat", "Beach Ball Hat", "Umbrella Hat", "Gas Mask", "Oni Mask", "Special Oni Mask", "Salmon Nigiri Hat",
	"Chopstick Hat", "Fish Hat", "Special Christmas Color", "Captain Hat", "Special Captain Hat", "Parrot", "Pirate", "Paper Boat", "Rubber Ducky",
	"Look Out Tower", "Ship in a Bottle", "Testing Hat" 
	]
		
signal hats_changed

var turtle_coins: float = 1000000000.0
var hat_coins: int = 0
var owned_hats: Array[int] = []
## Unique hat IDs the player has ever collected or worn (for the Hat Pokédex).
var discovered_hats: Array[int] = []
## How many special (magic) hats you've ever got. Goes up in addHat().
var special_hats: int = 0
## Rolling earning samples [time_sec, amount] used to estimate coins/sec for offline & seagull rewards.
var _recent_earnings: Array = []
var saved_cps: float = 0.0
var _session_start_time: float = 0.0

func _ready() -> void:
	_session_start_time = Time.get_ticks_msec() / 1000.0
## Hat numbers that count as special: 17 = Magic Christmas, 29 = Magic Steampunk, 36 = Special Big Flower, 51 - specail oni mask 
const SPECIAL_HAT_IDS: Array[int] = [17, 29, 36, 51]

func coinCount(amount: float) -> String:
	var num = "" 
	var multi = ""
	if (amount > 1000000000000):
		return "%.2ft" % (amount / 1000000000000.0)
	elif (amount > 1000000000):
		return "%.2fb" % (amount / 1000000000.0)
	elif (amount > 1000000):
		return "%.2fm" % (amount / 1000000.0)
	elif(amount > 1000):
		return "%.2fk" % (amount / 1000.0)
	elif is_equal_approx(amount, round(amount)):
		return str(int(round(amount)))
	else:
		return "%.2f" % amount
		
@export var numHats = hats.size()
signal coins_changed(new_amount: float)
signal coins_spent(amount: float)
		
func addCoins(amount: float, track_cps: bool = true) -> void:
	turtle_coins += amount
	if track_cps and amount > 0.0:
		var now: float = Time.get_ticks_msec() / 1000.0
		_recent_earnings.append([now, amount])
		_pruneRecentEarnings(now)
	coins_changed.emit(turtle_coins)

func _pruneRecentEarnings(now: float) -> void:
	var cutoff: float = now - 30.0
	while not _recent_earnings.is_empty() and _recent_earnings[0][0] < cutoff:
		_recent_earnings.pop_front()

## Estimated coins earned per second over the last 30 seconds (falls back to saved_cps on fresh load).
func getCoinsPerSecond() -> float:
	var now: float = Time.get_ticks_msec() / 1000.0
	_pruneRecentEarnings(now)
	var elapsed: float = now - _session_start_time
	if _recent_earnings.is_empty():
		return saved_cps
	var total: float = 0.0
	for entry in _recent_earnings:
		total += float(entry[1])
	var window: float = clampf(elapsed, 5.0, 30.0)
	var live_cps: float = total / window
	# Blend with saved_cps during the first 10s so saving right after opening keeps a fair rate.
	if elapsed < 10.0 and saved_cps > 0.0:
		return maxf(live_cps, saved_cps)
	return live_cps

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
	

func discoverHat(hat_id: int) -> void:
	if hat_id >= 0 and hat_id < hatsCentered.size() and not discovered_hats.has(hat_id):
		discovered_hats.append(hat_id)

func isHatDiscovered(hat_id: int) -> bool:
	return discovered_hats.has(hat_id)

func setDiscoveredHats(list: Array) -> void:
	discovered_hats.clear()
	for h in list:
		discoverHat(int(h))

func syncDiscoveredHats() -> void:
	for hat_id in owned_hats:
		discoverHat(hat_id)
	for pen in get_tree().get_nodes_in_group("turtlePens"):
		for turtle in pen.getPenTurtles():
			if "random_hat" in turtle and turtle.turtleHat != null and turtle.turtleHat.visible and turtle.turtleHat.texture != null:
				discoverHat(int(turtle.random_hat))

func addHat(hat_id: int) -> void:
	owned_hats.append(hat_id)
	discoverHat(hat_id)
	recountSpecialHats()
	hats_changed.emit()

func setOwnedHats(list: Array) -> void:
	owned_hats.clear()
	for h in list:
		var hid: int = int(h)
		owned_hats.append(hid)  # JSON loads numbers as floats
		discoverHat(hid)
	hats_changed.emit()

func isSpecialHat(hat_id: int) -> bool:
	if hat_id < 0 or hat_id >= hats.size():
		return false
	var path: String = hats[hat_id].resource_path
	return "Magic" in path or "Special" in path

## Returns true for hats that should never be rolled randomly (like the testing hat).
func isNonRandomHat(hat_id: int) -> bool:
	if hat_id < 0 or hat_id >= hats.size():
		return true
	var tex: Texture2D = hats[hat_id]
	if tex != null and "TestHat" in tex.resource_path:
		return true
	if hat_id < hatNames.size() and "test" in hatNames[hat_id].to_lower():
		return true
	return false

## Picks a random hat ID, excluding any non-random hats (like the testing hat).
func getRandomHatId(max_count: int = -1) -> int:
	var limit: int = hats.size() if max_count < 0 else mini(max_count, hats.size())
	var pool: Array[int] = []
	for i in limit:
		if not isNonRandomHat(i):
			pool.append(i)
	if pool.is_empty():
		return 0
	return pool.pick_random()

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

## Fast check for whether a world-space Y coordinate is near the active camera view.
func isYOnScreen(y: float, margin: float = 900.0) -> bool:
	var cam: Camera2D = get_viewport().get_camera_2d()
	return cam == null or absf(y - cam.get_screen_center_position().y) <= margin

## Shared helper for every "+5 coins" / warning style popup text.
## Creates a label at globalPos, floats it up and fades it out, then deletes it.
func spawnFloatingLabel(parent: Node, text: String, globalPos: Vector2,
		color: Color = Color.BLACK, fontSize: int = 25, labelName: String = "",
		outline: bool = false, rise: float = 20.0, riseTime: float = 0.5, fadeTime: float = 0.8) -> Label:
	# Skip spawning world-space popups on off-screen floors.
	if parent != self and not (parent is CanvasLayer) and not isYOnScreen(globalPos.y):
		return null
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
