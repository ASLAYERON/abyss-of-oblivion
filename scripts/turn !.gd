extends Sprite2D
@export var turn_force: float = 0.0

func _process(delta: float) -> void:
	rotation += turn_force
