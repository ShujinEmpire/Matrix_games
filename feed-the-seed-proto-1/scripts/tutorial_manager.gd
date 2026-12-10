extends Node

const TUTORIAL: PackedScene = preload("res://scenes/tutorial.tscn")

@onready var done_tutorial : bool = false
func _ready() -> void:
	get_tree().scene_changed.connect(_on_scene_changed)
	call_deferred("_on_scene_changed")


func _on_scene_changed() -> void:
	var game: Node = get_tree().current_scene
	if game == null or game.scene_file_path != "res://scenes/game.tscn":
		return
	if game.has_node("tutorial"):
		return
	# Covers Start and Try Again while keeping the original scenes intact.
	
	var tutorial: CanvasLayer = TUTORIAL.instantiate()
	game.add_child(tutorial)
