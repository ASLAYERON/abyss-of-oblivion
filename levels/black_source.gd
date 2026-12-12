extends Node2D
@onready var player: CharacterBody2D = $player
@onready var shake_timer: Timer = $shakeTimer
var fx_active = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !Global.have_sword :
		player.SPEED = player.SPEED/3
		shake_timer.wait_time = randf()*3
		shake_timer.start()
		fx_active = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if fx_active && Global.have_sword:
		fx_active = false
		player.SPEED = player.SPEED * 3


func _on_shake_timer_timeout() -> void:
	if !Global.have_sword :
		player.camera.camera_shake()
		shake_timer.wait_time = randf()*3
		shake_timer.start()
