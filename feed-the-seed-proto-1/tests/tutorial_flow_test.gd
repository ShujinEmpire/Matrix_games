extends SceneTree

# Run from the project folder:
# godot --headless --path . --script res://tests/tutorial_flow_test.gd
var failures: int = 0
var game: Node
var tutorial: CanvasLayer
var coins_before: int
const ITEMS: Array[String] = [
	"small_fert", "med_fert", "large_fert",
	"water_cup", "water_bottle", "water_can",
]


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)


func _new_game(scene_path: String = "res://scenes/game.tscn") -> void:
	change_scene_to_file(scene_path)
	await scene_changed
	await process_frame
	await process_frame
	game = current_scene
	coins_before = game.get_coins()
	tutorial = game.get_node_or_null("tutorial")
	_check(tutorial != null, "Tutorial must attach to the original game scene")
	_check(game.get_inv().size() == 6, "Original inventory keys must be preserved")
	for item in ITEMS:
		_check(game.get_inv()[item] == 0, "Do not grant items before a choice: " + item)
	_check(game.get_node("button_manager2/advance_day").disabled, "Gameplay must wait for onboarding")


func _press(button: BaseButton) -> void:
	_check(button.is_visible_in_tree() and not button.disabled, "Expected a usable choice: " + button.text)
	# Exercise real GUI mouse input, rather than calling tutorial handlers.
	var pos: Vector2 = button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = pos
	Input.parse_input_event(motion)
	await process_frame
	var down := InputEventMouseButton.new()
	down.position = pos
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	Input.parse_input_event(down)
	await process_frame
	var up := InputEventMouseButton.new()
	up.position = pos
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame
	await process_frame


func _check_pack(route: String) -> void:
	_check(tutorial.state == tutorial.State.STARTER_PACK, route + ": show the starter pack")
	for item in ITEMS:
		_check(game.get_inv()[item] == 1, route + ": exactly one " + item)
	_check(game.get_coins() == coins_before, route + ": keep the existing coin amount")
	_check(game.day == 1 and game.get_hydrate() == 100 and game.get_growth() == 0, route + ": no practice costs or day changes")
	_check(not tutorial.grant_starter_pack(), route + ": reject a duplicate grant")
	for item in ITEMS:
		_check(game.get_inv()[item] == 1, route + ": duplicate grant must not change inventory")
	await _press(tutorial.yes)
	_check(not tutorial.visible, route + ": Start playing closes onboarding")
	_check(not game.get_node("button_manager2/advance_day").disabled, route + ": restore gameplay controls")
	# A stale queued click cannot start another reward cycle.
	tutorial._on_no_pressed()
	_check(tutorial.state == tutorial.State.CLOSED, route + ": keep completed onboarding closed")
	print("PASS: " + route)


func _run() -> void:
	root.size = Vector2i(1152, 648)
	change_scene_to_file("res://scenes/main_menu.tscn")
	await scene_changed
	await process_frame
	_check(not current_scene.has_node("tutorial"), "Do not attach onboarding to the main menu")
	await _new_game()
	await _press(tutorial.no)
	await _check_pack("No to first time")

	await _new_game()
	await _press(tutorial.yes)
	_check(tutorial.state == tutorial.State.OFFER, "Yes to first time must offer the tutorial")
	await _press(tutorial.no)
	await _check_pack("Yes, then No")

	await _new_game()
	await _press(tutorial.yes)
	await _press(tutorial.yes)
	_check(tutorial.state == tutorial.State.LESSON, "Yes, Yes must start the tutorial")
	await _press(tutorial.no)
	await _check_pack("Skip during tutorial")

	await _new_game()
	await _press(tutorial.yes)
	await _press(tutorial.yes)
	await _press(tutorial.yes)
	await _press(tutorial.back)
	_check(tutorial.lesson_index == 0, "Back must return to the previous lesson")
	for index in tutorial.LESSONS.size():
		await _press(tutorial.yes)
	await _check_pack("Complete tutorial")

	# Consuming a resource must not let the same run claim it again.
	game.get_inv()["water_cup"] = 0
	_check(not tutorial.grant_starter_pack(), "Do not refill an already claimed starter pack")
	_check(game.get_inv()["water_cup"] == 0, "Preserve consumed inventory")
	await _new_game()
	await _press(tutorial.no)
	await _check_pack("Fresh game gets its own pack")

	await _new_game("res://scenes/tutorial_preview.tscn")
	_check(game.find_children("tutorial", "CanvasLayer", false, false).size() == 1, "Preview must have exactly one tutorial")
	await _press(tutorial.no)
	await _check_pack("Direct F6 preview scene")
	print("Tutorial flow tests: %d failure(s)" % failures)
	current_scene.queue_free()
	current_scene = null
	game = null
	tutorial = null
	await process_frame
	await process_frame
	quit(0 if failures == 0 else 1)
