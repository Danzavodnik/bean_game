class_name BeanDrop
extends Area3D
## Bönan som fienden tappar. Försvinner när spelaren går på den; den sparas inte.

## Sätts innan bönan läggs i världen. Tom = Green Bean.
@export var species: BeanSpecies


func _ready() -> void:
	if species:
		($Bean as MeshInstance3D).set_surface_override_material(0, species.material)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is FirstPersonController:
		queue_free()
