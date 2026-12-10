extends Control

@onready var not_enough_fert: Label = $fert_panel/not_enough
@onready var animation_fert: AnimationPlayer = $fert_panel/not_enough/animationFert
@onready var game: Node2D = $".."
@onready var click: AudioStreamPlayer2D = $"../click"
@onready var fert_inv: Control = $"."
@onready var button_manager: Control = $"../button_manager2"
@onready var game_ui: Control = $"../GameUI"
@onready var settings: Button = $"../settings2"
@onready var inventory : Dictionary
@onready var ammount : int
@onready var small_owned: Label = $fert_panel/small_fert/small_owned
@onready var med_owned: Label = $fert_panel/med_fert/med_owned
@onready var large_owned: Label = $fert_panel/large_fert/large_owned
@onready var cur_growth : int
@onready var cur_growth_max : int


func _on_fert_panel_visibility_changed() -> void:
	inventory = game.get_inv()
	ammount = inventory["small_fert"]
	small_owned.text = "Owned: " + str(ammount)
	ammount = inventory["med_fert"]
	med_owned.text = "Owned: " + str(ammount)
	ammount = inventory["large_fert"]
	large_owned.text = "Owned: " + str(ammount)



func not_enough() -> void:
	not_enough_fert.show()
	animation_fert.play("fade")
	await animation_fert.animation_finished
	not_enough_fert.hide()




func _on_small_fert_pressed() -> void:
	click.play()
	cur_growth_max = game.get_max_growth()
	inventory = game.get_inv()
	ammount = inventory["small_fert"]
	cur_growth = game.get_growth()
	if ammount <= 0:
		not_enough_fert.text = "YOU DON'T HAVE ANY"
		not_enough()
		return
	elif cur_growth >= cur_growth_max:
		not_enough_fert.text = "      Growth IS FULL"
		not_enough()
		return
	else:
		ammount -= 1
		ammount = clamp(ammount, 0, 1000)
		inventory["small_fert"] = ammount
		small_owned.text = "Owned: " + str(ammount)
		game.add_growth(5)


func _on_med_fert_pressed() -> void:
	click.play()
	cur_growth_max = game.get_max_growth()
	inventory = game.get_inv()
	ammount = inventory["med_fert"]
	cur_growth = game.get_growth()
	if ammount <= 0:
		not_enough_fert.text = "YOU DON'T HAVE ANY"
		not_enough()
		return
	elif cur_growth >= cur_growth_max:
		not_enough_fert.text = "      Growth IS FULL"
		not_enough()
		return
	else:
		ammount -= 1
		ammount = clamp(ammount, 0, 1000)
		inventory["med_fert"] = ammount
		med_owned.text = "Owned: " + str(ammount)
		game.add_growth(10)


func _on_large_fert_pressed() -> void:
	click.play()
	cur_growth_max = game.get_max_growth()
	inventory = game.get_inv()
	ammount = inventory["large_fert"]
	cur_growth = game.get_growth()
	if ammount <= 0:
		not_enough_fert.text = "YOU DON'T HAVE ANY"
		not_enough()
		return
	elif cur_growth >= cur_growth_max:
		not_enough_fert.text = "      Growth IS FULL"
		not_enough()
		return
	else:
		ammount -= 1
		ammount = clamp(ammount, 0, 1000)
		inventory["large_fert"] = ammount
		large_owned.text = "Owned: " + str(ammount)
		game.add_growth(15)


func _on_exit_fert_pressed() -> void:
	click.play()
	$"../Background".modulate = 'ffffff'
	button_manager.visible = true
	game_ui.show()
	settings.show()
	fert_inv.hide()
