extends Enemy

@onready var climb_time: Timer = $climb_time
@onready var warning: AnimatedSprite2D = $warning
@onready var sleep_sound: AudioStreamPlayer2D = $sleep_sound
@onready var awake_sound: AudioStreamPlayer2D = $awake_sound

var is_climbing: bool = false
var range = 25.0
func custom_behavior_start(delta):
	if direction: sprite.flip_h = true
	else:  sprite.flip_h = false
	if !is_on_floor():
		velocity += get_gravity() * delta

func damage(dp,hit_direction,caster):
	if !is_attacking:
		is_attacking = true
		if caster.name == "player":
			caster.noise += 60
	if Global.state != "playing":
		return
	if is_stunned:
		critical.visible = true
		Global.state = "cutscene"
		caster.visible = false
		sprite.visible = false
		critical.play("crit")
		critical_sound.play() 
		await critical.animation_finished
		critical.visible = false
		caster.visible = true
		sprite.visible = true
		Global.state = "playing"
		dp = dp * 3 + int(hp/7)
	direction = !hit_direction
	if hit_direction : velocity.x += knockback
	else : velocity.x -= knockback
	if i_frames.time_left == 0:
		if dp < hp:
			caster.noise += 30
			hp -= dp
			hit.play()
			modulate = Color.RED
			Global.freeze_mode = "enemy_hit"
			Global.state = "freeze"
		else:
			hp = 0
			sprite.play("die")
		i_frames.start()

func _ready() -> void:
	hp = 20
	attack = preload("res://objects/attacks/rat_attack/rat_attack.tscn") 
	range_component = $"components/Simple-range_component"
	attack_cast_component = $"components/Simple-cast_component"
	retreat_component = $"components/SleepSound-retreat_component"
	move_component  = $"components/Walk&Climb_component"
	attack_choose_component = $"components/Noise-attack_component"
	idle_component = $"components/Sleep-idle_component"


func _on_climb_time_timeout() -> void:
	is_climbing = false
