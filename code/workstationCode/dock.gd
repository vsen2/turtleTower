extends "res://code/workstationCode/workstation.gd"

@onready var theTipsyTurtle: Sprite2D = $TheTipsyTurtle
@onready var cargo: Sprite2D = $CargoShipBand
@onready var cargoGold: Sprite2D = $CargoShipGold
@onready var beltAnimated: AnimatedSprite2D = $belt/movingBelt
@onready var beltAnimated2: AnimatedSprite2D = $belt2/movingBelt

var boatSpeed: float = 0.5
var boatMoving: bool = false
var movingUp: int = 30
var movingDown: int = 0

func _ready() -> void:
	print(cargo.global_position)
	super()
	add_to_group("job_spots")
	z_index = 10

func _process(_delta: float) -> void:
	if hasWorker and unlocked:
		worker.scale = Vector2(0.4, 0.4)
		worker.rotation_degrees = 30
		beltAnimated.play("default")
		beltAnimated2.play("default")

	if boatMoving:
		moveBoat("cargo")
		if movingUp > 0:
			movingUp -= 1
			cargo.global_position.y -= 0.02
			if movingUp == 0:
				movingDown = 30
		else:
			movingDown -= 1
			cargo.global_position.y += 0.02
			if movingDown == 0:
				movingUp = 30
			
func moveBoat(boatType: String) -> void:
	if boatType == "cargo":
		if cargo.global_position.x > 575:
			cargo.global_position.x -= boatSpeed
	print("testing coding")
	if boatType == "tiny boat the tipsy turtle":
		if theTipsyTurtle.global_position.x > 575:
			theTipsyTurtle



# button for testing
func _on_button_pressed() -> void:
	boatMoving = true
	print("boat summoned")
	
