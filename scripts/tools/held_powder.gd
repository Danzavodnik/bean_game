class_name HeldPowder
extends Node3D
## Burken med material från återvinnaren i höger hand.

@onready var _powder: MeshInstance3D = $Jar/Powder


## Null = inget material i handen.
func set_equipped(species: BeanSpecies) -> void:
	visible = species != null
	if species:
		_powder.material_override = species.material
