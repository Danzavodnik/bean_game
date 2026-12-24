class_name SeedPack
extends Node3D
## Fröpåsens modell. Färg och text följer bönsorten.


func show_species(species: BeanSpecies) -> void:
	for part: MeshInstance3D in [$Band, $BeanLeft, $BeanRight]:
		part.set_surface_override_material(0, species.material)
	($Text as Label3D).text = species.display_name.to_upper()
