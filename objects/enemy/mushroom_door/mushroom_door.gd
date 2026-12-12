extends Enemy
var range: float = 30.0

func _ready() -> void:
	attack = preload("res://objects/attacks/mushroom_slap/little_damage_mushroom_slap.tscn") 
	range_component = $"components/Simple-range_component"
	attack_cast_component = $"components/Simple-cast_component"
	retreat_component = $"components/ExhaustedAnimation-Retreat_component"
	move_component  = $"components/Stay-still_component"
	attack_choose_component = $components/Always_attack_component
	idle_component = $components/OnlyAnimateIdle_component


func _on_player_behind_body_entered(body: Node2D) -> void:
	if body.name == "player":
		queue_free()
