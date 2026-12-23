class_name Interactable
extends Area3D
## Allt spelaren kan titta på och trycka E på (dörr, växtlåda, gubben, butik ...).

signal interacted(player: Node3D)

## Text som visas i HUD. Tangenten läggs till av HUD:en.
@export var prompt: String = "Interagera"


func get_prompt(_player: Node3D) -> String:
	return prompt


func can_interact(_player: Node3D) -> bool:
	return true


## False när prompten bara informerar (ingen tangent visas).
func can_press(_player: Node3D) -> bool:
	return true


func interact(player: Node3D) -> void:
	interacted.emit(player)
