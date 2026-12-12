extends Node
func player_in_range(parent,player):
	if parent.last_state == "cast attack":
		return true
	else:
		if abs(player.position.x - parent.position.x) <= parent.range:
			return true
		return false
