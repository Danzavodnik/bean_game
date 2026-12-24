class_name SellCart
extends Interactable
## Vagnen utanför skjulet. Lägg bönor i den med E och sälj dem sedan på datorn.

signal changed

## Så många bönor syns i vagnen; resten räknas bara.
const VISIBLE_BEANS: int = 18

## Bönans id i snabbfältet -> antal.
var contents: Dictionary[StringName, int] = {}
## Såld och väntar på drönaren.
var locked: bool = false

@onready var _load: Node3D = $Load


func get_prompt(player: Node3D) -> String:
	if locked:
		return "Sold! The drone is on its way"
	var carried: int = _carried_beans(player)
	if carried > 0:
		return "Put %d %s in the cart" % [carried, "bean" if carried == 1 else "beans"]
	if count() > 0:
		return "%d %s in the cart. Sell on the computer" % [count(), "bean" if count() == 1 else "beans"]
	return "Bring beans here to sell them"


func can_press(player: Node3D) -> bool:
	return not locked and _carried_beans(player) > 0


## Lägger alla bönor från snabbfältet i vagnen.
func interact(player: Node3D) -> void:
	if not can_press(player):
		return
	var inventory := player.get_node("Inventory") as Inventory
	for index: int in Inventory.SLOT_COUNT:
		var id: StringName = inventory.slots[index]
		if BeanCollector.is_bean(id):
			contents[id] = contents.get(id, 0) + inventory.counts[index]
			inventory.clear_slot(index)
	_refresh()
	super(player)


func count() -> int:
	var total: int = 0
	for id: StringName in contents:
		total += contents[id]
	return total


func value() -> int:
	var total: int = 0
	for id: StringName in contents:
		total += price_of(id) * contents[id]
	return total


static func price_of(id: StringName) -> int:
	return BeanCatalog.of_bean(id).price_for(BeanCollector.quality_of(id))


## Lägger tillbaka bönorna i snabbfältet. Det som inte får plats blir kvar.
func give_back(player: Node3D) -> void:
	if locked:
		return
	var inventory := player.get_node("Inventory") as Inventory
	for id: StringName in contents.keys():
		while contents[id] > 0 and inventory.add_stacked(id) >= 0:
			contents[id] -= 1
		if contents[id] == 0:
			contents.erase(id)
	_refresh()


## Drönaren tar allt.
func clear() -> void:
	contents.clear()
	locked = false
	_refresh()


func _carried_beans(player: Node3D) -> int:
	var inventory := player.get_node("Inventory") as Inventory
	var total: int = 0
	for index: int in Inventory.SLOT_COUNT:
		if BeanCollector.is_bean(inventory.slots[index]):
			total += inventory.counts[index]
	return total


func _refresh() -> void:
	for old: Node in _load.get_children():
		old.free()
	var placed: int = 0
	for id: StringName in contents:
		for i: int in contents[id]:
			if placed == VISIBLE_BEANS:
				break
			var bean: MeshInstance3D = BeanCatalog.of_bean(id).make_model(0.26)
			var holder := Node3D.new()
			holder.add_child(bean)
			var layer: int = placed / 9
			holder.position = Vector3((placed % 3 - 1) * 0.24, layer * 0.13, (placed / 3 % 3 - 1) * 0.36)
			holder.rotation = Vector3(PI * 0.5, placed * 1.3, 0.0)
			_load.add_child(holder)
			placed += 1
	changed.emit()
