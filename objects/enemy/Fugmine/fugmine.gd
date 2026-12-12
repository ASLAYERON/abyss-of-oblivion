extends Enemy
var range = 70.0


func _ready() -> void:
	attack = preload("res://objects/attacks/big_fart/big_fart.tscn") 
	range_component = $components/no_end_attack_range_component
	attack_cast_component = $components/Kamikaze_attack_component
	retreat_component = $"components/AttackAnimation-Retreat_component"
	move_component  = $"components/Stay-still_component"
	attack_choose_component = $components/Always_attack_component
	idle_component = $components/OnlyAnimateIdle_component
