class_name SeedPack
extends Node3D
## Fröpåsens modell. Färg och text följer bönsorten.


func show_species(species: BeanSpecies) -> void:
	($Band as MeshInstance3D).set_surface_override_material(0, species.material)
	for place: Node3D in [$BeanLeft, $BeanRight]:
		for old: Node in place.get_children():
			old.free()
		place.add_child(species.make_model(0.12))
	($Text as Label3D).text = species.display_name.to_upper()
