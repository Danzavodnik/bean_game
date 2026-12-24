class_name Computer
extends Interactable
## Datorn i skjulet. E öppnar skärmen med apparna.

var _screen: ComputerScreen


func get_prompt(_player: Node3D) -> String:
	return "Use Computer"


func interact(player: Node3D) -> void:
	if is_instance_valid(_screen):
		return
	_screen = ComputerScreen.new()
	_screen.player = player as FirstPersonController
	# Sist i trädet, så att skärmen får tangenterna före spelarens föremål.
	get_tree().root.add_child(_screen)
	super(player)
