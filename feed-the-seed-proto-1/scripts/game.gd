extends Node2D

var day:int = 1
var button_type = null
var prob:float 

@onready var coins : int
@onready var fade_scream: AnimationPlayer = $fade_transition/fade_scream
@onready var click: AudioStreamPlayer2D = $click
@onready var button_manager: Control = $button_manager2
@onready var plant_health : int
@onready var plant_growth_max : int
@onready var plant_hydrate : int
@onready var plant_growth : int
@onready var plant_is_seed : bool
@onready var plant_is_sprout : bool
@onready var plant_is_grown : bool
@onready var inventory : Dictionary
@onready var plant_stage: Label = $plant_stage
@onready var day_label: Label = $day_label
@onready var plant: Node2D = $plant
@onready var game_ui: Control = $GameUI
@onready var shop: Button = $button_manager2/shop
@onready var advance_day: Button = $button_manager2/advance_day
@onready var feed: TextureButton = $GameUI/FeedButton
@onready var water: TextureButton = $GameUI/WaterButton
@onready var care: TextureButton = $GameUI/CareButton
@onready var plant_bars: Control = $plant_bars
@onready var returned : bool
@onready var stage
@onready var done_tutorial : bool = false
@onready var invasion : bool

func _ready() -> void:
	if get_tree().has_meta("retry_from_game_over"):
		get_tree().remove_meta("retry_from_game_over")
		returned = true
		$"returned".play()
	
	inventory = {
		"small_fert" : 0,
		"med_fert" : 0,
		"large_fert" : 0,
		"water_cup" : 0,
		"water_bottle" : 0,
		"water_can" : 0
	}
	coins = 50
	plant_health = 100
	plant_hydrate = 100
	plant_growth_max = 100
	plant_growth = 0
	plant_is_seed = true
	plant_is_sprout = false
	invasion = false
	plant_stage.text = "Stage: Seedling"
	care.disabled = true
	
	load_game()
	
	if not plant_is_seed:
		plant.hide_seed()
	
	if returned:
		plant_hydrate = 100
		plant_growth = 0
		returned = false
	
	care.disabled = true
	day_label.text = "Day: " + str(day)
	plant_bars.update_bars(plant_health, plant_hydrate, plant_growth)
	plant_bars.set_growth_max(plant_growth_max)
	$coin_panel/coins_count.text = str(coins)
	get_tree().set_auto_accept_quit(false)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func tutorial_done() -> void: 
	done_tutorial = true

func get_coins() -> int:
	return coins

func add_coins(from_coins: int) -> void:
	coins += from_coins
	coins = clamp(coins, 0, 1000)
	$coin_panel/coins_count.text = str(coins)


func sub_coins(from_coins: int) -> void:
	coins -= from_coins
	coins = clamp(coins, 0, 1000)
	$coin_panel/coins_count.text = str(coins)



func add_health(health: int) -> void:
	plant_health += health
	plant_health = clamp(plant_health,0,100)
	$plant_bars.update_bars(plant_health, plant_hydrate, plant_growth)


func sub_health(health: int) -> void:
	plant_health -= health
	plant_health = clamp(plant_health,0,100)
	$plant_bars.update_bars(plant_health, plant_hydrate, plant_growth)

func get_health() -> int:
	return plant_health


func add_hydrate(hydrate: int) -> void:
	plant_hydrate += hydrate
	plant_hydrate = clamp(plant_hydrate,0,100)
	$plant_bars.update_bars(plant_health, plant_hydrate, plant_growth)

func sub_hydrate(hydrate : int) -> void:
	plant_hydrate -= hydrate
	plant_hydrate = clamp(plant_hydrate,0,100)
	$plant_bars.update_bars(plant_health, plant_hydrate, plant_growth)

func get_hydrate() -> int:
	return plant_hydrate

func add_growth(growth: int) -> void:
	plant_growth += growth
	plant_growth = clamp(plant_growth, 0, plant_growth_max)
	$plant_bars.update_bars(plant_health, plant_hydrate, plant_growth)

func get_growth() -> int:
	return plant_growth

func get_max_growth() -> int:
	return plant_growth_max

func get_inv() -> Dictionary:
	return inventory

func new_inv(new_inven:Dictionary) -> void:
	inventory = new_inven

func inc_small_fert() -> void:
	inventory["small_fert"] += 1

func inc_med_fert() -> void:
	inventory["med_fert"] += 1

func inc_large_fert() -> void:
	inventory["large_fert"] += 1

func inc_water_cup() -> void:
	inventory["water_cup"] += 1

func inc_water_bottle() -> void:
	inventory["water_bottle"] += 1

func inc_water_can() -> void:
	inventory["water_can"] += 1

func set_invasion_false() -> void:
	invasion = false

func set_invasion_true() -> void:
	invasion = true

