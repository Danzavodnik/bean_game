class_name Inventory
extends Node
## Skördade bönor, frön och ägda verktyg.

signal changed(total: int)
## Valt frö eller antalet frön har ändrats.
signal seed_changed(species: BeanSpecies, count: int)

## Gratisfröet som aldrig tar slut, så att spelaren inte kan köra fast.
@export var free_seed: BeanSpecies = preload("res://data/species/common.tres")

## BeanSpecies -> antal skördade.
var beans: Dictionary = {}
## BeanSpecies -> antal köpta frön.
var seeds: Dictionary = {}
var tools: Array[StringName] = []
var selected_seed: BeanSpecies


func _ready() -> void:
	selected_seed = free_seed


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_seed"):
		cycle_seed()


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


func seed_count(species: BeanSpecies) -> int:
	return seeds.get(species, 0)


func add_seed(species: BeanSpecies) -> void:
	seeds[species] = seed_count(species) + 1
	_select(species)


## Förbrukar ett frö. Gratisfröet förbrukas aldrig.
func use_seed(species: BeanSpecies) -> void:
	if species == free_seed:
		return
	seeds[species] = seed_count(species) - 1
	if seeds[species] <= 0:
		seeds.erase(species)
		_select(free_seed)
	else:
		_select(species)


func cycle_seed() -> void:
	var available: Array = [free_seed] + seeds.keys()
	_select(available[(available.find(selected_seed) + 1) % available.size()])


func has_tool(id: StringName) -> bool:
	return tools.has(id)


func add_tool(id: StringName) -> void:
	if not has_tool(id):
		tools.append(id)


func _select(species: BeanSpecies) -> void:
	selected_seed = species
	seed_changed.emit(species, seed_count(species))
