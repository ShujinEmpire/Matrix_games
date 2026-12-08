extends Node2D

@onready var small_left: Label = $small_left
@onready var med_left: Label = $med_left
@onready var big_left: Label = $big_left
@onready var time_label: Label = $time_label
@onready var time: Timer = $time_left
@onready var minigame: Node2D = $"."
@onready var caterpillar1 = preload("res://scenes/caterpillar.tscn")
@onready var round_coins: int = 0
@onready var prob : float
@onready var caterpillar
@onready var coins: Label = $CoinIcon/coins
@onready var ack: AudioStreamPlayer2D = $ack
@onready var allowed_bigs : int
@onready var bigs : int
@onready var allowed_med : int
@onready var meds : int
@onready var allowed_small : int
@onready var smalls : int
@onready var spawn_timer: Timer = $spawn_timer
@onready var total_cats : int
signal finished(coins_earned : int)



func _ready() -> void:
	time.start(randf_range(20.0, 30.0))
	
	allowed_bigs = randi_range(4, 6)
	bigs = allowed_bigs
	big_left.text = "Bigs left: " + str(bigs)
	
	allowed_med = randi_range(2,5)
	meds = allowed_med
	med_left.text = "Mediums left: " + str(meds)
	
	allowed_small = randi_range(0,2)
	smalls =  allowed_small
	small_left.text = "Small left: " + str(smalls)
	
	total_cats = bigs + meds + smalls
	spawn_caterpillar()

func _process(delta: float) -> void: 
	time_label.text = "%02d:%02d" % time_left_for_game()



func spawn_caterpillar() -> void:
	
	if allowed_small + allowed_med + allowed_bigs <= 0:
		return
	
	caterpillar = caterpillar1.instantiate() as Caterpillar
	caterpillar.Size = choose_spawn_size()
	var delay : float
	
	match caterpillar.Size:
		Caterpillar.Sizes.SMALL:
			allowed_small -= 1
			caterpillar.size_scale = Vector2(0.25,0.25)
			delay = randf_range(2.0,3.0)
		
		Caterpillar.Sizes.MED:
			allowed_med -= 1
			var medium := 0.30 if randi_range(1,5) <= 2 else 0.40
			caterpillar.size_scale = Vector2(medium, medium)
			delay = randf_range(1.0,1.5)
		
		Caterpillar.Sizes.BIG:
			allowed_bigs -= 1
			caterpillar.size_scale = Vector2(0.55, 0.55)
			delay = randf_range(1.5, 2.0)
	
	caterpillar.speed = gen_speed(caterpillar.size_scale)
	caterpillar.value = gen_val(caterpillar.size_scale)
	caterpillar.init_pos = gen_init_pos()
	caterpillar.caught.connect(_on_caterpillar_caught)
	add_child(caterpillar)
	
	if allowed_small + allowed_med + allowed_bigs > 0:
		spawn_timer.start(delay)


func _on_caterpillar_caught(value: int, size: Caterpillar.Sizes) -> void:
	ack.play()
	match size:
		Caterpillar.Sizes.SMALL:
			smalls -= 1
			small_left.text = "Small left: " + str(smalls)
		Caterpillar.Sizes.MED:
			meds -= 1
			med_left.text = "Mediums left: " + str(meds)
		Caterpillar.Sizes.BIG:
			bigs -= 1
			big_left.text = "Bigs left: " + str(bigs)
	
	
	total_cats -= 1
	round_coins += value
	coins.text = str(round_coins)
	
	if total_cats == 0:
		time.stop()
		spawn_timer.stop()
		finished.emit(round_coins)
	

func time_left_for_game():
	var time_left = time.time_left
	var minute = floor(time_left / 60)
	var second = int(time_left) % 60
	return [minute, second]
	
func gen_init_pos():
	prob = randf()
	if prob >= 0 and prob <= .25:
		return Vector2(randf_range(-100, -400), randf_range(50, 500))
	elif prob > .25 and prob <= .50:
		return Vector2(randf_range(50, 1000), randf_range(-50, -400))
	elif prob > .50 and prob <= .75:
		return Vector2(randf_range(1100, 1500), randf_range(50, 500))
	elif prob > .75 and prob <= 1:
		return Vector2(randf_range(50, 1000), randf_range(700, 1000))


func gen_val(scale_size : Vector2) -> int:
	print("gen_val_scale" + str(scale_size))
	if scale_size.is_equal_approx(Vector2(0.25, 0.25)):
		return 10
	elif scale_size.is_equal_approx(Vector2(0.3, 0.3)):
		return 4
	elif scale_size.is_equal_approx(Vector2(0.4, 0.4)):
		return 5
	else:
		return 3


func choose_spawn_size() -> Caterpillar.Sizes:
	var small_weight := 10 if allowed_small > 0 else 0
	var med_weight := 50 if allowed_med > 0 else 0
	var big_weight := 40 if allowed_bigs > 0 else 0

	var roll := randi_range(1, small_weight + med_weight + big_weight)

	if roll <= small_weight:
		return Caterpillar.Sizes.SMALL
	if roll <= small_weight + med_weight:
		return Caterpillar.Sizes.MED
	return Caterpillar.Sizes.BIG


func gen_speed(scale_size : Vector2) -> int:
	print("gen_speed_scale" + str(scale_size))
	if scale_size.is_equal_approx(Vector2(0.25, 0.25)):
		return 500
	elif scale_size.is_equal_approx(Vector2(0.3, 0.3)):
		return 300
	elif scale_size.is_equal_approx(Vector2(0.4, 0.4)):
		return 200
	else:
		return 100


func _on_time_left_timeout() -> void:
	spawn_timer.stop()
	finished.emit(round_coins)


func _on_spawn_timer_timeout() -> void:
	spawn_caterpillar()
	
	
	
