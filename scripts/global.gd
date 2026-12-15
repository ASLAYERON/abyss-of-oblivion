extends Node
var can_go_up = false #echelle et grimpable qui previennent le player que "up" marche
var state = "playing" #le "state" rythmes les phases (jeu, ui, cutscene ...)
var tp_offset = Vector2(0,0)#spawn au tt debut du jeu, 
							   #apres pour tp le player devant le bon portail a l'entree d'une zone
var is_loading = false
var Altstein_progression = 0
var Vespillo_progression = 0
var Geld_Kampfer_progression = 0
var coins = 0
var have_shield = false
var have_sword = false
var max_health = 50
var health_points = max_health
var max_stamina = 100
var stamina = max_stamina
var active_checkpoint: String = ""

var freeze_mode = ""
var dev_mode = true

var checkpoints = {
	"Foret des morts": [Vector2(-135.0, 232.0),"res://levels/arrival.tscn"],
	"Cavernes":[Vector2(51.0, 8.0),"res://levels/zones/CAVES/cave_1_2.tscn"],
	"Antre fongique":[Vector2(10.0,24.0),"res://levels/zones/CAVES/cave_5_3.tscn"],
	"Rives des ruines": [Vector2(-321.0,599.0),"res://levels/sewer_part2.tscn"],
	#VIEUX CHECKPOINTS POUR ANCIENNES CAVEs (le nv unique n'est plus utilisé, remplacé par des salles Zones->cave)
	#"Antre des rats": [Vector2(1161.0, 184.0),"res://levels/caves.tscn"],
	#"Camp de l'ancien heros": [Vector2(1465.0, 1224.0),"res://levels/caves.tscn"],
	#"Caveau du roi des rats": [Vector2(-408.0, 1032.0),"res://levels/caves.tscn"],
}

var chest = {
	# fonctionnement de l'ancienne caves (1 seule scene)
	"caves": [false, false,false, false,false, false,false]
	#nv fonctionnement
	#"caves":[false]
}

func save_game(new_active_checkpoint) -> void:
	active_checkpoint = new_active_checkpoint
	saveSystem._save()
