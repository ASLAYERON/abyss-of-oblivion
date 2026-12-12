extends Node2D
var turn :bool = false
var offset=Vector2(0,0)
var direction:bool=false
var caster = null
var range = 10
var damage_active = false
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
var fart = preload("res://objects/attacks/mushroom_slap/backlash_fart.tscn")
func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()
	

func _ready() -> void:
	if direction:
		turn=true
		offset=Vector2(15,0)
		animated_sprite_2d.position.x = 5
	else:
		turn=false
		offset=Vector2(-13,0)		
	animated_sprite_2d.flip_h = turn
	animated_sprite_2d.play("attack")
	position=offset
	
func _on_attack_body_entered(body: Node2D) -> void:
	if body.name=="player" && body.name != caster.name:
		body.damage(13,direction,caster)
		if body.is_blocking && !caster.is_stunned:
			var newfart = fart.instantiate()
			newfart.caster = caster
			newfart.direction = direction
			get_parent().add_child(newfart)
			queue_free()
	elif body.is_in_group("attack"):
		body.queue_free()
