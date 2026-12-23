class_name Inventory
extends Node
## Ägda föremål i 9 platser. En plats är vald; en tom plats betyder bara händerna.

signal slots_changed
signal selected_changed

const SLOT_COUNT: int = 9
const EMPTY: StringName = &""

var slots: Array[StringName] = []
var selected: int = 0


func _init() -> void:
	slots.resize(SLOT_COUNT)
	slots.fill(EMPTY)


func has_tool(id: StringName) -> bool:
	return slots.has(id)


func has_free_slot() -> bool:
	return slots.has(EMPTY)


## Lägger föremålet på första lediga platsen. False om det redan ägs eller allt är fullt.
func add_tool(id: StringName) -> bool:
	var index: int = slots.find(EMPTY)
	if has_tool(id) or index < 0:
		return false
	slots[index] = id
	slots_changed.emit()
	if index == selected:
		selected_changed.emit()
	return true


func remove_tool(id: StringName) -> void:
	var index: int = slots.find(id)
	if index < 0:
		return
	slots[index] = EMPTY
	slots_changed.emit()
	if index == selected:
		selected_changed.emit()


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
