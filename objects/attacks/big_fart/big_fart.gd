extends Node2D
var caster = null
@onready var sprite: AnimatedSprite2D = $sprite

func _ready() -> void:
	sprite.play("explosion")
		
func _on_sprite_animation_finished() -> void:
	queue_free()

func _on_explosion_zone_body_entered(body: Node2D) -> void:
	if body.name=="player" or body.is_in_group("enemy"):
		var direction = self.position.x > body.position.x
		body.damage(40,direction,caster)
