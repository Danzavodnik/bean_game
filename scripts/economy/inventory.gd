class_name Inventory
extends Node
## Ägda föremål i 9 platser. En plats är vald; en tom plats betyder bara händerna.
## Verktyg finns i ett exemplar. Bönor staplas, högst STACK_SIZE per plats.

signal slots_changed
signal selected_changed

const SLOT_COUNT: int = 9
const STACK_SIZE: int = 10
const EMPTY: StringName = &""

var slots: Array[StringName] = []
## Antal i varje plats.
var counts: Array[int] = []
var selected: int = 0


func _init() -> void:
	slots.resize(SLOT_COUNT)
	slots.fill(EMPTY)
	counts.resize(SLOT_COUNT)
	counts.fill(0)


func has_tool(id: StringName) -> bool:
	return slots.has(id)


func has_free_slot() -> bool:
	return slots.has(EMPTY)


## Lägger föremålet på första lediga platsen. False om det redan ägs eller allt är fullt.
func add_tool(id: StringName) -> bool:
	var index: int = slots.find(EMPTY)
	if has_tool(id) or index < 0:
		return false
	_set_slot(index, id, 1)
	return true


func remove_tool(id: StringName) -> void:
	var index: int = slots.find(id)
	if index >= 0:
		clear_slot(index)


## Platsen där ett staplingsbart föremål får plats, eller -1.
func stack_slot(id: StringName) -> int:
	for index: int in SLOT_COUNT:
		if slots[index] == id and counts[index] < STACK_SIZE:
			return index
	return slots.find(EMPTY)


## Lägger ett föremål på sin stapel. Ger platsen, eller -1 om det är fullt.
func add_stacked(id: StringName) -> int:
	var index: int = stack_slot(id)
	if index >= 0:
		_set_slot(index, id, counts[index] + 1)
	return index


## Tar bort ett föremål från platsen. Den sista tömmer platsen.
func remove_one(index: int) -> void:
	if counts[index] > 1:
		_set_slot(index, slots[index], counts[index] - 1)
	else:
		clear_slot(index)


## Antal av ett föremål i alla platser.
func count_of(id: StringName) -> int:
	var total: int = 0
	for index: int in SLOT_COUNT:
		if slots[index] == id:
			total += counts[index]
	return total


## Tar bort så många av ett föremål, från en eller flera staplar.
func remove_amount(id: StringName, amount: int) -> void:
	for i: int in amount:
		var index: int = slots.find(id)
		if index < 0:
			return
		remove_one(index)


func clear_slot(index: int) -> void:
	_set_slot(index, EMPTY, 0)


func select(index: int) -> void:
	var wrapped: int = posmod(index, SLOT_COUNT)
	if wrapped == selected:
		return
	selected = wrapped
	selected_changed.emit()


func select_tool(id: StringName) -> void:
	if has_tool(id):
		select(slots.find(id))


func selected_tool() -> StringName:
	return slots[selected]


func _set_slot(index: int, id: StringName, amount: int) -> void:
	var changed_item: bool = slots[index] != id
	slots[index] = id
	counts[index] = amount
	slots_changed.emit()
	if changed_item and index == selected:
		selected_changed.emit()
