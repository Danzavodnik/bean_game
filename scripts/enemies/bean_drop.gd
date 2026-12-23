class_name BeanDrop
extends Area3D
## Bönan som fienden tappar. Försvinner när spelaren går på den; den sparas inte.


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is FirstPersonController:
		queue_free()
