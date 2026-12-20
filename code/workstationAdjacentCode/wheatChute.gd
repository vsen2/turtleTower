extends "res://code/workstationCode/workstation.gd"

const WHEAT_UNCUT := preload("res://assets/wheatfields/wheatfields-wheatPlant01.png")
const WHEAT_HALF_CUT := preload("res://assets/wheatfields/wheatfields-cutWheat.png")
const WHEAT_FULL_CUT := preload("res://assets/wheatfields/wheatfields-cutWheat.png")

const SWING_START := 40.0    
const SWING_END := -150.0    
const CUT_ANGLE := -90.0   
const RETURN_SPEED_MULT := 2.0

enum Phase { SWING, RETURN }

@export var baseChopSpeed := 60.0
@export var chopHeight := 1
@export var minWheatScale := 0.6

@onready var scythe: Sprite2D = $WheatfieldsScythe
# Order matters: plants are revealed in this order as wheatLvl goes up.
@onready var wheatPlants: Array[Sprite2D] = [
	$wheatGroup1/WheatfieldsWheatPlant04,
	$wheatGroup1/WheatfieldsWheatPlant11,
	$wheatGroup1/WheatfieldsWheatPlant03,
	$wheatGroup1/WheatfieldsWheatPlant09,
	$wheatGroup1/WheatfieldsWheatPlant07,
	$wheatGroup1/WheatfieldsWheatPlant12,
	$wheatGroup1/WheatfieldsWheatPlant01,
	$wheatGroup1/WheatfieldsWheatPlant06,
	$wheatGroup1/WheatfieldsWheatPlant08,
	$wheatGroup1/WheatfieldsWheatPlant10,
	$wheatGroup1/WheatfieldsWheatPlant05,
	$wheatGroup1/WheatfieldsWheatPlant02,
]

@onready var looseWheat: Array[Sprite2D] = [
	$harvestedWheat/WheatfieldsWheat, 
	$harvestedWheat/WheatfieldsWheat2, 
	$harvestedWheat/WheatfieldsWheat3, 
	$harvestedWheat/WheatfieldsWheat4, 
	$harvestedWheat/WheatfieldsWheat5, 
	$harvestedWheat/WheatfieldsWheat6, 
]

var _phase := Phase.SWING
var _baseScales: Array[Vector2] = []  # each plant's starting scale
var _hasCut := false                  # so _cut_wheat() only runs once per swing
var _speedJitter := 1.0               # each station runs slightly faster/slower so they drift apart


func _ready() -> void:
	super()
	add_to_group("job_spots")
	z_index = 10
	# Wheat plants draw at 8 (10 - 2), the chute at 10, and the scythe at 16 (10 + 6),
	# so the worker at 9 is behind the chute and scythe, in front of the wheat.
	workerZIndex = z_index - 1
	for wheat in wheatPlants:
		_baseScales.append(wheat.scale)
	_update_visible_plants()
	# Start each station at a random point in its swing so they don't all move together.
	scythe.rotation_degrees = randf_range(SWING_END, SWING_START)
	_phase = Phase.SWING if randf() < 0.5 else Phase.RETURN
	_speedJitter = randf_range(0.85, 1.15)


func refresh() -> void:
	if not is_node_ready():
		return  # _ready() calls this once the child nodes exist
	self_modulate = Color.WHITE if unlocked else Color.GRAY


func _process(delta: float) -> void:
	_update_visible_plants()
	if not hasWorker or not unlocked:
		scythe.visible = false
		return
	scythe.visible = true
	for i in looseWheat.size():
		if looseWheat[i].visible == true:
			looseWheat[i].global_position.y += get_parent().upgrade1Multiplier
		if looseWheat[i].global_position.y >= global_position.y - 50:
			looseWheat[i].visible = false
			get_parent().wheatCurrentlyProccessing += 1 
			looseWheat[i].global_position.y -= 80
	match _phase:
		Phase.SWING:
			scythe.rotation_degrees -= baseChopSpeed * _speedJitter * get_parent().upgrade1Multiplier * delta
			_shrink_wheat()
			if not _hasCut and scythe.rotation_degrees <= CUT_ANGLE:
				_cut_wheat()
				_hasCut = true
			if scythe.rotation_degrees <= SWING_END:
				scythe.rotation_degrees = SWING_END
				_phase = Phase.RETURN
				spawnHarvestedWheat()

		Phase.RETURN:
			scythe.rotation_degrees += baseChopSpeed * _speedJitter * get_parent().upgrade1Multiplier * RETURN_SPEED_MULT * delta
			if scythe.rotation_degrees >= SWING_START:
				scythe.rotation_degrees = SWING_START
				_phase = Phase.SWING
				_regrow_wheat()

func spawnHarvestedWheat() -> void:
	if not is_node_ready():
		return  # setter can run before the nodes exist
	for i in looseWheat.size():
		looseWheat[i].visible = i < (get_parent().upgrade5Multiplier+1)

func _is_working() -> bool:
	return unlocked and hasWorker


func _update_visible_plants() -> void:
	if not is_node_ready():
		return  # setter can run before the nodes exist
	for i in wheatPlants.size():
		wheatPlants[i].visible = i < (get_parent().upgrade5Multiplier+1) * 2
		wheatPlants[i].z_index = -2


func _shrink_wheat() -> void:
	# 0.0 at the start of the swing, 1.0 at the end
	var progress := inverse_lerp(SWING_START, SWING_END, scythe.rotation_degrees)
	progress = clampf(progress, 0.0, 1.0)
	var factor := lerpf(1.0, minWheatScale, progress)
	for i in wheatPlants.size():
		if wheatPlants[i].visible:
			wheatPlants[i].scale = _baseScales[i] * factor


func _cut_wheat() -> void:
	var cut_texture: Texture2D
	if chopHeight == 1:
		cut_texture = WHEAT_HALF_CUT
	elif chopHeight > 1:
		cut_texture = WHEAT_FULL_CUT
	else:
		return
	for wheat in wheatPlants:
		if wheat.visible:
			wheat.texture = cut_texture

func _regrow_wheat() -> void:
	_hasCut = false
	for i in wheatPlants.size():
		wheatPlants[i].texture = WHEAT_UNCUT
		wheatPlants[i].scale = _baseScales[i]
