extends HSlider

@export var audio_bus_name : String
@onready var audio_bus_id

func _ready() -> void:
	audio_bus_id = AudioServer.get_bus_index(audio_bus_name)

	if audio_bus_id == -1:
		push_error("Audio bus not found: " + audio_bus_name)
		return

	var current_db := AudioServer.get_bus_volume_db(audio_bus_id)
	set_value_no_signal(db_to_linear(current_db))


func _on_music_value_changed(value: float) -> void:
	var db = linear_to_db(value)
	AudioServer.set_bus_volume_db(audio_bus_id, db)
