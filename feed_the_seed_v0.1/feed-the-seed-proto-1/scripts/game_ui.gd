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
	print("Care")


func _on_care_button_mouse_entered() -> void:
	if care.disabled:
		return
	else:
		care_label.add_theme_color_override("font_color", Color.WHITE)


func _on_care_button_mouse_exited() -> void:
	care_label.add_theme_color_override("font_color", Color("373c29"))
