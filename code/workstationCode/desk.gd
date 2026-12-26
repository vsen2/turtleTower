extends "res://code/workstationCode/workstation.gd"

@export var timerLength: float = 2

var customer_timer: Timer

@onready var officeLaptop: Sprite2D = $OfficeLaptop
@onready var timerLabel: Label = get_node_or_null("timerLabel")
# Filled in _ready() from the coffee1..coffee6 child nodes
var coffees: Array[Sprite2D] = []

var coffeesUnlocked = 0
var codedTimes = 0
	
func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10
	
	# creating the timer variable for each desk it continues running and spawns a code label when 
	customer_timer = Timer.new()
	customer_timer.wait_time = timerLength
	customer_timer.one_shot = false
	customer_timer.autostart = false
	customer_timer.timeout.connect(spawnCode)
	add_child(customer_timer)
	
	# makes sure it has the right amount of coffees based on the upgrades?
	coffees.clear()
	for i in range(1, 7):
		var c := get_node_or_null("coffee%d" % i) as Sprite2D
		if c:
			coffees.append(c)
	refresh()

func refresh() -> void:
	# makes it grey if not unlockeed and prevents crasshinf wih the is node ready
	if not is_node_ready():
		return  # _ready() calls this once the child nodes exist
	if unlocked:
		self_modulate = Color.WHITE
		officeLaptop.visible = true
	else:
		self_modulate = Color.GRAY
		officeLaptop.visible = false
	# changes teh visiblety of the coffees based on parents upgrade5 
	for i in get_parent().upgrade5Multiplier:
		coffees[i].visible = unlocked

# happens every frame just changes the cooldowns 
func _process(_delta: float) -> void:
	if (unlocked and hasWorker):
		var target_wait: float = maxf(0.5, get_parent().codeCooldown)
		customer_timer.wait_time = target_wait
		if customer_timer.is_stopped() and hasWorker:
			# First wait is random so desks don't all pay out at the same moment.
			# After that, the timer repeats using wait_time as normal.
			customer_timer.start(customer_timer.wait_time * randf_range(0.3, 1.0))
		elif customer_timer.time_left > target_wait:
			customer_timer.start(target_wait)
		if timerLabel and GameManager.isYOnScreen(global_position.y):
			timerLabel.visible = true
			timerLabel.text = "%.1fs" % customer_timer.time_left
	else:
		if not customer_timer.is_stopped():
			customer_timer.stop()
		if timerLabel:
			timerLabel.visible = false

# basic spawning label 
func spawnCode() -> void:
	spawnCodeLabel("code code code! +$", Color(0.0, 0.439, 0.0, 1.0), -120)
	codedTimes += 1
	# rarelt but upgradeable tips are collected the tips are orange color to differentiate
	if codedTimes >= (24/get_parent().upgrade2Multiplier):
		codedTimes = 0
		spawnCodeLabel("CLawde code! +$", Color(1.0, 0.439, 0.0, 1.0), -108)

## Pays out the office's earnings and shows a floating label for it.
func spawnCodeLabel(text: String, color: Color, offsetY: float) -> void:
	var amount: float = get_parent().amountEarned * get_parent().getEarningsMultiplier()
	GameManager.addCoins(amount)
	GameManager.spawnFloatingLabel(self, text + GameManager.coinCount(amount), global_position + Vector2(-130, offsetY), Color.WEB_GREEN, 15, "code", true)
