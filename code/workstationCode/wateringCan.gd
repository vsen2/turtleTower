extends "res://code/workstationCode/workstation.gd"

@export var timerLength: float = 10.0


var workerFacingleft: bool = true
var baseSpeed: float = 0.5

@onready var pots: Array[Sprite2D] = [$pot1, $pot2, $pot3, $pot4, $pot5, $pot6, $pot7, $pot8, $pot9, $pot10, $pot11, $pot12, $pot13, $pot14]
@onready var light: Sprite2D = $Light
@onready var lamp: Button = $GrowLamp

var workerSpeed: float = 1.0
var rareSeedChance: int = 1
var sunlampMulti: float = 1.0
var fertilizerSpeed: float = 1.0
var amountOfPots: int = 1

func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10
	workerZIndex = 11  # Background is 9 (10 - 1), pots are 12..16 (10 + 2..6)

func _process(_delta: float) -> void:
	if hasWorker and worker:
		workerSpeed = get_parent().upgrade1Multiplier
		rareSeedChance = get_parent().upgrade2Multiplier
		sunlampMulti = get_parent().upgrade3Multiplier
		fertilizerSpeed = get_parent().upgrade4Multiplier
		amountOfPots = get_parent().upgrade5Multiplier
		
		var limit = amountOfPots
		if amountOfPots > 13:
			limit = 13
		for i in limit:
			pots[i].visible = true
			
		if sunlampMulti > 1:
			lamp.visible = true 
			light.self_modulate.a = 1.0
			light.modulate.a = clampf((sunlampMulti - 1.0) * 0.07, 0.0, 1.0)
		
		if not worker.sprite.is_playing():
			worker.sprite.play("default")
			
		if workerFacingleft:
			worker.global_position.x -= baseSpeed*workerSpeed
			if worker.global_position.x <= 100:
				workerFacingleft = false
				worker.setFacing(true)
		else:
			worker.global_position.x += baseSpeed*workerSpeed
			if worker.global_position.x >= 600:
				workerFacingleft = true
				worker.setFacing(false)


func _on_grow_lamp_pressed() -> void:
	light.visible = not light.visible
