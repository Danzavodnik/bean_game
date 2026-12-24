class_name Equipment
extends Node
## Byter föremål med mushjulet och 1–9, och visar det valda i händerna.
## Föremål utan egen modell (spaden) visas som tomma händer.

@onready var _inventory: Inventory = get_node("../Inventory") as Inventory
@onready var _can: WateringCan = get_node("../Head/Camera/WateringCan") as WateringCan
@onready var _shears: Shears = get_node("../Head/Camera/Shears") as Shears
@onready var _bean: HeldBean = get_node("../Head/Camera/HeldBean") as HeldBean
@onready var _seeds: HeldSeeds = get_node("../Head/Camera/HeldSeeds") as HeldSeeds
@onready var _plot: HeldPlot = get_node("../Head/Camera/HeldPlot") as HeldPlot
@onready var _powder: HeldPowder = get_node("../Head/Camera/HeldPowder") as HeldPowder


func _ready() -> void:
	_inventory.selected_changed.connect(_refresh)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("slot_next"):
		_inventory.select(_inventory.selected + 1)
	elif event.is_action_pressed("slot_previous"):
		_inventory.select(_inventory.selected - 1)
	else:
		var index: int = _pressed_slot(event)
		if index < 0:
			return
		_inventory.select(index)
	# Så att mushjulet inte också räknas som ett klick i spelet.
	get_viewport().set_input_as_handled()


func _pressed_slot(event: InputEvent) -> int:
	for index: int in Inventory.SLOT_COUNT:
		if event.is_action_pressed("slot_%d" % (index + 1)):
			return index
	return -1


func _refresh() -> void:
	var id: StringName = _inventory.selected_tool()
	# Lägg undan först, så att bara en sak syns åt gången.
	if id != WateringCan.TOOL_ID:
		_can.set_equipped(false)
	if id != Shears.TOOL_ID:
		_shears.set_equipped(false)
	_bean.set_equipped(BeanCollector.is_bean(id), id)
	_seeds.set_equipped(BeanCatalog.of_seeds(id))
	_plot.set_equipped(id)
	_powder.set_equipped(BeanCatalog.of_powder(id))
	if id == WateringCan.TOOL_ID:
		_can.set_equipped(true)
	elif id == Shears.TOOL_ID:
		_shears.set_equipped(true)
