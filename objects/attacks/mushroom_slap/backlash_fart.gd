extends Node2D
var direction:bool=false
var caster = null
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	animated_sprite_2d.play("fart")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		body.hp -= 10


func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()
