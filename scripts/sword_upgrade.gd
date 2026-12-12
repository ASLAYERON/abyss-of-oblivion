extends Area2D
@onready var sword: Sprite2D = $Sword
@onready var pop_up: Label = $"POP-UP"

func _ready() -> void:
	if Global.have_sword:
		queue_free()	

func _process(delta: float) -> void:
	if Global.state == "cutscene":
		var sword_opacity = sword.modulate.a8 #a8 = canal alpha
		var pop_up_opacity = pop_up.modulate.a8
		if sword_opacity >= 0.2:
			sword.modulate.a8 = sword_opacity - 0.05
			pop_up.modulate.a8 = pop_up_opacity + 1
			sword.position.y -= 0.01
		else:
			Global.state = "playing"
			Global.have_sword = true
			queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.name == "player":
		Global.state = "cutscene"
