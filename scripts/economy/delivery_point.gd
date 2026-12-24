class_name DeliveryPoint
extends Node3D
## Vagnen, leveransplatsen och drönaren utanför skjulet. Datorn säljer och beställer här.
## Drönaren gör ett ärende i taget.

signal changed

enum Job { PICK_UP, DROP_OFF }

const GROUP: StringName = &"delivery_point"

## Betalda beställningar som inte har kommit än.
var orders: Array[BeanSpecies] = []
## Odlingsrutor och vattenspridare: id -> antal.
var item_orders: Dictionary[StringName, int] = {}

var _jobs: Array[Job] = []
var _current_job: Job = Job.PICK_UP
var _busy: bool = false
## Det drönaren bär på just nu.
var _drone_load: Array[BeanSpecies] = []
var _drone_items: Dictionary[StringName, int] = {}
## Den som får pengarna.
var _seller: Node3D

@onready var cart: SellCart = $Cart
@onready var box: DeliveryBox = $Box
@onready var _drone: Drone = $Drone
@onready var _cart_spot: Marker3D = $CartSpot
@onready var _box_spot: Marker3D = $BoxSpot


func _ready() -> void:
	add_to_group(GROUP)
	cart.changed.connect(changed.emit)
	box.changed.connect(changed.emit)
	_drone.arrived.connect(_on_drone_arrived)
	_drone.gone.connect(_on_drone_gone)


static func find(from: Node) -> DeliveryPoint:
	return from.get_tree().get_first_node_in_group(GROUP) as DeliveryPoint


## Säljer allt i vagnen. Pengarna kommer när drönaren hämtar bönorna.
func sell_cart(player: Node3D) -> void:
	if cart.locked or cart.count() == 0:
		return
	_seller = player
	cart.locked = true
	_add_job(Job.PICK_UP)


## Drar pengarna direkt. False om de inte räcker.
func order(player: Node3D, species: BeanSpecies, price: int) -> bool:
	if not (player.get_node("Wallet") as Wallet).spend(price):
		return false
	orders.append(species)
	_order_delivery()
	return true


## Odlingsrutor och vattenspridare kommer med samma drönare som fröna. Drar pengarna direkt.
func order_items(player: Node3D, id: StringName, amount: int) -> bool:
	if not (player.get_node("Wallet") as Wallet).spend(BuildItems.price(id) * amount):
		return false
	item_orders[id] = item_orders.get(id, 0) + amount
	_order_delivery()
	return true


func _order_delivery() -> void:
	# Flera beställningar kan åka med samma drönare, om den inte redan har lyft.
	if not _jobs.has(Job.DROP_OFF):
		_add_job(Job.DROP_OFF)
	changed.emit()


func status() -> String:
	if _busy:
		match _current_job:
			Job.PICK_UP:
				return "Drone: picking up your beans"
			Job.DROP_OFF:
				return "Drone: delivering your order"
	if not box.is_empty():
		return "Your delivery is waiting outside the shed"
	return "Drone: ready"


func _add_job(job: Job) -> void:
	_jobs.append(job)
	_start_next_job()


func _start_next_job() -> void:
	if not _busy and not _jobs.is_empty():
		_busy = true
		_current_job = _jobs.pop_front()
		match _current_job:
			Job.PICK_UP:
				_drone.fly_job(_cart_spot.global_position, Drone.Cargo.NONE, Drone.Cargo.CRATE)
			Job.DROP_OFF:
				_drone_load = orders.duplicate()
				orders.clear()
				_drone_items = item_orders.duplicate()
				item_orders.clear()
				var only_plots: bool = _drone_load.is_empty() and _drone_items.keys() == [BuildItems.PLOT]
				var cargo: Drone.Cargo = Drone.Cargo.PLANTBOX if only_plots else Drone.Cargo.CRATE
				_drone.fly_job(_box_spot.global_position, cargo, Drone.Cargo.NONE)
	changed.emit()


## Fröpåsar som är på väg, beställda eller i luften.
func packs_on_the_way() -> int:
	return seeds_on_the_way().size()


func seeds_on_the_way() -> Array[BeanSpecies]:
	return orders + _drone_load


func items_on_the_way() -> Dictionary[StringName, int]:
	var items: Dictionary[StringName, int] = _drone_items.duplicate()
	BuildItems.add_all(items, item_orders)
	return items


func _on_drone_arrived() -> void:
	if _current_job == Job.DROP_OFF:
		var packs: Array[BeanSpecies] = _drone_load
		var items: Dictionary[StringName, int] = _drone_items
		_drone_load = []
		_drone_items = {}
		box.add(packs, items)
		return
	var amount: int = cart.count()
	var money: int = cart.value()
	cart.clear()
	if is_instance_valid(_seller):
		(_seller.get_node("Wallet") as Wallet).add(money)
		_seller.get_node("HUD").show_message("Sold %d %s: +%d BC" % [amount, "bean" if amount == 1 else "beans", money])


func _on_drone_gone() -> void:
	_busy = false
	_start_next_job()
