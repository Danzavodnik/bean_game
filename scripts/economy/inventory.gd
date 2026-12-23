class_name Inventory
extends Node
## Skördade bönor som ännu inte är sålda.

signal changed(total: int)

## BeanSpecies -> antal.
var beans: Dictionary = {}


func add_bean(species: BeanSpecies) -> void:
	beans[species] = beans.get(species, 0) + 1
	changed.emit(total())


func total() -> int:
	var sum: int = 0
	for amount: int in beans.values():
		sum += amount
	return sum


## Vad allt är värt hos gubben.
func value() -> int:
	var sum: int = 0
	for species: BeanSpecies in beans:
		sum += species.base_sell_price * beans[species]
	return sum


## Tömmer förrådet och returnerar värdet.
func take_all() -> int:
	var sum: int = value()
	beans.clear()
	changed.emit(0)
	return sum
