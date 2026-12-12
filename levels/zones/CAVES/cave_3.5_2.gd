extends Node2D
@onready var player: CharacterBody2D = $player
@onready var shake_timer: Timer = $shakeTimer
@onready var bg: Sprite2D = $Background/Bg
var fx_active = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.visible=true
	bg.visible=true
	player.noise_sensor = false
	player.UI.noise_bar.visible=true
	player.position=Global.tp_offset
	if !Global.have_shield :
		player.SPEED = player.SPEED/3
		shake_timer.wait_time = randf()*3
		shake_timer.start()
		fx_active = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if fx_active && Global.have_shield:
		fx_active = false
		player.SPEED = player.SPEED * 3


func _on_shake_timer_timeout() -> void:
	if !Global.have_shield :
		player.camera.camera_shake()
		shake_timer.wait_time = randf()*3
		shake_timer.start()
