class_name Recycler
extends Machine
## Återvinnaren: lägg i bönor med E, så maler den dem en i taget. En böna blir ett material av samma sort.
## Kvaliteten spelar ingen roll. Materialet ligger kvar i maskinen tills spelaren tar det.

@export var seconds_per_bean: float = 3.0
## Så många bönor får plats på en gång.
@export var capacity: int = 20

## Bönorna som väntar. Den första mals just nu.
var queue: Array[BeanSpecies] = []
## Färdigt material: sort -> antal.
var output: Dictionary[BeanSpecies, int] = {}

var _time_left: float = 0.0
var _hopper_bean: BeanSpecies

@onready var _model: Node3D = $Model
@onready var _gears: Array[Node3D] = [$Model/GearLeft, $Model/GearRight]
@onready var _hopper: Node3D = $Model/Hopper
@onready var _jar: Node3D = $Model/Jar
@onready var _jar_powder: MeshInstance3D = $Model/Jar/Powder
@onready var _sign: Label3D = $Sign


func _ready() -> void:
	_refresh()


func get_prompt(player: Node3D) -> String:
	var bean: BeanSpecies = _held_bean(player)
	if bean:
		var amount: int = _amount_to_add(player)
		if amount == 0:
			return "The recycler is full"
		return "Recycle %d %s%s" % [amount, bean.display_name, "" if amount == 1 else "s"]
	if output_count() > 0:
		return "Take %d powder" % output_count() if _can_take(player) else "Inventory full"
	if not queue.is_empty():
		return "Recycling: %d left" % queue.size()
	return "Hold beans to recycle them" + _lift_hint(player)


func can_press(player: Node3D) -> bool:
	if _held_bean(player):
		return _amount_to_add(player) > 0
	return _can_take(player)


## Med bönor i handen: lägg i hela stapeln. Annars: ta materialet.
func interact(player: Node3D) -> void:
	if not can_press(player):
		return
	if _held_bean(player):
		_add_beans(player)
	else:
		_take_output(player)
	_refresh()
	super(player)


func is_movable() -> bool:
	return queue.is_empty() and output.is_empty()


func output_count() -> int:
	var total: int = 0
	for species: BeanSpecies in output:
		total += output[species]
	return total


func _process(delta: float) -> void:
	if queue.is_empty():
		return
	_gears[0].rotation.x += 6.0 * delta
	_gears[1].rotation.x -= 6.0 * delta
	_model.position = Vector3(randf_range(-0.006, 0.006), 0.0, randf_range(-0.006, 0.006))
	_time_left -= delta
	# Bönan sjunker ner i tratten medan den mals.
	_hopper.position.y = lerpf(0.93, 1.1, clampf(_time_left / seconds_per_bean, 0.0, 1.0))
	if _time_left <= 0.0:
		var done: BeanSpecies = queue.pop_front()
		output[done] = output.get(done, 0) + 1
		_time_left = seconds_per_bean
		_refresh()


func _add_beans(player: Node3D) -> void:
	var inventory := player.get_node("Inventory") as Inventory
	var bean: BeanSpecies = _held_bean(player)
	if queue.is_empty():
		_time_left = seconds_per_bean
	for i: int in _amount_to_add(player):
		queue.append(bean)
		inventory.remove_one(inventory.selected)


func _take_output(player: Node3D) -> void:
	var inventory := player.get_node("Inventory") as Inventory
	var taken: PackedStringArray = []
	for species: BeanSpecies in output.keys():
		var amount: int = 0
		while output[species] > 0 and inventory.add_stacked(species.powder_id()) >= 0:
			output[species] -= 1
			amount += 1
		if amount > 0:
			taken.append("+%d %s" % [amount, species.powder_name()])
		if output[species] == 0:
			output.erase(species)
	player.get_node("HUD").show_message("   ".join(taken))


func _can_take(player: Node3D) -> bool:
	var inventory := player.get_node("Inventory") as Inventory
	return output.keys().any(func(species: BeanSpecies) -> bool: return inventory.stack_slot(species.powder_id()) >= 0)


func _held_bean(player: Node3D) -> BeanSpecies:
	return BeanCatalog.of_bean((player.get_node("Inventory") as Inventory).selected_tool())


func _amount_to_add(player: Node3D) -> int:
	var inventory := player.get_node("Inventory") as Inventory
	return mini(inventory.counts[inventory.selected], capacity - queue.size())


func _refresh() -> void:
	var lines: PackedStringArray = []
	if not queue.is_empty():
		lines.append("Recycling: %d" % queue.size())
	if output_count() > 0:
		lines.append("Ready: %d" % output_count())
		_jar_powder.material_override = (output.keys().back() as BeanSpecies).material
	_jar.visible = output_count() > 0
	_sign.text = "\n".join(lines)
	_sign.visible = not lines.is_empty()
	_show_hopper_bean(null if queue.is_empty() else queue[0])
	if queue.is_empty():
		_model.position = Vector3.ZERO


func _show_hopper_bean(species: BeanSpecies) -> void:
	if species == _hopper_bean:
		return
	_hopper_bean = species
	for old: Node in _hopper.get_children():
		old.queue_free()
	if species:
		_hopper.add_child(species.make_model(0.3))
