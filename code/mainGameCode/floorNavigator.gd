extends Node

signal floor_changed(new_floor: int)

var camera: Camera2D
var slider: VSlider
var label: Label

const LEVEL_HEIGHT: float = 1280.0

var floorLimits = Vector2(1, -1)   # x = highest floor, y = lowest floor
var floorLevel: int = 0

var cameraStartY: float = 0.0
var _camera_tween: Tween

func _ready() -> void:
	cameraStartY = camera.position.y
	setupFloorSlider()

func _isMouseOverTurtleMenu() -> bool:
	var main := get_parent()
	if main == null or not "ui" in main or main.ui == null:
		return false
	var turtle_ui: Control = main.ui.turtleUI
	if turtle_ui == null or not turtle_ui.visible:
		return false
	var panel: Sprite2D = main.ui.turtleFile1
	if panel == null or panel.texture == null:
		return true
	var panel_size: Vector2 = panel.texture.get_size() * panel.global_scale.abs()
	var top_left: Vector2 = panel.global_position
	if panel.centered:
		top_left -= panel_size / 2.0
	var rect := Rect2(top_left, panel_size)
	return rect.has_point(get_viewport().get_mouse_position())

func _isAllHatsOpen() -> bool:
	var main := get_parent()
	if main == null or not "ui" in main or main.ui == null:
		return false
	var all_hats_scroll: ScrollContainer = main.ui.allHatsScroll
	return all_hats_scroll != null and all_hats_scroll.is_visible_in_tree()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.is_pressed()):
		return
	var wheel: InputEventMouseButton = event
	if wheel.button_index != MOUSE_BUTTON_WHEEL_UP and wheel.button_index != MOUSE_BUTTON_WHEEL_DOWN:
		return
	if _isMouseOverTurtleMenu() or _isAllHatsOpen():
		return
	if wheel.button_index == MOUSE_BUTTON_WHEEL_UP:
		goToFloor(floorLevel + 1)
	elif wheel.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		goToFloor(floorLevel - 1)

func setupFloorSlider() -> void:
	slider.min_value = floorLimits.y      # lowest floor
	slider.max_value = floorLimits.x      # highest floor
	slider.step = 1
	slider.value_changed.connect(func(v: float) -> void: goToFloor(int(v)))

	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.96, 0.95, 0.9)
	track.border_color = Color.BLACK
	track.set_border_width_all(4)
	track.set_corner_radius_all(14)
	track.content_margin_left = 14
	track.content_margin_right = 14
	slider.add_theme_stylebox_override("slider", track)

	var empty := StyleBoxEmpty.new()
	slider.add_theme_stylebox_override("grabber_area", empty)
	slider.add_theme_stylebox_override("grabber_area_highlight", empty)

	# White circle with a black outline
	slider.add_theme_icon_override("grabber", makeCircle(44, Color.WHITE))
	slider.add_theme_icon_override("grabber_highlight", makeCircle(44, Color(1.0, 1.0, 1.0, 1.0)))
	slider.tick_count = 0
	label.add_theme_font_size_override("font_size", 22)

	# Place the label once the slider has its real size
	updateFloorLabel.call_deferred()

func makeCircle(diameter: int, fill: Color) -> Texture2D:
	var grad := Gradient.new()
	grad.set_offset(0, 0.0)
	grad.set_color(0, fill)
	grad.set_offset(1, 1.0)
	grad.set_color(1, Color(0, 0, 0, 0))
	grad.add_point(0.74, fill)
	grad.add_point(0.78, Color.BLACK)
	grad.add_point(0.94, Color.BLACK)
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = diameter
	tex.height = diameter
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex

func setFloorLimits(min_level: int, max_level: int) -> void:
	floorLimits = Vector2(max_level, min_level)
	floorLevel = clampi(floorLevel, min_level, max_level)
	if slider:
		slider.min_value = floorLimits.y
		slider.max_value = floorLimits.x
		slider.set_value_no_signal(floorLevel)
		updateFloorLabel()

func goToFloor(level: int, instant: bool = false) -> void:
	var old_level: int = floorLevel
	floorLevel = clampi(level, int(floorLimits.y), int(floorLimits.x))
	var target_y: float = cameraStartY + floorLevel * LEVEL_HEIGHT * -1

	# Stop any slide already in progress so fast scrolling doesn't stack tweens
	if _camera_tween and _camera_tween.is_valid():
		_camera_tween.kill()

	if instant:
		camera.position.y = target_y
	else:
		# Longer slides take a bit longer, capped so jumping many floors stays snappy
		var duration: float = minf(0.25 + 0.08 * abs(floorLevel - old_level), 1.0)
		_camera_tween = create_tween()
		_camera_tween.tween_property(camera, "position:y", target_y, duration) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	slider.set_value_no_signal(floorLevel)
	updateFloorLabel()
	if floorLevel != old_level:
		floor_changed.emit(floorLevel)

func updateFloorLabel() -> void:
	label.text = "%d" % floorLevel

	# Where the circle is: 0 = lowest floor, 1 = highest floor
	var ratio: float = 0.5
	if floorLimits.x != floorLimits.y:
		ratio = inverse_lerp(floorLimits.y, floorLimits.x, float(floorLevel))
	var grab_h: float = slider.get_theme_icon("grabber").get_height()
	var travel: float = slider.size.y - grab_h
	var handle_y: float = slider.position.y + grab_h / 2.0 + travel * (1.0 - ratio)

	# Center the number inside the circle
	var grab_w: float = slider.get_theme_icon("grabber").get_width()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE  # let clicks reach the slider
	label.size = Vector2(grab_w, grab_h)
	label.position = Vector2(
		slider.position.x + slider.size.x / 2.0 - grab_w / 2.0,
		handle_y - grab_h / 2.0)
