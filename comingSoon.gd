extends Control

## Displays the floor & hat planning document on one level below the bottom floor
## of Turtle Tower. Moved automatically by tower.gd whenever the tower expands down.

const LEVEL_HEIGHT: float = 1280.0

const PLANNING_TEXT: String = """
COMING SOON
------------------------------------------------------
sea turtle floor - boat unloading dock - IN PROGRESS 
big cargo ships come up to the harbour and the turtle supervises as it unloads and then maeks moeny for each package as a delivery fee

1. conveyorbelt speed faster - make the animation faster also need a new conveyor belt 
2. bigger packages adjust size and y distance
3. fancier ships - rush/fragile extra delivery fee chance
4. gas for faster ships to leave and a new one comes
5. more packages - level Multuiper

hats: captain hat, pirate hat(has special version), seagull hat(has specual version), 
need to draw: boats, packages, conveyor belts, special hats rush and fragile and precious cargo signs, harbour
------------------------------------------------------
space turlte floor - space party 
space turtle will be DJ and its a disco party
space turtles will come after unlcoking x high of turtle tower that it reaches space

upgrades:
1. better party higher entrance fee
2. better music DJ skills - more money
3. bigger speakers - more money
4. cosmic punch table - more money
5. more dancing turtles - levelMultipleir

hats: disco hat, 
need to draw: punch table, punch, speakers (pulsing music maker thing), dj booth, disco somehow, 
---------------------------------------------------------
space turtle floor - science black hole lab
turtels make money through throwing trash in and it coming out as treaseur
it can be good treasure or very rarely extra shiny treasure
treasure would be shiny stuff and random but could increase chances and earnings is based on the random treasure


upgrades: 
1. bigger trash giving bigger treasure
2. portal stability - more money
3. less cooldown faster throwing and processing and coming back out
4. quantum muleitpleir
5. more junk thrown in at once

hats: dark halo, science goggles, tech hat?
need to draw black hole, science lab, trash to throw in, treasure to come out, 
----------------------------------------------------
"""


func _ready() -> void:
	size = Vector2(720, LEVEL_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var title := Label.new()
	title.text = "COMING SOON"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(20, 120)
	title.size = Vector2(620, 60)
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color.BLACK)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title)

	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.text = PLANNING_TEXT
	body.position = Vector2(24, 185)
	body.size = Vector2(616, 1050)  # leaves room for the floor slider on the right
	body.scroll_active = true
	body.selection_enabled = true
	body.add_theme_color_override("default_color", Color.BLACK)
	body.add_theme_font_size_override("normal_font_size", 18)
	body.add_theme_font_size_override("bold_font_size", 20)
	add_child(body)

func moveToLevel(level: int) -> void:
	position = Vector2(0, -LEVEL_HEIGHT * level)
