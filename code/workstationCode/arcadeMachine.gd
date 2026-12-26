extends "res://code/workstationCode/workstation.gd"

@export var timerLength: float = 10.0

var gameTimer: Timer
var timer_label: Label

@onready var energyDrinks: Array[Sprite2D] = [$energyDrinks/EnergyDrink1, $energyDrinks/EnergyDrink2, $energyDrinks/EnergyDrink3, $energyDrinks/EnergyDrink4, 
$energyDrinks/EnergyDrink5, $energyDrinks/EnergyDrink6, $energyDrinks/EnergyDrink7, $energyDrinks/EnergyDrink8, 
$energyDrinks/EnergyDrink9, $energyDrinks/EnergyDrink10, $energyDrinks/EnergyDrink11, $energyDrinks/EnergyDrink12, 
$energyDrinks/EnergyDrink13, $energyDrinks/EnergyDrink14, $energyDrinks/EnergyDrink15, $energyDrinks/EnergyDrink16, ]
	
var gameNames: Array[String] = ["Super Turtle Bros.", "Shell-Man", "Turtle Invaders", "Street Snapper II", "Tortoise Kart", "MineTurtle", "The Legend of Shelda", "Shelltris", "Donkey Tort", "Street Snapper II", 
"StreetSnapper III", "Mortal Shellbat", "Grand Theft Tortoise", "Call of Turtle: Modern Pondfare", "Turtlenite", "Shell-life 2", "Hollow Shell", "Terrapinia", "Stardew Pond", "Animal Ponding", "Angry Turtles", 
"Flappy Sea Turtle", "shellborne", "Subway Shellfers", "Among Shells", "Sonic the Sea Turtle", "Shellborne", "Pong-d", "Turtle Tower", "Elden Shell", "Red Shell Redemption", "Shell of Duty", "TurtleCraft", 
"Counter-Shell", "RocketShell", "World of ShellCraft", "League of Turtles", "Turtlerant", "Overturtle", "Shell Shock", "Metal Shell Solid", "God of Pond", "The Last of Shells", "Resident Turtle", 
"Five Nights at Shelly's", "TurtleHead", "Shelleste", "Poketurtle", "Shellout 4", "The Elder Shells: Skyrim", "Halo: Combat Shelled", "Doom: E-Turtle", "Shell guys", "Plants vs. Turtles", "Turtlox"]

@onready var gameAnimation: AnimatedSprite2D = $gameVisuals
@onready var energyDrinksAll: Control = $energyDrinks
@onready var highScoreLabel: Label = $highScore
@onready var gameTitle: Label = $gameName
@onready var gameStick: Sprite2D = $gameJoyStick
@onready var turboButtons: Sprite2D = $TurboButtons

var turtleSkill: float = 1.0
var turboButtonsValue: float = 1.0
var highStreakScore: int = 1
var energyDrinksAmount: int = 0
var gameLibrary: int = 1

var baseSpeed = 0.5
var baseGameEarnings: int = 3 
var stickDirection: bool = false

func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 2  # behind turtles (z_index = 5), in front of background (0)

	gameTimer = Timer.new()
	gameTimer.wait_time = timerLength/turtleSkill
	gameTimer.one_shot = false
	gameTimer.autostart = false
	gameTimer.timeout.connect(gameCycle)
	add_child(gameTimer)

	timer_label = Label.new()
	timer_label.text = ""
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	timer_label.size = Vector2(120, 32)
	timer_label.top_level = true
	timer_label.z_index = 25
	timer_label.add_theme_color_override("font_color", Color.BLACK)
	# timer_label.add_theme_color_override("font_outline_color", Color.WHITE)
	timer_label.add_theme_font_size_override("font_size", 20)
	timer_label.add_theme_constant_override("outline_size", 5)
	timer_label.visible = false
	
	add_child(timer_label)

	highScoreLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	highScoreLabel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	highScoreLabel.pivot_offset = highScoreLabel.size / 2.0

	refresh()

