extends Area2D

@export var speed: float
@export var coins_reward: int = 4

@export var speedMultiplier: float = 1.0
@export var feedWorkersMultiplier: float = 1.0
@export var fruitMultiplier: float = 1.0
@export var appleMultiplier: int = 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var apples: Array[Sprite2D] = []

var target_x: float = 0.0
var reached_target: bool = false
var earned_money: bool = false
var baseSpeed: float = 300.0 # speedy turtles measured for delta screen referesg rate also for resetting the speed in the ice cream store after the tu

# ICE CREAM SPECIFIC STUFF
var iceCreamShopper: bool = false
var flavorsUnlocked: int = 1
var iceCreamScoops: int = 1
var iceCreamCreated: bool = false

# flavor tints for the ice cream scoops
var iceCreamColors: Array[Color] = [Color(1.0, 1.0, 1.0, 1.0),Color(0.506, 0.821, 0.655, 1.0), Color(0.819, 0.56, 0.243, 1.0), Color(0.666, 0.009, 0.328, 1.0), Color(0.772, 0.578, 0.38, 1.0), Color(0.17, 0.097, 0.011, 1.0),
Color(0.0, 0.824, 0.959, 1.0), Color(0.943, 0.672, 0.86, 1.0), Color(0.349, 0.261, 0.117, 1.0), Color(0.844, 0.198, 0.94, 1.0), Color(0.55, 0.0, 0.079, 1.0)]

@onready var cone: Sprite2D = $Cone
@onready var scoops: Array[Control] = [$Cone/scoop1, $Cone/scoop2, $Cone/scoop3, $Cone/scoop4, $Cone/scoop5, $Cone/scoop6, $Cone/scoop7, $Cone/scoop8, $Cone/scoop9, $Cone/scoop10, $Cone/scoop11, $Cone/scoop12]
@onready var scoopBases: Array[Sprite2D] = [$Cone/scoop1/FlavorBase, $Cone/scoop2/FlavorBase, $Cone/scoop3/FlavorBase, $Cone/scoop4/FlavorBase, $Cone/scoop5/FlavorBase, $Cone/scoop6/FlavorBase, 
$Cone/scoop7/FlavorBase, $Cone/scoop8/FlavorBase, $Cone/scoop9/FlavorBase, $Cone/scoop10/FlavorBase, $Cone/scoop11/FlavorBase, $Cone/scoop12/FlavorBase]

# on start function initializes the differences if its an ice cream shopper or an not ice cream
func _ready() -> void:
	speed = baseSpeed * speedMultiplier

	sprite.play("default")
	target_x = get_viewport_rect().size.x * 0.25
	
	# for ice cream shoppers
	if iceCreamShopper:
		target_x = get_viewport_rect().size.x * 0.35
	else:
		# for apple shoppers 
		for i in range(appleMultiplier):
			var newApple := Sprite2D.new()
			newApple.texture = load("res://assets/store/store-apple.png")
			newApple.position = Vector2(45*(i+1), -50)
			newApple.z_index = 10
			newApple.scale = Vector2(0.15, 0.15)
			add_child(newApple)
			apples.append(newApple)
		

func _physics_process(delta: float) -> void:
	# Walk left toward the first quarter of the screen.
	global_position.x -= speed * delta
	
	# the different stuff for a customer at the ice cream customers because the ic ecrream turtles have a different 
	# goal they get to get ice cream that has different color and different heights 
	# the colors change based off the flavors unlocked like the raspberry flavor is like a dark purple color 
	if iceCreamShopper:
		global_position.y += (speed * delta) / 5.0
		
	# checks if the target x is past where the turtle is then sets it to much further back so the turtle keeps moving
	# also it play onTargetreacherd function whcih does stuff for the different kinds of turtle
	if global_position.x <= target_x:
		if not iceCreamShopper:
			global_position.x = target_x
		if not reached_target:
			reached_target = true
			onTargetReached()
	# deletes the turtle after it goes to far off the map so theres not to many turtles running around
	if global_position.x < -100:
		await get_tree().create_timer(1.0).timeout
		queue_free()
		
# function for when the turtle passes the first point
func onTargetReached() -> void: 
	# first it waits 3 seconds (max) divided by the multiplier to make the timeout smaller but it doesnt break teh code
	if iceCreamShopper and iceCreamCreated == false:
		iceCreamCreated = true
		speed = (baseSpeed * speedMultiplier) * 0.02
		sprite.speed_scale = 0.2
		cone.visible = true
		var count: int = clampi(iceCreamScoops, 1, scoops.size())
		for i in count:
			await get_tree().create_timer(1.0 / float(count)).timeout
			scoops[i].visible = true
			scoopBases[i].self_modulate = getRandomFlavor()
		await get_tree().create_timer(1.0).timeout
		speed = baseSpeed * speedMultiplier
		# returns speed to where it was at before it got to
		sprite.speed_scale = 1.0
	else:
		await get_tree().create_timer(3.0 / feedWorkersMultiplier).timeout
		
	
	# checks if it hasnt made moneyt and if it hasnt then it earns money and deletes all the apples
	if not earned_money and iceCreamShopper:
		earned_money = true
		var floor_mult: float = get_parent().getEarningsMultiplier() if get_parent() and get_parent().has_method("getEarningsMultiplier") else 1.0
		spawnCoinLabel(coins_reward * iceCreamScoops * (1 + flavorsUnlocked/4.0) * floor_mult)
	
	# earning money for the store turtles no
	elif not earned_money:
		earned_money = true
		for apple in apples:
			apple.queue_free()
		var floor_mult: float = get_parent().getEarningsMultiplier() if get_parent() and get_parent().has_method("getEarningsMultiplier") else 1.0
		spawnCoinLabel(coins_reward * fruitMultiplier * appleMultiplier * floor_mult)
	target_x = -1000

# simple spawning label for coins 
func spawnCoinLabel(amount: float) -> void:
	GameManager.addCoins(amount)
	# Added to the parent so the label stays put when the turtle walks away. 
	GameManager.spawnFloatingLabel(get_parent(), "+%s coins" % GameManager.coinCount(amount), global_position + Vector2(50, -75),
		Color.WEB_GREEN, 25, "", false, 25.0, 0.8, 0.8)
		
# randomizese the ice crema flavors but maxes at 10 so it doesnt break because of not enough flavors 
func getRandomFlavor() -> Color:
	if flavorsUnlocked > 10:
		flavorsUnlocked = 10
	var randomFlavor = randi_range(0,flavorsUnlocked)
	return iceCreamColors[randomFlavor]
