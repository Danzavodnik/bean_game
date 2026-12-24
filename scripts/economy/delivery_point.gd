class_name DeliveryPoint
extends Node3D
## Vagnen, leveransplatsen och drönaren utanför skjulet. Datorn säljer och beställer här.
## Drönaren gör ett ärende i taget.

signal changed

enum Job { PICK_UP, DROP_OFF }

const GROUP: StringName = &"delivery_point"

## Betalda beställningar som inte har kommit än.
var orders: Array[BeanSpecies] = []

var _jobs: Array[Job] = []
var _current_job: Job = Job.PICK_UP
var _busy: bool = false
## Det drönaren bär på just nu.
var _drone_load: Array[BeanSpecies] = []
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
	# Flera beställningar kan åka med samma drönare, om den inte redan har lyft.
	if not _jobs.has(Job.DROP_OFF):
		_add_job(Job.DROP_OFF)
	changed.emit()
	return true


func status() -> String:
	if _busy:
		return "Drone: picking up your beans" if _current_job == Job.PICK_UP else "Drone: delivering your order"
	if not box.packs.is_empty():
		return "Your delivery is waiting outside the shed"
	return "Drone: ready"


func _add_job(job: Job) -> void:
	_jobs.append(job)
	_start_next_job()


func _start_next_job() -> void:
	if not _busy and not _jobs.is_empty():
		_busy = true
		_current_job = _jobs.pop_front()
		var spot: Marker3D = _cart_spot if _current_job == Job.PICK_UP else _box_spot
		if _current_job == Job.DROP_OFF:
			_drone_load = orders.duplicate()
			orders.clear()
		_drone.fly_job(spot.global_position, _current_job == Job.DROP_OFF)
	changed.emit()


## Fröpåsar som är på väg, beställda eller i luften.
func packs_on_the_way() -> int:
	return orders.size() + _drone_load.size()


func _on_drone_arrived() -> void:
	if _current_job == Job.DROP_OFF:
		box.add(_drone_load)
		_drone_load = []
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
