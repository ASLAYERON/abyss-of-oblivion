extends Node
###PLEASE CONNECT Animation.finished
@onready var bomb_timer: Timer = $bomb_timer

@export var frame = 3
@export var timer_length = 1.0
var warning_passed = false

func _ready() -> void:
	bomb_timer.wait_time = timer_length

func send_attack(parent,attack):
	parent.attack_available =true
	if parent.last_state != "cast attack":
		warning_passed = false
		bomb_timer.start()
	if warning_passed:
		parent.direction = parent.player.position.x - parent.position.x > 0
		parent.sprite.play("attack")
		if parent.sprite.frame == frame:
			parent.hp = 0
			parent.player.camera.camera_shake()
			parent.attack_available=false
			parent.attack_timer.start()
			var new_attack=parent.attack.instantiate()
			new_attack.caster = parent
			parent.add_child(new_attack)
	else : 
		parent.sprite.play("warning")



func _on_bomb_timer_timeout() -> void:
	warning_passed = true
