extends "res://code/workstationCode/workstation.gd"

var chopDegreesDown: int = -50
var chopDegreesUp: int = 20
var choppingStage: int = 1

var chopSpeed: float = 0.5
var chopping: bool = true
var fishyLevel: int = 1
var goldenFish: bool = false
var fishMoving: bool = false
var amountEarned: float = 5.0
var sushiStartPos: Vector2
var fishyBaseScale: Vector2

@onready var knife: Sprite2D = $ChoppingKnife
@onready var fishy: Sprite2D = $fishy
@onready var allSushi: Control = $sushi
@onready var sushiList: Array[Sprite2D] = [$sushi/sushi1, $sushi/sushi2, $sushi/sushi3, $sushi/sushi4, $sushi/sushi5, $sushi/sushi6,
$sushi/sushi7, $sushi/sushi8, $sushi/sushi9, $sushi/sushi10, $sushi/sushi11, $sushi/sushi12]

const fish1: Texture2D = preload("res://assets/sushiStore/fish1.png")
const fish2: Texture2D = preload("res://assets/sushiStore/fish2.png")
const fish3: Texture2D = preload("res://assets/sushiStore/fish3.png")
const fish4: Texture2D = preload("res://assets/sushiStore/fish4.png")
const fish5: Texture2D = preload("res://assets/sushiStore/fish5.png")

const fish1gold: Texture2D = preload("res://assets/sushiStore/fish1gold.png")
const fish2gold: Texture2D = preload("res://assets/sushiStore/fish2gold.png")
const fish3gold: Texture2D = preload("res://assets/sushiStore/fish3gold.png")
const fish4gold: Texture2D = preload("res://assets/sushiStore/fish4gold.png")
const fish5gold: Texture2D = preload("res://assets/sushiStore/fish5gold.png")

const salmonSushiTex: Texture2D = preload("res://assets/sushiStore/salmonSushi.png")
const salmonSushiGoldTex: Texture2D = preload("res://assets/sushiStore/salmonSushiGold.png")

 
func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10
	sushiStartPos = allSushi.position
	fishyBaseScale = fishy.scale
	allSushi.z_as_relative = false
	allSushi.z_index = 50
	knife.rotation_degrees = randi_range(chopDegreesDown, chopDegreesUp)

func _process(_delta: float) -> void:
	# first the chopper chops down then when it hits the chopping degrees down it goes back up
	# after it goes down it will make the fish change stages
	# the fish has 5 stages going from full fresh fish to suhsi
	# when its done and turner into a salmon it goes on teh conveyor belt and 
	# goes to the left once it hits -100 x value it then does
	if is_instance_valid(worker):
		worker.rotation_degrees = 40
	
	## for testing
	#hasWorker = true
	#nlocked = true
	
	if unlocked and hasWorker:
		fishy.visible = true
		# chopping the fish goes up then back down
		# each time it goes to the bottom it switches to the next stage
		
		if fishMoving: # moves the fish along the conveyor belt
			if allSushi.global_position.y < global_position.y + 50:
				allSushi.global_position.y += chopSpeed*get_parent().upgrade1Multiplier
			else:
				allSushi.global_position.x -= chopSpeed*get_parent().upgrade1Multiplier
				if allSushi.global_position.x < -10:
					fishMoving = false
					allSushi.position = sushiStartPos
					allSushi.visible = false
					#earn money
					spawnCoinLabel(amountEarned)
				
		if chopping:
			knife.rotation_degrees -= chopSpeed*get_parent().upgrade1Multiplier
			if knife.rotation_degrees < chopDegreesDown:
				chopping = false
				nextFish(fishy)
		elif not chopping:
			knife.rotation_degrees += chopSpeed*get_parent().upgrade1Multiplier
			if knife.rotation_degrees > chopDegreesUp:
				chopping = true
					
func nextFish(choppingFish: Sprite2D) -> void:
	## for each fish that gets chopped
	if fishyLevel == 1: # the first chop from full fish to 2/3 of a 
		choppingFish.texture = fish2gold if goldenFish else fish2
		fishyLevel = 2
	elif fishyLevel == 2: #2nd chop turns it from body of fish to just the center
		choppingFish.texture = fish3gold if goldenFish else fish3
		fishyLevel  = 3
	elif fishyLevel == 3: # chop no 3 skins the fish
		choppingFish.texture = fish4gold if goldenFish else fish4
		fishyLevel = 4
	elif fishyLevel == 4: # chop 4 fillets the fish into a sushi fish shape
		choppingFish.texture = fish5gold if goldenFish else fish5
		fishyLevel = 5
	elif fishyLevel == 5: # last chop, adds rice somehow and it becomes nigiri make sthe first fishy (actual fish) dissapear and shows the magic sushi with deaweed somehow
		choppingFish.visible = false
		allSushi.position = sushiStartPos
		allSushi.visible = true
		showSushi()
		fishy.scale = fishyBaseScale * minf(get_parent().upgrade2Multiplier, 2.5)
		fishyLevel = 6
		
		# calculates amount earned here before everything gets reset
		fishMoving = true
		var floor_mult: float = get_parent().getEarningsMultiplier() if get_parent() and get_parent().has_method("getEarningsMultiplier") else 1.0
		amountEarned = 8.0 * get_parent().upgrade2Multiplier * get_parent().upgrade4Multiplier * get_parent().upgrade5Multiplier * floor_mult
		if goldenFish:
			amountEarned = amountEarned*50
		
	elif fishyLevel == 6: # resets the fish to the begiining phase it needs to go on the conveyor belt
		#reset the fish images 
		goldenFish = false
		var goldFishNumber = randi_range(0,100)
		if goldFishNumber < get_parent().upgrade3Multiplier:
			goldenFish = true
			
		fishyLevel = 1
		choppingFish.visible = true
		choppingFish.texture = fish1gold if goldenFish else fish1 # fishy level 6 returns to 1 
					
					
func showSushi() -> void:
	var tex: Texture2D = salmonSushiGoldTex if goldenFish else salmonSushiTex
	for i in mini(get_parent().upgrade5Multiplier, sushiList.size()):
		sushiList[i].texture = tex
		sushiList[i].visible = true
					
func spawnCoinLabel(amount: float) -> void:
	GameManager.addCoins(amount)
	# Added to the parent so the label stays put when the turtle walks away. 
	GameManager.spawnFloatingLabel(get_parent(), "+%s coins" % GameManager.coinCount(amount), global_position + Vector2(50, -75),
		Color.WEB_GREEN, 25, "", false, 25.0, 0.8, 0.8)
					
					
					
