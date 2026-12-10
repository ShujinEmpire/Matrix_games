extends Control

@onready var feed_label: Label = $FeedButton/feed_label
@onready var water_label: Label = $WaterButton/water_label
@onready var care_label: Label = $CareButton/care_label
@onready var feed: TextureButton = $FeedButton
@onready var water: TextureButton = $WaterButton
@onready var care: TextureButton = $CareButton
@onready var game: Node2D = $".."
@onready var coins : int
@onready var plant_health : int
@onready var plant_hydrate : int
@onready var plant_growth : int
@onready var click: AudioStreamPlayer2D = $"../click"
@onready var water_inv: Control = $"../water_inv"
@onready var game_ui: Control = $"."
@onready var settings: Button = $"../settings2"
@onready var button_manager: Control = $"../button_manager2"
@onready var fert_inv: Control = $"../fert_inv"
@onready var minigame_scene = preload("res://scenes/minigame.tscn")
@onready var active_minigame = null
@onready var coins_gained: Label = $coins_gained
@onready var animation_coins: AnimationPlayer = $coins_gained/AnimationCoins
@onready var caterpillar_sign: TextureRect = $CareButton/Caterpillar_sign
@onready var money: AudioStreamPlayer2D = $money


func _on_feed_button_pressed() -> void:
	click.play()
	$"../Background".modulate = 'afafaf'
	button_manager.visible = false
	game_ui.hide()
	settings.hide()
	fert_inv.show()

func _on_feed_button_mouse_entered() -> void:
	if feed.disabled:
		return
	else:
		feed_label.add_theme_color_override("font_color", Color.WHITE)


func _on_feed_button_mouse_exited() -> void:
	feed_label.add_theme_color_override("font_color", Color("373c29"))




func _on_water_button_pressed() -> void:
	click.play()
	$"../Background".modulate = 'afafaf'
	button_manager.visible = false
	game_ui.hide()
	settings.hide()
	water_inv.show()


func _on_water_button_mouse_entered() -> void:
	if water.disabled:
		return
	else:
		water_label.add_theme_color_override("font_color", Color.WHITE)

 
func _on_water_button_mouse_exited() -> void:
	water_label.add_theme_color_override("font_color", Color("373c29"))




func _on_care_button_pressed() -> void:
	click.play()
	if is_instance_valid(active_minigame):
		return
		
	hide_buttons()
	game.hide_game()
	
	active_minigame = minigame_scene.instantiate()
	active_minigame.finished.connect(_on_minigame_finished)
	add_child(active_minigame)
	

func _on_care_button_mouse_entered() -> void:
	if care.disabled:
		return
	else:
		care_label.add_theme_color_override("font_color", Color.WHITE)


func _on_care_button_mouse_exited() -> void:
	care_label.add_theme_color_override("font_color", Color("373c29"))
	


func _on_minigame_finished(coins_earned: int) -> void:
	game.add_coins(coins_earned)

	active_minigame.queue_free()
	active_minigame = null
	
	show_buttons()
	game.show_game()
	caterpillar_sign.hide()
	care.disabled = true
	
	game.set_invasion_false()
	money.play()
	coins_gained.text = "Coins Gained: " + str(coins_earned)
	coins_gained.show()
	animation_coins.play("coins_gained")
	await animation_coins.animation_finished
	coins_gained.hide()

func show_cat() -> void:
	caterpillar_sign.show()

func hide_buttons() -> void:
	feed.hide()
	water.hide()
	care.hide()
	
func show_buttons() -> void:
	feed.show()
	water.show()
	care.show()
