extends CanvasLayer

# water_inv, fert_inv, and shop_panel. Add or edit lessons here.
const LESSONS: Array[Dictionary] = [
	{
		"title": "Take Care Of Your Plant ",
		"text": "Keep an eye on Health, Hydration, and Growth.\nIf you are not careful your plant will lose health if not given the proper care!.",
	},
	{
		"title": "Keeping your Plant Hydrated!",
		"text": "Click WATER to open your water inventory.\nCup of Water adds +5 water, Bottle of Water adds +10 water, and  Watering Can adds +15 water.\nKeeping your plant hydrated will keep your plant from losing health! You cannot use water when Hydration is full.",
	},
	{
		"title": "Feeding your Plant!",
		"text": "CLick FEED to open your fertilizer inventory.\nBag of Fertilizer adds +5 Growth, Sack of fertilizer adds +10 Growth, and Wheel Barrel of Fertilizer adds +15 Growth.\n Using Fertilizer is how your plant is going to be able to grow into its next stages. Use EXIT to return to your plant.",
	},
	{
		"title": "The Shop and what to buy!",
		"text": "Open the shop to buy water and fertilizer with coins for your Plant!. \nBag of Fertilizer and Cup of Water cost 5 coins, Sack of Fertilizer and Bottle of Water cost 10, and Wheel barrel of Fertilizer and Watering Can cost 15.\n Every New day your plant loses hydration and growth so check your plant before shoping to see what you need the most!.",
	},
	{
		"title": "Minigames!",
		"text" : "The Minigames are how you aquire coins for the shop! Catapillers are invading your plants! \nStop them by clicking on them before they eat your plant! \nIf not taken out in enough time your plant will lose health and you will recieve no coins! So be sure to take care of those pesky bugs!",
	}
]

enum State { FIRST_TIME, OFFER, LESSON, STARTER_PACK, CLOSED }

const STARTER_PACK: Dictionary = {
	"small_fert": 1,
	"med_fert": 1,
	"large_fert": 1,
	"water_cup": 1,
	"water_bottle": 1,
	"water_can": 1,
}

var state: State = State.FIRST_TIME
var lesson_index: int = 0
var button_states: Dictionary = {}
var starter_pack_granted: bool = false

@onready var game: Node2D = $".."
@onready var panel: PanelContainer = $tutorial/margin/center/panel
@onready var progress_label: Label = $tutorial/margin/center/panel/margin/vbox/progress_label
@onready var title_label: Label = $tutorial/margin/center/panel/margin/vbox/title_label
@onready var body_label: Label = $tutorial/margin/center/panel/margin/vbox/body_label
@onready var starter_pack: GridContainer = $tutorial/margin/center/panel/margin/vbox/starter_pack
@onready var back: Button = $tutorial/margin/center/panel/margin/vbox/buttons/back
@onready var no: Button = $tutorial/margin/center/panel/margin/vbox/buttons/no
@onready var yes: Button = $tutorial/margin/center/panel/margin/vbox/buttons/yes
const SAVE_PATH := "user://plant_save.dat"
@onready var done_tutorial : bool = false


func _ready() -> void:
	# Child _ready runs before game._ready initializes inventory.
	var tutorial = player_done_tutorial()
	
	if tutorial != null and tutorial == true:
		queue_free()
		return
	
	call_deferred("_start")
	get_viewport().size_changed.connect(_on_viewport_size_changed)


func _start() -> void:
	for node in game.find_children("*", "BaseButton", true, false):
		if not is_ancestor_of(node):
			button_states[node] = node.disabled
			node.disabled = true
	_render()


func player_done_tutorial():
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
	
	done_tutorial = data.get("done_tutorial", done_tutorial)
	
	if not done_tutorial:
		return
	elif done_tutorial:
		return done_tutorial

func _render() -> void:
	back.hide()
	no.show()
	starter_pack.hide()
	no.text = "No"
	yes.text = "Yes"
	match state:
		State.FIRST_TIME:
			progress_label.text = "Tutorial"
			title_label.text = "Is this your first time playing FEED THE SEED?"
			body_label.text = ""
		State.OFFER:
			progress_label.text = "GETTING STARTED"
			title_label.text = "Would you like to go through the tutorial?"
			body_label.text = "Take a quick look at how to care for your Plant.\nSelect No to skip straight to the game."
			back.show()
		State.LESSON:
			progress_label.text = "TUTORIAL  %d / %d" % [lesson_index + 1, LESSONS.size()]
			title_label.text = LESSONS[lesson_index]["title"]
			body_label.text = LESSONS[lesson_index]["text"]
			back.show()
			no.text = "Skip tutorial"
			yes.text = "Finish" if lesson_index == LESSONS.size() - 1 else "Next"
		State.STARTER_PACK:
			progress_label.text = "STARTER PACK"
			title_label.text = "Your starter pack is ready!"
			body_label.text = "Added to your inventory: one of each water and fertilizer item. Open WATER or FEED to use them."
			starter_pack.show()
			no.hide()
			yes.text = "Start playing"
		State.CLOSED:
			return
	_on_viewport_size_changed()
	yes.grab_focus()


func _on_yes_pressed() -> void:
	match state:
		State.FIRST_TIME:
			state = State.OFFER
		State.OFFER:
			state = State.LESSON
			lesson_index = 0
		State.LESSON:
			if lesson_index == LESSONS.size() - 1:
				_finish()
				return
			lesson_index += 1
		State.STARTER_PACK:
			state = State.CLOSED
			_restore_buttons()
			hide()
			game.get_node("GameUI/WaterButton").grab_focus()
			return
		State.CLOSED:
			return
	_render()


func _on_no_pressed() -> void:
	# Both No choices and Skip tutorial share the same reward path.
	if state in [State.FIRST_TIME, State.OFFER, State.LESSON]:
		_finish()


func _on_back_pressed() -> void:
	if state == State.OFFER:
		state = State.FIRST_TIME
	elif state == State.LESSON:
		if lesson_index > 0:
			lesson_index -= 1
		else:
			state = State.OFFER
	else:
		return
	_render()


func _finish() -> void:
	grant_starter_pack()
	game.tutorial_done()
	state = State.STARTER_PACK
	_render()



# Grant once per game scene, on either skip path or tutorial completion.
func grant_starter_pack() -> bool:
	if starter_pack_granted:
		return false
	var inventory: Dictionary = game.get_inv()
	for item in STARTER_PACK:
		inventory[item] += STARTER_PACK[item]
	starter_pack_granted = true
	return true


func _restore_buttons() -> void:
	for button in button_states:
		if is_instance_valid(button):
			button.disabled = button_states[button]
	button_states.clear()


func _exit_tree() -> void:
	_restore_buttons()


func _on_viewport_size_changed() -> void:
	panel.custom_minimum_size.x = minf(620.0, maxf(240.0, get_viewport().get_visible_rect().size.x - 48.0))
