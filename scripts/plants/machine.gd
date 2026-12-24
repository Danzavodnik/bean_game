class_name Machine
extends Interactable
## En maskin på sin egen ruta. FarmPlots ställer ut den och håller reda på var den står.

var type: MachineType


## False när något ligger i den.
func is_movable() -> bool:
	return true


func _lift_hint(player: Node3D) -> String:
	return "   [Q] Pick up" if HeldPlot.can_lift(player, self) else ""