## Called automatically when unlocked, when a worker arrives/leaves, or when an upgrade is bought.
func refresh() -> void:
	if not is_node_ready():
		return  # _ready() calls this once the child nodes exist
	if unlocked:
		self_modulate = Color.WHITE
	else:
		self_modulate = Color.GRAY

	turtleSkill = get_parent().upgrade1Multiplier
	turboButtonsValue = get_parent().upgrade2Multiplier
	highStreakScore = get_parent().upgrade3Multiplier
	energyDrinksAmount = get_parent().upgrade4Multiplier
	gameLibrary = get_parent().upgrade5Multiplier

	# shows everything if it's unlocked and has a worker (energy drinks, game title, etc.)
	if unlocked and hasWorker:
		energyDrinksAll.visible = true
		highScoreLabel.visible = highStreakScore > 1
		if highStreakScore > 1:
			highScoreLabel.text = str(highStreakScore) + "X COMBO!!!"
		gameAnimation.visible = true
		gameAnimation.play("default")
		showEnergyDrinks()
		if gameTimer.is_stopped():
			gameTimer.wait_time = maxf(0.5, timerLength / maxf(turtleSkill, 0.1))
			gameTimer.start(gameTimer.wait_time * randf_range(0.3, 1.0))
		else:
			gameTimer.wait_time = maxf(0.5, timerLength / maxf(turtleSkill, 0.1))
	else:
		energyDrinksAll.visible = false
		highScoreLabel.visible = false
		gameAnimation.visible = false
		gameAnimation.stop()
		gameTimer.stop()
		timer_label.visible = false

	turboButtons.visible = turboButtonsValue > 1.0

func gameCycle() -> void:
	var earned: float = baseGameEarnings * gameLibrary * (1 + (energyDrinksAmount * 0.5)) * (1 + ((highStreakScore - 1) / 4.0)) * get_parent().getEarningsMultiplier()
	gameTitle.text = gameName()
	GameManager.addCoins(earned)
	GameManager.spawnFloatingLabel(self, "+$%s" % GameManager.coinCount(earned), global_position + Vector2(100,-100), Color.WEB_GREEN, 25, "", true)

func _process(_delta: float) -> void:
	if not (unlocked and hasWorker):
		timer_label.visible = false
		return

	var target_wait: float = maxf(0.5, timerLength / maxf(turtleSkill, 0.1))
	gameTimer.wait_time = target_wait
	if gameTimer.is_stopped():
		gameTimer.start(gameTimer.wait_time * randf_range(0.3, 1.0))
	elif gameTimer.time_left > target_wait:
		gameTimer.start(target_wait)

	if not GameManager.isYOnScreen(global_position.y):
		return

	timer_label.visible = true
	timer_label.text = "%.1fs" % gameTimer.time_left
	timer_label.global_position = global_position + Vector2(-170, -100)

	var turbo: int = 2 if turboButtonsValue > 1.0 else 1
	if stickDirection:
		gameStick.rotation_degrees += baseSpeed * turbo * ((turtleSkill - 1) / 3 + 1)
		highScoreLabel.rotation_degrees += (baseSpeed * turbo * ((turtleSkill - 1) / 3 + 1))/8.0
		if gameStick.rotation_degrees >= 25:
			stickDirection = not stickDirection
	else:
		gameStick.rotation_degrees -= baseSpeed * turbo * ((turtleSkill - 1) / 3 + 1)
		highScoreLabel.rotation_degrees -= (baseSpeed * turbo * ((turtleSkill - 1) / 3 + 1))/8.0
		if gameStick.rotation_degrees <= -25:
			stickDirection = not stickDirection

func showEnergyDrinks() -> void:
	var limit: int = mini(energyDrinksAmount, energyDrinks.size())
	for i in energyDrinks.size():
		energyDrinks[i].visible = i < limit

func gameName() -> String:
	var max_index: int = clampi(gameLibrary - 1, 0, gameNames.size() - 1)
	return gameNames[randi_range(0, max_index)]

## Pays out the arcade's earnings and shows a floating label for it.
func spawnCodeLabel(text: String, color: Color, offsetY: float) -> void:
	var amount: float = get_parent().amountEarned * get_parent().getEarningsMultiplier()
	GameManager.addCoins(amount)
	GameManager.spawnFloatingLabel(self, text + GameManager.coinCount(amount), global_position + Vector2(-130, offsetY), Color.WEB_GREEN, 15, "code", true)
