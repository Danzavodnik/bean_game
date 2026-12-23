class_name Inventory
extends Node
## Skördade bönor. Försäljning och pengar kommer i M5.

signal changed(total: int)

## Art-id -> antal.
var beans: Dictionary = {}


func add_bean(species: BeanSpecies) -> void:
	beans[species.id] = beans.get(species.id, 0) + 1
	changed.emit(total())


func total() -> int:
	var sum: int = 0
	for amount: int in beans.values():
		sum += amount
	return sum
