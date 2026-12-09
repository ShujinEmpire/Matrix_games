extends Panel

@onready var shop_panel: Panel = $"."
@onready var click: AudioStreamPlayer2D = $"../click"
@onready var plant: Node2D = $"../plant"
@onready var button_manager: Control = $"../button_manager2"
@onready var game_ui: Control = $"../GameUI"
@onready var background: Sprite2D = $"../Background"
@onready var settings: Button = $"../settings2"
@onready var game: Node2D = $".."
@onready var coins : int 
@onready var not_enough_coins: Label = $not_enough
@onready var animation_coins: AnimationPlayer = $not_enough/animationCoins


func not_enough() -> void:
	not_enough_coins.show()
	animation_coins.play("fade")
	await animation_coins.animation_finished
	not_enough_coins.hide()

func _on_exit_shop_pressed() -> void:
	click.play()
	background.modulate = 'ffffff'
	plant.show()
	shop_panel.hide()
	button_manager.visible = true
	game_ui.show()
	settings.show()


func _on_small_fert_pressed() -> void:
	click.play()
	coins = game.get_coins()
	
	if coins < 5:
		not_enough()
		return
	else:
		game.sub_coins(5)
		game.inc_small_fert()


func _on_med_fert_pressed() -> void:
	click.play()
	coins = game.get_coins()
	if coins < 10:
		not_enough()
		return
	else:
		game.sub_coins(10)
		game.inc_med_fert()



func _on_big_fert_pressed() -> void:
	click.play()
	coins = game.get_coins()
	if coins < 15:
		not_enough()
		return
	else:
		game.sub_coins(15)
		game.inc_large_fert()


func _on_water_cup_pressed() -> void:
	click.play()
	coins = game.get_coins()
	if coins < 5:
		not_enough()
		return
	else:
		game.sub_coins(5)
		game.inc_water_cup()



func _on_water_botle_pressed() -> void:
	click.play()
	coins = game.get_coins()
	if coins < 10:
		not_enough()
		return
	else:
		game.sub_coins(10)
		game.inc_water_bottle()



func _on_water_can_pressed() -> void:
	click.play()
	coins = game.get_coins()
	if coins < 15:
		not_enough()
		return
	else:
		game.sub_coins(15)
		game.inc_water_can()
