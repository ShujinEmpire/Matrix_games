extends Node2D
@onready var seed_sprite: Sprite2D = $SeedSprite
@onready var plant_pot_sprite: Sprite2D = $PlantPotSprite
@onready var sprout_sprite: AnimatedSprite2D = $sprout_sprite
@onready var flower_sprite: AnimatedSprite2D = $flower_sprite

func plant_sprout() -> void:
	seed_sprite.hide()
	sprout_sprite.show()
	sprout_sprite.play("default")

func plant_seed() -> void:
	plant_pot_sprite.hide()
	seed_sprite.show()

func flower() -> void:
	sprout_sprite.hide()
	flower_sprite.show()
	flower_sprite.play("default")

func hide_seed() -> void:
	seed_sprite.hide()
