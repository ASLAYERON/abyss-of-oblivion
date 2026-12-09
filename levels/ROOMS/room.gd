extends Node2D
class_name room
@onready var player: CharacterBody2D = $player
@onready var bg: Sprite2D = $Background/Bg
#@onready var music: AudioStreamPlayer = $music
@export var noise_or_not: bool = false
@onready var music: AudioStreamPlayer = $music

func _ready() -> void:
	player.visible=true
	bg.visible=true
	player.noise_sensor = noise_or_not
	player.UI.noise_bar.visible=true
	player.position=Global.tp_offset



func _on_music_finished() -> void:
	music.play()
