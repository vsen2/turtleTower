extends Node2D

@onready var dough: Sprite2D = $PizzaStoreDough
@onready var cheese: Sprite2D = $PizzaStoreCheese
@onready var pizzaBase: Sprite2D = $PizzaStoreFlatPizza
@onready var toppingsContainer: Control = $toppings
@onready var toppings: Array[Sprite2D] = [
	$toppings/pizzaPepper1,
	$toppings/pizzaPepper2,
	$toppings/pizzaPepper3,
	$toppings/pizzaPepper4,
	$toppings/carrotPizza,
	$toppings/carrotPizza2,
]
@onready var sauce: Sprite2D = $PizzaStoreSauce

var dollars: int = 12
var moving: bool = true
var baseSpeed: float = 0.3

var beltSpeedMulti: float = 0 # upgradew 1 conveyor belt speed
var toppingsAmount: int = 3 # upgrade 2 toppings amound (*.25 upgrade per toppinmh)
var ingredientQuality: float = 1.0 # upgrade 3 better quality ingredients (x0.25 per 
var tips: int = 0 # tip amount (percentafge)
var pizzaAmount: int = 1 # upgrade 5 more pizzas but it should scale high enough eventually that the extra pizzas cost much more

var phase = 1
var beltY: float = 317.0
var amountEarned: int
var madeMoney: bool = false
var toppingsShown: bool = false
var baking: bool = false


func _ready() -> void:
	amountEarned = dollars*ingredientQuality*(1 + toppingsAmount/4.0)
	toppings.shuffle()
	toppingsContainer.visible = false
	for topping in toppings:
		topping.visible = false
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame. 
func _process(delta: float) -> void:
	# print("the pizza man is coming for you!!! why is sssslide the cheese man") 
	var speed = baseSpeed*beltSpeedMulti
	if phase == 1:
		global_position.y += speed*2
		if global_position.y >= beltY:
			global_position.y = beltY
			phase = 2
	if phase == 2: # phase 2 moves down the conveyor slowly into the oven and adds cheese and tomatoe sauce and maybve toppings 
		global_position.x -= speed 
		if global_position.x < 500:
			phase = 3
	if phase == 3: # phase 3 is adding all the toppings and going through the oven
		pizzaBase.visible = true # swithing pizza base and dough
		dough.visible = false # this makes the old doug
		if global_position.x < -100:
			queue_free()
		elif global_position.x < 20 and not madeMoney:
			var floor_node := get_parent()
			if floor_node and not floor_node.has_method("getEarningsMultiplier"):
				floor_node = floor_node.get_parent()
			var floor_mult: float = floor_node.getEarningsMultiplier() if floor_node and floor_node.has_method("getEarningsMultiplier") else 1.0
			var earned: float = amountEarned * floor_mult
			GameManager.addCoins(earned)
			GameManager.spawnFloatingLabel(self, "+$%s" % GameManager.coinCount(earned), get_parent().global_position + Vector2(-100,-70), Color.WEB_GREEN, 25, "", true)
			if tips > 0:
				var tip_earned: float = earned * (tips / 100.0)
				GameManager.addCoins(tip_earned)
				GameManager.spawnFloatingLabel(self, "+$%s tips" % GameManager.coinCount(tip_earned), get_parent().global_position + Vector2(-100,-50), Color.WEB_GREEN, 25, "", true)
			madeMoney = true
		elif global_position.x < 180:
			if not baking:
				baking = true
				var tween := create_tween()
				tween.tween_property(pizzaBase, "modulate", Color(0.878, 0.643, 0.171, 1.0), 2.0)
				tween.tween_property(cheese, "modulate", Color(0.872, 0.839, 0.621, 1.0), 2.0)
		elif global_position.x < 300:
			showToppings()
		elif global_position.x < 400:
			cheese.visible = true # this makes sauce visibile 
		elif global_position.x < 450:
			sauce.visible = true # this makes the sauce visible
		global_position.x -= speed 
		

func showToppings() -> void:
	if toppingsShown:
		return
	toppingsShown = true
	toppingsContainer.visible = true
	for i in toppingsAmount:
		if i < toppings.size():
			toppings[i].visible = true
			
