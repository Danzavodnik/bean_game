class_name BuyerNpc
extends Interactable
## Gubben vid grinden. Har inget att handla med förrän det nya växtsystemet finns.


func get_prompt(_player: Node3D) -> String:
	return "Old Man: nothing to trade yet"


func can_press(_player: Node3D) -> bool:
	return false
