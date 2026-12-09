extends Node
## REQUIREMENT : connect sprite.animation finished and add parent.sprite as a var
@onready var sprite: AnimatedSprite2D = $"../../sprite"

@export var ROLL_SPEED = 30.0

var roll_up_finished : bool = false
var move_state = "start" #start:roll_up, roll:roll, walk:little_step




func move_towards_player(parent,player):
	parent.direction = player.position.x - parent.position.x > 0
	if parent.last_state != "move":
		move_state = "start"
		roll_up_finished = false
	elif roll_up_finished:
		move_state = "roll"
	if move_state == "start":
		parent.sprite.play("roll_up")
	elif move_state == "roll": 
		parent.sprite.play("roll")
		parent.velocity.x += ROLL_SPEED * (float(parent.direction)*2-1)
		if parent.is_on_wall():
			parent.velocity.y -= abs(parent.velocity.x)
		
		
		


func _on_sprite_animation_finished() -> void:
	if sprite.animation == "roll_up":
		roll_up_finished = true
