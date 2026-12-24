class_name BuildItems
extends RefCounted
## Allt som köps på datorn och ställs ut på rutnätet: odlingsrutor och maskiner.

const PLOT: StringName = &"plot"
const PLOT_PRICE: int = 50
const BASIC_SPRINKLER: MachineType = preload("res://data/equipment/basic_sprinkler.tres")
const RECYCLER: MachineType = preload("res://data/equipment/recycler.tres")
const MIXING_STATION: MachineType = preload("res://data/equipment/mixing_station.tres")
const MACHINES: Array[MachineType] = [BASIC_SPRINKLER, RECYCLER, MIXING_STATION]


static func exists(id: StringName) -> bool:
	return id == PLOT or machine(id) != null


## Sorten för en maskin i snabbfältet, eller null.
static func machine(id: StringName) -> MachineType:
	for type: MachineType in MACHINES:
		if type.id == id:
			return type
	return null


static func price(id: StringName) -> int:
	return PLOT_PRICE if id == PLOT else machine(id).price


## T.ex. "5 plots" eller "1 sprinkler".
static func amount_text(id: StringName, amount: int) -> String:
	var word: String = "plot" if id == PLOT else machine(id).noun
	return "%d %s" % [amount, word if amount == 1 else word + "s"]


## Allt i en beställning, t.ex. ["5 plots", "1 sprinkler"].
static func list_texts(items: Dictionary[StringName, int]) -> PackedStringArray:
	var texts: PackedStringArray = []
	for id: StringName in items:
		texts.append(amount_text(id, items[id]))
	return texts


static func add_all(to: Dictionary[StringName, int], from: Dictionary[StringName, int]) -> void:
	for id: StringName in from:
		to[id] = to.get(id, 0) + from[id]
