extends CharacterBody2D
# #############################################

	#import des noeuds
@onready var player: AnimatedSprite2D = $PLAYER
@onready var ui_viewport: CanvasLayer = $"UI Viewport"
@onready var camera: Camera2D = $Camera
@onready var UI: Control = ui_viewport.UI
@onready var fade_transition: CanvasModulate = $fade_transition

## SOUNDS
@onready var footstep: AudioStreamPlayer = $sounds/footstep
@onready var hit_hurt: AudioStreamPlayer = $sounds/hitHurt
@onready var parry: AudioStreamPlayer = $sounds/parry
@onready var running: AudioStreamPlayer = $sounds/running
@onready var ladder_climb: AudioStreamPlayer = $sounds/ladder_climb
@onready var shield_hit: AudioStreamPlayer = $sounds/shield_hit
## TIMERS
@onready var shield_anti_spam: Timer = $"timers/shield_anti-spam"
@onready var parry_timer: Timer = $timers/parry_timer
@onready var climb_time: Timer = $timers/climb_time
@onready var iframe_timer: Timer = $timers/iframe_timer
@onready var freeze_timer: Timer = $timers/freeze_timer
@onready var get_up_timer: Timer = $"timers/get_up timer"
@onready var spawn_timer: Timer = $timers/spawn_timer
@onready var attack_animation_timer: Timer = $timers/attack_animation_timer
@onready var stamina_charge_timer: Timer = $timers/stamina_charge_timer
@onready var no_spawn_tp: Timer = $timers/no_spawn_tp # Empeche le joueur d'activer u  portail au spawn dans une room
# #############################################

	#init des var
#LES ATTAQUES	
@onready var attack1 = preload("res://objects/attacks/executioner_sword_attack/executioner_sword_attack.tscn")
#string
var actual_action: String = "IDLE"
#float
var SPEED: float = 50.0
var CLIMB_VELOCITY: float = -60.0
var noise: float = 0.0
var fall_noise: float = 0.0
var noise_goal: float = 0.0
var previous_velocity_y: float = 0.0
#int
var stamina: int = Global.max_stamina 
var run_factor: int = 1
var old_direction=0 #permet de voir si l'on passe de marcha a je marche plus
var hit_direction=0 #permet de savoir dans quel sens faire l'animation de hit
var knockback = 100
var active_attack = 1
#booleen
var is_running: bool = false
var noise_sensor: bool = true
var is_making_noise: bool = false
var debug_mode: bool = false
var is_getting_up: bool = false
var is_wall_climbing: bool = false
var is_straight_climbing: bool = false
var was_on_floor: bool = false
var is_transitioning: bool = false
var is_iframes: bool = false
var using_stamina: bool = false
var is_blocking: bool = false
var is_parrying: bool = false
var stamina_can_reload: bool = false
var is_stunned: bool = false
var is_attacking: bool = false
var can_charge_stamina: bool = false
var can_go_up: bool = false
# ##################################

## GESTION DE LA VIE
func damage(hp,direction,caster):
	var own_direction = bool((old_direction-1)/2)
	print(own_direction,direction)
	is_attacking = false
	knockback = 30 * hp
	if is_iframes or debug_mode or Global.state != "playing":
		return
	elif is_blocking && own_direction==direction:
		if is_parrying:
			parry.play()
			caster.stun()
			Global.freeze_mode = "parry"
			UI.freeze()
			freeze_timer.start()
		elif stamina > hp * 2:
			$sparks.sparks(direction)
			stamina -= hp * 2
			shield_hit.play()
			Global.freeze_mode = "shield_hit"
			UI.freeze()
			freeze_timer.start()
		else:
			stamina = 0
			Global.health_points -= hp - stamina
			camera.camera_shake()
			hit_hurt.play()
			hit_direction=int(direction)
			Global.freeze_mode = "player_hit"
			UI.freeze()
			is_iframes=true
			iframe_timer.start()
			freeze_timer.start()
			UI.show_damage_vignette(true)
	else:
		Global.health_points -= hp
		camera.camera_shake()
		hit_hurt.play()
		hit_direction=int(direction)
		Global.freeze_mode = "player_hit"
		UI.freeze()
		is_iframes=true
		iframe_timer.start()
		freeze_timer.start()
		UI.show_damage_vignette(true)
func check_life():
	if Global.health_points<1 and Global.state != "freeze":
		Global.state = "dying"
		fade_transition.fade_out()
	UI.upd_health(Global.health_points,Global.max_health)
func refill_health_points():
	Global.health_points = Global.max_health
func respawn():
	if Global.active_checkpoint in Global.checkpoints:
		#Global.save_game(Global.active_checkpoint)
		Global.tp_offset = Global.checkpoints[Global.active_checkpoint][0]
		refill_health_points()
		get_tree().change_scene_to_file(Global.checkpoints[Global.active_checkpoint][1])
		Global.state = "playing"
	else:
		get_tree().change_scene_to_file("res://scenes/start.tscn")

