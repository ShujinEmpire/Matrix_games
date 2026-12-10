class_name Caterpillar
extends Area2D
@export var speed : float 
@export var value : int
@export var size_scale : Vector2
@export var init_pos : Vector2
var dest : Vector2
var already_caught := false
var prob : float
enum Sizes {SMALL, MED, BIG}
@export var Size : Sizes
signal caught(val : int, size : Sizes)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scale = size_scale
	position = init_pos
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position = position.move_toward(dest, speed * delta)
	
	if position.distance_to(dest) < 1.0:
		choose_destination()

func choose_destination() -> void:
	dest = Vector2(
		randf_range(50.0, 1100.0),
		randf_range(50.0, 600.0)
	)



func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if already_caught:
				return
			
			already_caught = true
			caught.emit(value, Size)
			queue_free()
