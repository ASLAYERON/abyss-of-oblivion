extends Area2D
@export var next_room = ""

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.no_spawn_tp.time_left == 0:
			Global.tp_offset = Vector2(-112,-152)
			get_tree().change_scene_to_file(next_room)
