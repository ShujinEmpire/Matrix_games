extends Control

@onready var game: Node2D = $".."
@onready var click: AudioStreamPlayer2D = $"../click"
@onready var drink: AudioStreamPlayer2D = $drink
@onready var water_inv: Control = $"."
@onready var button_manager: Control = $"../button_manager2"
@onready var game_ui: Control = $"../GameUI"
@onready var settings: Button = $"../settings2"
@onready var inventory : Dictionary
@onready var ammount : int
@onready var not_enough_water: Label = $water_panel/not_enough
@onready var animation_water: AnimationPlayer = $water_panel/not_enough/animationWater
@onready var cup_owned: Label = $water_panel/water_cup/cup_owned
@onready var bottle_owned: Label = $water_panel/water_bottle/bottle_owned
@onready var can_owned: Label = $water_panel/water_can/Can_owned
@onready var cur_water : int

func _on_panel_visibility_changed() -> void:
	inventory = game.get_inv()
	ammount = inventory["water_cup"]
	cup_owned.text = "Owned: " + str(ammount)
	ammount = inventory["water_bottle"]
	bottle_owned.text = "Owned: " + str(ammount)
	ammount = inventory["water_can"]
	can_owned.text = "Owned: " + str(ammount)


func not_enough() -> void:
	not_enough_water.show()
	animation_water.play("fade")
	await animation_water.animation_finished
	not_enough_water.hide()

func _on_water_cup_pressed() -> void:
	click.play()
	inventory = game.get_inv()
	ammount = inventory["water_cup"]
	cur_water = game.get_hydrate()
	if ammount <= 0:
		not_enough_water.text = "YOU DON'T HAVE ANY"
		not_enough()
		return
	elif cur_water >= 100:
		not_enough_water.text = "      WATER IS FULL"
		not_enough()
		return
	else:
		ammount -= 1
		ammount = clamp(ammount, 0, 1000)
		inventory["water_cup"] = ammount
		cup_owned.text = "Owned: " + str(ammount)
		drink.play()
		game.add_hydrate(5)
		

func _on_water_botle_pressed() -> void:
	click.play()
	inventory = game.get_inv()
	ammount = inventory["water_bottle"]
	cur_water = game.get_hydrate()
	if ammount <= 0:
		not_enough_water.text = "YOU DON'T HAVE ANY"
		not_enough()
		return
	elif cur_water >= 100:
		not_enough_water.text = "      WATER IS FULL"
		not_enough()
		return
	else:
		ammount -= 1
		ammount = clamp(ammount, 0, 1000)
		inventory["water_bottle"] = ammount
		bottle_owned.text = "Owned: " + str(ammount)
		drink.play()
		game.add_hydrate(10)

func _on_water_can_pressed() -> void:
	click.play()
	inventory = game.get_inv()
	ammount = inventory["water_can"]
	cur_water = game.get_hydrate()
	if ammount <= 0:
		not_enough_water.text = "YOU DON'T HAVE ANY"
		not_enough()
		return
	elif cur_water >= 100:
		not_enough_water.text = "      WATER IS FULL"
		not_enough()
		return
	else:
		ammount -= 1
		ammount = clamp(ammount, 0, 1000)
		inventory["water_can"] = ammount
		can_owned.text = "Owned: " + str(ammount)
		drink.play()
		game.add_hydrate(15)



func _on_exit_water_pressed() -> void:
	click.play()
	$"../Background".modulate = 'ffffff'
	button_manager.visible = true
	game_ui.show()
	settings.show()
	water_inv.hide()
