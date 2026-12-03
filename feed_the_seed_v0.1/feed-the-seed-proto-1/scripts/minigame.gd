extends Node2D
@onready var time_label: Label = $time_label
@onready var time: Timer = $time_left
@onready var minigame: Node2D = $"."
var caterpillar1 = preload("res://scenes/caterpillar.tscn")
@onready var round_coins: int = 0
@onready var prob : float
@onready var caterpillar

func _ready() -> void:
	time.start()
	spawn_caterpillar()
	spawn_caterpillar()

func _process(delta: float) -> void:
	time_label.text = "%02d:%02d" % time_left_for_game()
	



func spawn_caterpillar() -> void:
	caterpillar = caterpillar1.instantiate()
	
	caterpillar.size_scale = Vector2(0.5, 0.5)
	caterpillar.speed = 120.0
	caterpillar.value = 5
	prob = randf()
	caterpillar.init_pos = gen_init_pos()
	caterpillar.caught.connect(_on_caterpillar_caught)
	print(str(prob))
	add_child(caterpillar)


func _on_caterpillar_caught(value: int) -> void:
	round_coins += value
	print("Round coins: ", round_coins)
	

func time_left_for_game():
	var time_left = time.time_left
	var minute = floor(time_left / 60)
	var second = int(time_left) % 60
	return [minute, second]
	
func gen_init_pos():
	if prob >= 0 and prob <= .25:
		return Vector2(randf_range(-100, -400), randf_range(50, 500))
	elif prob > .25 and prob <= .50:
		return Vector2(randf_range(50, 1000), randf_range(-50, -400))
