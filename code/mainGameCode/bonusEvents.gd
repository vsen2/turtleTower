extends Node

## Spawns occasional clickable seagulls on the Beach floor that drop bonus coins
## or a free Hat Coin when clicked.

@export var minWaitSeconds: float = 20.0
@export var maxWaitSeconds: float = 45.0
@export var hatCoinChance: float = 0.25  # 25% chance to drop a free Hat Coin
@export var seagullTexture: Texture2D = preload("res://assets/beach/seagull.png")

var _spawn_timer: Timer
var _active_seagull: Control = null

func _ready() -> void:
	_spawn_timer = Timer.new()
	_spawn_timer.one_shot = true
	_spawn_timer.timeout.connect(_onSpawnTimeout)
	add_child(_spawn_timer)
	_spawn_timer.start(randf_range(8.0, 18.0))

func _getCurrentBeachFloor() -> Control:
	var main := get_parent().get_parent() if get_parent() else null
	if main == null or not "floorNavigator" in main or main.floorNavigator == null:
		return null
	var current_level: int = main.floorNavigator.floorLevel
	for f in main.getFloors():
		if f.floorNumber == current_level and String(f.floor_id).begins_with("beach"):
			return f
	return null

func _onSpawnTimeout() -> void:
	if not is_instance_valid(_active_seagull):
		var beach_floor := _getCurrentBeachFloor()
		if beach_floor != null:
			spawnSeagull(beach_floor)
	_spawn_timer.start(randf_range(minWaitSeconds, maxWaitSeconds))

func spawnSeagull(beach_floor: Control) -> void:
	var gull := BeachSeagull.new()
	gull.seagull_texture = seagullTexture
	gull.z_index = 40
	gull.clicked.connect(_onSeagullClicked)
	beach_floor.add_child(gull)
	_active_seagull = gull

func _onSeagullClicked(gull: Control, click_global_pos: Vector2) -> void:
	var beach_floor := gull.get_parent()
	if randf() < hatCoinChance:
		GameManager.hat_coins += 1
		GameManager.spawnFloatingLabel(
			beach_floor,
			"+1 Hat Coin! (Seagull!)",
			click_global_pos + Vector2(-90, -30),
			Color.GOLD, 28, "", false, 40.0, 0.9, 1.1
		)
	else:
		var cps: float = GameManager.getCoinsPerSecond()
		var bonus: float = maxf(25.0, cps * 20.0)
		GameManager.addCoins(bonus, false)
		GameManager.spawnFloatingLabel(
			beach_floor,
			"+%s coins! (Seagull!)" % GameManager.coinCount(bonus),
			click_global_pos + Vector2(-90, -30),
			Color.WEB_GREEN, 28, "", false, 40.0, 0.9, 1.1
		)

	var main := get_parent().get_parent() if get_parent() else null
	if main and main.has_method("saveGame"):
		main.saveGame()

	# Quick pop-and-fade animation on click.
	var tween := gull.create_tween().set_parallel(true)
	tween.tween_property(gull, "scale", Vector2(1.4, 1.4), 0.2)
	tween.tween_property(gull, "modulate:a", 0.0, 0.2)
	tween.chain().tween_callback(gull.queue_free)


## Clickable seagull using assets/beach/seagull.png that flies across the Beach floor.
class BeachSeagull extends Control:
	signal clicked(gull: Control, click_global_pos: Vector2)

	var seagull_texture: Texture2D = null
	var _dir: float = 1.0
	var _speed: float = 135.0
	var _base_y: float = 280.0
	var _time: float = 0.0
	var _collected: bool = false
	var _sprite: TextureRect = null

	func _ready() -> void:
		size = Vector2(120, 72)
		pivot_offset = size / 2.0
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		_dir = 1.0 if randf() < 0.5 else -1.0
		_speed = randf_range(120.0, 165.0)
		_base_y = randf_range(180.0, 520.0)
		var start_x: float = -130.0 if _dir > 0.0 else 730.0
		position = Vector2(start_x, _base_y)

		_sprite = TextureRect.new()
		_sprite.texture = seagull_texture
		_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_sprite.size = size
		_sprite.pivot_offset = size / 2.0
		_sprite.flip_h = _dir < 0.0
		_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_sprite)

	func _process(delta: float) -> void:
		if _collected:
			return
		_time += delta
		position.x += _dir * _speed * delta
		position.y = _base_y + sin(_time * 4.5) * 18.0
		# Gentle vertical flap animation on the seagull sprite.
		if _sprite:
			_sprite.scale.y = 1.0 + sin(_time * 8.0) * 0.2
		if (_dir > 0.0 and position.x > 820.0) or (_dir < 0.0 and position.x < -200.0):
			queue_free()

	func _gui_input(event: InputEvent) -> void:
		if _collected:
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			_collected = true
			accept_event()
			clicked.emit(self, global_position + size * 0.5)