## HANDLINGS
func handle_stamina():
	if stamina <= 0:
		stamina = 0
	if stamina < Global.max_stamina && !using_stamina:
		if can_charge_stamina:
			stamina += 2
		elif stamina_charge_timer.time_left == 0:
			stamina_charge_timer.start()
	elif using_stamina:
		can_charge_stamina = false
		stamina_charge_timer.stop()
	UI.upd_stamina(stamina,Global.max_stamina)
func handle_gravity(delta):
	if is_on_floor():
		if !was_on_floor:
			#anim et gros bruit si grosse chutte
			if previous_velocity_y>350:
				if noise_sensor:
					fall_noise += previous_velocity_y / 30
					is_making_noise= true
				is_getting_up=true
				#la grosse chute a un cooldown
				get_up_timer.start()
			else: #petit bruit si petite chute
				if noise_sensor:
					fall_noise +=  previous_velocity_y / 30
					is_making_noise= true	
		was_on_floor=true
	else: #fait tomber le joueur
		was_on_floor=false
		# Add the gravity.
		velocity += get_gravity() * delta * 1/run_factor
func handle_noise():
	if noise_sensor:
		#borne du bruit et desincrementation si silencieux
		if noise>100: noise=100
		noise += fall_noise
		if fall_noise > 0 : fall_noise -= 2
		elif fall_noise < 0: fall_noise = 0
		if is_making_noise:
			noise_goal = 30 + abs(velocity.x)/3 + abs(velocity.y)/8
			if noise < noise_goal:
				noise += 1
			else:
				noise = noise_goal
		else:
			if noise >1: noise+=-0.5
			else: noise =0
		UI.noise_bar.value=noise
		is_making_noise= false

## ANIMATION
func animate_player(direction):
	if Global.state == "playing":
		if old_direction >= 0 : player.flip_h = true
		else : player.flip_h = false
		## DEBUG
		if debug_mode: actual_action="DEBUG"
		## ATTACK
		elif is_attacking:
			actual_action = "ATTACK"
		## GETTING UP	
		elif can_go_up:
			if is_straight_climbing: actual_action = "STRAIGHT_CLIMB"
		elif is_getting_up: actual_action = "GET_UP"
		## WALK CLIMB TRANSITION + BLOCK
		elif direction:
			if old_direction == -direction: is_transitioning = true
			if is_blocking: actual_action = "BLOCK"
			elif is_transitioning:
				player.flip_h = !player.flip_h
				actual_action = "TRANSITION"
			else:
				if is_wall_climbing: actual_action = "CLIMB"	
				elif is_running: actual_action = "RUN"
				else: actual_action = "WALK"
			old_direction=direction
		else: #tu ne fait rien
			if can_go_up: actual_action = "CLIMB_STATIC"
			if is_blocking:
				actual_action = "BLOCK"
			elif !is_getting_up && !debug_mode:
				if old_direction:
					actual_action = "IDLE_SIDE"
				else: actual_action = "IDLE"
	elif Global.state == "rest": actual_action = "REST"
	elif Global.state == "talking": actual_action = "IDLE"
	elif Global.state == "freeze" && Global.freeze_mode == "player_hit": actual_action = "HIT"
	elif Global.state == "cutscene": actual_action = "UPGRADE"
	elif Global.state == "dying": actual_action = "DYING"
func animation(actual_action_to_play):
	player.play(actual_action_to_play)		

## MOUVEMENT
func walk_and_wall_climb(direction,delta):
			# marcher/grimper aux murs droite/gauche
	if direction && !is_getting_up && !is_blocking && !is_attacking && Global.state == "playing":
		if run_factor == 1:
			if !footstep.playing:
				footstep.play()
		else:
			if !running.playing:
				running.play()
		if abs(velocity.x) >= SPEED:
			velocity.x = direction * SPEED  * (delta*62.5) * run_factor
		else:
			velocity.x += direction * SPEED * (delta*10) * run_factor
		if noise_sensor : #fait du bruit si tu marche
			is_making_noise= true
			
		if is_on_floor() && is_on_wall() && !is_wall_climbing:	
			climb_time.start()
			is_wall_climbing=true
			velocity.y = CLIMB_VELOCITY * (delta*62.5)  * run_factor
		elif is_wall_climbing:
			if !is_on_wall():
				climb_time.stop()
				is_wall_climbing=false
			else:
				velocity.y = CLIMB_VELOCITY * (delta*62.5)
	else: #tu ne fait rien
		velocity.x = move_toward(velocity.x, 0, SPEED)
	previous_velocity_y=velocity.y
func run():
	if Input.is_action_pressed("run"):
		if stamina > 0:
			run_factor = 2
			stamina -= 1
			using_stamina = true
		else:
			run_factor = 1
			using_stamina = true
	else:
		run_factor = 1