func _on_fade_timer_timeout() -> void:
	day += 1
	
	done_tutorial = true
	
	if plant_hydrate <= 80 and plant_hydrate > 50:
		plant_health -= 5
	elif plant_hydrate <= 50 and plant_hydrate > 30:
		plant_health -= 10
	elif plant_hydrate <= 30 and plant_hydrate >= 0:
		plant_health -= 15
	else:
		add_health(10) #only adds when water above 80
	
	if plant_growth >= 0 and plant_growth <= plant_growth_max - 71:
		sub_hydrate(20) 
		add_growth(5)  
	elif plant_growth >= plant_growth_max - 70 and plant_growth <= plant_growth_max - 40:
		sub_hydrate(15) 
		add_growth(3) 
	elif plant_growth >= plant_growth_max - 39 and plant_growth <= plant_growth_max - 20:
		sub_hydrate(10) 
		add_growth(2) 
	elif plant_growth > plant_growth_max - 20 and plant_growth <= plant_growth_max:
		sub_hydrate(5) 
		add_growth(1) 
	
	
	if plant_health <= 0:
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")
		return
	
	day_label.text = "Day: " + str(day)

	if plant_growth >= plant_growth_max and plant_is_seed:
		plant.plant_sprout()
		plant_growth = 0
		plant_is_sprout = true
		add_health(100)
		plant_is_seed = false
		plant_growth_max = 150
		plant_stage.text = "Stage: Sproutling"
		plant_bars.set_growth_max(plant_growth_max)
	elif plant_growth >= plant_growth_max and plant_is_sprout:
		plant.flower()
		plant_growth = 0
		plant_is_grown = true
		add_health(100)
		plant_is_sprout = false
		plant_growth_max = 150
		plant_stage.text = "Stage: Fully Grown!"
		plant_bars.set_growth_max(plant_growth_max)
	
	plant_hydrate = clamp(plant_hydrate,0,100)
	$plant_bars.update_bars(plant_health, plant_hydrate, plant_growth)
	prob = randf()
	if prob > 0 and prob <= .3:
		invasion = true
	print(str(prob))
	save_game()
	prob = button_manager.get_prob()
	print(str(prob))
	
	if prob > 0 and prob <= .1:
		fade_scream.play("fade_out")
		await fade_scream.animation_finished
		$fade_transition.hide()
		$Background/Background2.show()
		care.disabled = true
		if invasion:
			care.disabled = false
			game_ui.show_cat()
		shop.disabled = false
		advance_day.disabled = false
		feed.disabled = false
		water.disabled = false
	else:
		$fade_transition/fade_animation.play("fade_out")
		await $fade_transition/fade_animation.animation_finished
		$fade_transition.hide()
		$Background/Background2.show()
		care.disabled = true
		if invasion:
			care.disabled = false
			game_ui.show_cat()
		shop.disabled = false
		advance_day.disabled = false
		feed.disabled = false
		water.disabled = false




func _on_settings_pressed() -> void:
	click.play()
	button_manager.hide()
	game_ui.hide()
	$settings.show()

func hide_game() -> void:
	$Background.hide()
	$plant.hide()
	$DayPanel.hide()
	$coin_panel.hide()
	$settings2.hide()
	$day_label.hide()
	$PlantStatusPanel.hide()
	$plant_bars.hide()
	$button_manager2.hide()
	$plant_stage.hide()

func show_game() -> void:
	$Background.show()
	$plant.show()
	$DayPanel.show()
	$coin_panel.show()
	$settings2.show()
	$day_label.show()
	$PlantStatusPanel.show()
	$plant_bars.show()
	$button_manager2.show()
	$plant_stage.show()
	

const SAVE_PATH := "user://plant_save.dat"


func save_game() -> void: 
	if plant_is_seed:
		stage = "seed"
	elif plant_is_grown:
		stage = "grown"
	elif plant_is_sprout:
		stage = "sprout"

	var data := {
		"day": day,
		"coins": coins,
		"stage": stage,
		"health": plant_health,
		"hydration": plant_hydrate,
		"growth": plant_growth,
		"inventory": inventory,
		"care_available": not care.disabled,
		"done_tutorial": done_tutorial
	}

	var temp_path := SAVE_PATH + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not open the save file for writing.")
		return

	file.store_var(data)
	file.flush()
	var write_error := file.get_error()
	file.close()

	if write_error != OK:
		push_warning("Could not write the save file.")
		return

	var rename_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temp_path),
		ProjectSettings.globalize_path(SAVE_PATH)
	)
	if rename_error != OK:
		push_warning("Could not replace the save file.")


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Could not open the save file.")
		return

	var data: Variant = file.get_var()
	file.close()
	if not (data is Dictionary):
		push_warning("The save file could not be read.")
		return

	day = data.get("day", day)
	coins = data.get("coins", coins)
	plant_health = data.get("health", plant_health)
	plant_hydrate = data.get("hydration", plant_hydrate)
	plant_growth = data.get("growth", plant_growth)
	care.disabled = not data.get("care_available", false)
	done_tutorial = data.get("done_tutorial", done_tutorial)

	var saved_inventory: Variant = data.get("inventory", {})
	if saved_inventory is Dictionary:
		inventory.merge(saved_inventory, true)

	var stage2: String = data.get("stage", stage)
	plant_is_sprout = stage2 == "sprout"
	plant_is_grown = stage2 == "grown"
	plant_is_seed = not plant_is_sprout and not plant_is_grown

	if plant_is_sprout:
		plant.plant_sprout()
		plant_stage.text = "Stage: Sproutling"
		plant_growth_max = 150
	elif plant_is_grown:
		plant.flower()
		plant_stage.text = "Stage: Fully Grown!"
		plant_growth_max = 150


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
		get_tree().quit()


func _exit_tree() -> void:
	get_tree().set_auto_accept_quit(true)
