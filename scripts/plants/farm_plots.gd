class_name FarmPlots
extends Node3D
## Odlingsplatserna på gården. Den första växtlådan finns från start; resten köps på datorn,
## i ordning, och ställs ut av drönaren på sin plats (barnen till den här noden).

signal changed

const GROUP: StringName = &"farm_plots"
const PLANTBOX: PackedScene = preload("res://scenes/plantbox.tscn")

@export var first_box: Plantbox
## Pris för växtlåda 2, 3, 4 ... En plats per pris.
@export var prices: Array[int] = [50, 150, 400]

## Köpta lådor, även de som fortfarande är på väg.
var bought: int = 0
## Lådorna som står på plats, i ordning.
var boxes: Array[Plantbox] = []


func _ready() -> void:
	add_to_group(GROUP)
	boxes.append(first_box)


static func find(from: Node) -> FarmPlots:
	return from.get_tree().get_first_node_in_group(GROUP) as FarmPlots


func plot_count() -> int:
	return prices.size() + 1


## Drar pengarna och skickar drönaren. False om pengarna inte räcker eller allt är köpt.
func buy_next(player: Node3D) -> bool:
	if bought >= prices.size() or not (player.get_node("Wallet") as Wallet).spend(prices[bought]):
		return false
	var spot := get_child(bought) as Node3D
	bought += 1
	DeliveryPoint.find(self).deliver_plot(spot.global_position, _place_box.bind(spot))
	changed.emit()
	return true


func _place_box(spot: Node3D) -> void:
	var box := PLANTBOX.instantiate() as Plantbox
	add_child(box)
	box.global_position = spot.global_position
	boxes.append(box)
	spot.visible = false
	changed.emit()
