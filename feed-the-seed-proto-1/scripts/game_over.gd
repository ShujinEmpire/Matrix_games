extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _on_quit_button_pressed() -> void:
	$get_out.play()
	await $get_out.finished
	get_tree().quit()


func _on_try_again_button_pressed() -> void:
	var tree := get_tree()
	tree.set_meta("retry_from_game_over", true)

	var error := tree.change_scene_to_file("res://scenes/game.tscn")
	if error != OK:
		tree.remove_meta("retry_from_game_over")
		push_error("Could not open the game scene.")
