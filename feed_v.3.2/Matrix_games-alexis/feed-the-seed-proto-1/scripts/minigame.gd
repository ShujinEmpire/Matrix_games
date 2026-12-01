extends Node2D

var caterpillar1 = preload("res://scenes/caterpillar.tscn")
var round_coins: int = 0


func _ready() -> void:
	spawn_caterpillar()


func spawn_caterpillar() -> void:
	var caterpillar = caterpillar1.instantiate()

	caterpillar.size_scale = Vector2(0.5, 0.5)
	caterpillar.speed = 120.0
	caterpillar.value = 5
	caterpillar.init_pos = Vector2(576, 324)

	caterpillar.caught.connect(_on_caterpillar_caught)

	add_child(caterpillar)


func _on_caterpillar_caught(value: int) -> void:
	round_coins += value
	print("Round coins: ", round_coins)
