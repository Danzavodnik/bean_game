class_name BeanDrop
extends Area3D
## Bönan som fienden tappar. Försvinner när spelaren går på den; den sparas inte.

const GROUP: StringName = &"bean_drops"

## Sätts innan bönan läggs i världen. Tom = Jumping Bean.
@export var species: BeanSpecies
@export var quality: PlantCare.Quality = PlantCare.Quality.NORMAL


func _ready() -> void:
	add_to_group(GROUP)
	if species == null:
		species = BeanCatalog.JUMPING
	$Bean.add_child(species.make_model(0.32))
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is FirstPersonController:
		queue_free()
