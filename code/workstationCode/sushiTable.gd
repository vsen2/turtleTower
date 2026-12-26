extends "res://code/workstationCode/workstation.gd"

var chopDegreesDown: int = -50
var chopDegreesUp: int = 20
var choppingStage: int = 1

var chopSpeed: float = 0.5
var chopping: bool = true
var fishyLevel: int = 1

@onready var knife: Sprite2D = $ChoppingKnife
@onready var fishy: Sprite2D = $fishy
@onready var allSushi: Control = $sushi
@onready var sushiList: Array[Sprite2D] = [$sushi/sushi1, $sushi/sushi2, $sushi/sushi3, $sushi/sushi4, $sushi/sushi5, $sushi/sushi6,
$sushi/sushi7, $sushi/sushi8, $sushi/sushi9, $sushi/sushi10, $sushi/sushi11, $sushi/sushi12]

@export var fish1: Texture2D = preload("res://assets/sushiStore/fish1.png")
@export var fish2: Texture2D = preload("res://assets/sushiStore/fish2.png")
@export var fish3: Texture2D = preload("res://assets/sushiStore/fish3.png")
@export var fish4: Texture2D = preload("res://assets/sushiStore/fish4.png")
@export var fish5: Texture2D = preload("res://assets/sushiStore/fish5.png")

 
func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10

func _process(_delta: float) -> void:
	# first the chopper chops down then when it hits the chopping degrees down it goes back up
	# after it goes down it will make the fish change stages
	# the fish has 5 stages going from full fresh fish to suhsi
	# when its done and turner into a salmon it goes on teh conveyor belt and 
	# goes to the left once it hits -100 x value it then does
	if is_instance_valid(worker):
		worker.rotation_degrees = 40
		
	hasWorker = true
	unlocked = true
	
	if unlocked and hasWorker:
		# chopping the fish goes up then back down
		# each time it goes to the bottom it switches to the next stage
		if chopping:
			knife.rotation_degrees -= chopSpeed
			if knife.rotation_degrees < chopDegreesDown:
				chopping = false
				nextFish(fishy)
		elif not chopping:
			knife.rotation_degrees += chopSpeed
			if knife.rotation_degrees > chopDegreesUp:
				chopping = true
					
func nextFish(choppingFish: Sprite2D) -> void:
	## for each fish that gets chopped
	if fishyLevel == 1: # the first chop from full fish to 2/3 of a 
		choppingFish.texture = fish2
		fishyLevel = 2
	elif fishyLevel == 2: #2nd chop turns it from body of fish to just the center
		choppingFish.texture = fish3
		fishyLevel  = 3
	elif fishyLevel == 3: # chop no 3 skins the fish
		choppingFish.texture = fish4
		fishyLevel = 4
	elif fishyLevel == 4: # chop 4 fillets the fish into a sushi fish shape
		choppingFish.texture = fish5
		fishyLevel = 5
	elif fishyLevel == 5: # last chop, adds rice somehow and it becomes nigiri make sthe first fishy (actual fish) dissapear and shows the magic sushi with deaweed somehow
		choppingFish.visible = false
		allSushi.visible = true
		showSushi()
		fishyLevel = 6
	elif fishyLevel == 6: # resets the fist to the begiining phase it needs to go on the conveyor belt
		allSushi.visible = false
		fishyLevel = 1
		choppingFish.visible = true
		choppingFish.texture = fish1 # fishy level 6 returns to 1 
					
					
func showSushi() -> void:
	for i in get_parent().upgrade5Multiplier:
		sushiList[i].visible = true
					
					
					
					
					
