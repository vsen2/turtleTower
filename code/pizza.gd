extends Node2D

@onready var dough: Sprite2D = $PizzaStoreDough
@onready var cheese: Sprite2D = $PizzaStoreCheese
@onready var pizzaBase: Sprite2D = $PizzaStoreFlatPizza
@onready var toppings: Array[Sprite2D] = [$toppings/pizzaPepper1, $toppings/pizzaPepper1, $toppings/pizzaPepper1, $toppings/pizzaPepper1]
@onready var sauce: Sprite2D = $PizzaStoreSauce

var dollars: int = 12
var moving: bool = true
var baseSpeed = 2

var beltSpeedMulti: float = 0.2 # upgradew 1 conveyor belt speed
var toppingsAmount: int = 3 # upgrade 2 toppings amound (*.25 upgrade per toppinmh)
var ingredientQuality: float = 1.0 # upgrade 3 better quality ingredients (x0.25 per 
var tips: int = 10 # tip amount (percentafge)
var pizzaAmount: int = 1 # upgrade 5 more pizzas but it should scale high enough eventually that the extra pizzas cost much more

var phase = 1



func _ready() -> void:
	pass # Replace with function body. hat is the function bodyaaaa coding
	
# Called every frame. 'delta' is the elapsed time since the previous frame. 
func _process(delta: float) -> void:
	# print("the pizza man is coming for you!!! why is sssslide the cheese man") 
	var speed = baseSpeed*beltSpeedMulti
	if phase == 1:
		global_position.y += speed*2
		var parent := get_parent()
		var parent_y: float = parent.global_position.y if parent and "global_position" in parent else 0.0
		if global_position.y - 317 > parent_y:
			phase = 2
	if phase == 2: # phase 2 moves down the conveyor slowly into the oven and adds cheese and tomatoe sauce and maybve toppings 
		
		
		global_position.x -= speed 
		if global_position.x < 500:
			phase = 3
	if phase == 3: # phase 3 is waiting to cook
		pizzaBase.visible = true # swithing pizza base and dough
		dough.visible = false # this makes the old doug
		if global_position.x < 450:
			sauce.visible = true # this makes the sauce visi
		if global_position.x < 400:
			cheese.visible = true # this makes sauce visibile
		if global_position.x < 350:
			showToppings()
		global_position.x -= speed 
		

func showToppings() -> void:
	for i in toppingsAmount:
		if toppings.size() >= i:
			toppings[i].visible = true
			