func climb_straight():    #permet au joueur de grimper sur les echelles
		is_straight_climbing = false
		if (can_go_up || debug_mode) && !is_blocking:
			if Input.is_action_pressed("up"):
				if !ladder_climb.playing:
					ladder_climb.play()
				is_straight_climbing = true
				velocity.y= CLIMB_VELOCITY	
				if noise_sensor : #fait du bruit si tu marche
					is_making_noise=true
			elif Input.is_action_pressed("down"):
				if !ladder_climb.playing:
					ladder_climb.play()
				is_straight_climbing = true
				velocity.y= -CLIMB_VELOCITY
				if noise_sensor : #fait du bruit si tu marche
					is_making_noise=true
			else:
				velocity.y=0
				ladder_climb.stop()

## ACTIONS
func start_attack():
	if !is_blocking && !is_attacking && stamina >= 10 && Global.state == "playing" && Global.have_sword:
		is_attacking = true
		attack_animation_timer.start()
		#stamina -= 20
		using_stamina = true
func send_attack():   
	if Global.state == "playing":
		$sounds/attack_swoosh.play()
		var new_attack = attack1.instantiate()
		new_attack.position.y = position.y - 2
		new_attack.position.x = position.x + 16 * old_direction
		new_attack.direction = old_direction >= 0
		new_attack.caster = self
		get_parent().add_child(new_attack)
	else:
		is_attacking = false		
func block():
	if Global.have_shield && Global.state == "playing":
		if Input.is_action_just_pressed("block") && shield_anti_spam.time_left == 0:
			using_stamina = true
			shield_anti_spam.start()
			is_blocking = true
			if !is_parrying:
				parry_timer.start()
				is_parrying = true
		elif Input.is_action_pressed("block"):
			using_stamina = true
			is_blocking = true
		else:
			is_blocking = false

## MISC
func add_coin(coin_value):
	Global.coins+=coin_value
	UI.change_coin_value(Global.coins)		
func show_text(text):     #montre un texte (instructions)
	if text=="KILL":
		UI.instruction.visible=false
	else:
		UI.instruction.text=text
		UI.instruction.visible=true	
func debugMode():         #passe en debug mode (god mode)	
	if debug_mode:
		set_collision_layer_value(1,true)
		set_collision_mask_value(1,true)
		debug_mode=false
		SPEED = 30.0
		CLIMB_VELOCITY = -80.0
	else:
		refill_health_points()
		set_collision_layer_value(1,false)
		set_collision_mask_value(1,false)
		debug_mode=true
		SPEED = 200.0
		CLIMB_VELOCITY = -120.0


## #######  FONCTIONS EVENT

func _on_can_go_up_body_entered(body: Node2D) -> void:
	can_go_up = true

func _on_can_go_up_body_exited(body: Node2D) -> void:
	can_go_up = false

func _on_climb_time_timeout() -> void: #timer du grimpage aux murs
	is_wall_climbing=false

func _on_get_up_timer_timeout() -> void: #timer grosse chute
	is_getting_up=false
	actual_action="IDLE"

func _on_player_animation_finished() -> void:
	if Global.state == "dying" && Global.health_points <= 0:
		respawn()
	elif is_transitioning:
		is_transitioning=false

func _on_iframe_timer_timeout() -> void:
	is_iframes = false
	UI.show_iframes_vignette(false)
	
func _on_freeze_timer_timeout() -> void:
	Global.state="playing"
	UI.unfreeze()
	if hit_direction == 1: velocity.x += knockback
	else : velocity.x -= knockback

func _on_parry_timer_timeout() -> void:
	is_parrying = false
	
func _on_spawn_timer_timeout() -> void:
	camera.position_smoothing_enabled = true

func _on_attack_animation_timer_timeout() -> void:
	if Global.state == "playing":
		send_attack()

func _on_stamina_charge_timer_timeout() -> void:
	can_charge_stamina = true

func _on_is_on_slope_body_entered(body: Node2D) -> void:
	SPEED = SPEED * 2
	print("in")

func _on_is_on_slope_body_exited(body: Node2D) -> void:
	SPEED = SPEED / 2
	print("out")
#################
## INITIALISATION
func _ready():
	ui_viewport.visible = true
	camera.position_smoothing_enabled = false
	fade_transition.visible=true
	UI.visible = true
	UI.change_coin_value(Global.coins)
	UI.rest_menu.visible = false
	fade_transition.fade_in()
	spawn_timer.start()

# ##################################

func _physics_process(delta: float) -> void:
# ###########################PLAYING
	var direction := Input.get_axis("left", "right")
	#mode playing (le perso bouge)	
	if Global.state=="playing":
		#declenche mode debug
		if Input.is_action_just_pressed("debug") && Global.dev_mode:
			debugMode()		
		handle_gravity(delta)
		
		## Move and sound
		using_stamina = false
		run()
		walk_and_wall_climb(direction,delta)
		climb_straight()
		
		##ACTIONS
		block()
		if Input.is_action_just_pressed("attack1"):
			start_attack()
		
		#HANDLING
		handle_stamina()
		handle_noise()
		check_life()
		move_and_slide()
		#global_position=round(global_position)

	#etat de repos	
	elif Global.state == "rest":
		pass
		
	#est hit
	elif Global.state == "freeze":
		pass
	elif Global.state == "cutscene":
		pass
	elif Global.state == "dying":
		pass
	animate_player(direction)	
	animation(actual_action)
