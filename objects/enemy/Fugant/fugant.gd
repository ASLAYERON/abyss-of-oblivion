extends Enemy
var range = 30.0


func custom_behavior_start(delta):
	if state != "move":
		if abs(velocity.x)>1:
			velocity.x /= 1.2
		elif velocity.x != 0:
			velocity.x = 0
	if direction: sprite.flip_h = true
	else:  sprite.flip_h = false
	if !is_on_floor():
		velocity += get_gravity() * delta

func _ready() -> void:
	attack = preload("res://objects/attacks/mushroom_slap/mushroom_slap.tscn") 
	range_component = $"components/Simple-range_component"
	attack_cast_component = $"components/Simple-cast_component"
	retreat_component = $"components/ExhaustedAnimation-Retreat_component"
	move_component  = $components/roll_move_component
	attack_choose_component = $components/Always_attack_component
	idle_component = $components/OnlyAnimateIdle_component


func _on_dont_go_near_body_entered(body: Node2D) -> void:
	if body.name == "player" && state !="moving":
		print("yey")
		body.velocity.x += -200*body.old_direction
		
