class_name DeliveryPoint
extends Node3D
## Vagnen, leveransplatsen och drönaren utanför skjulet. Datorn säljer och beställer här.
## Drönaren gör ett ärende i taget.

signal changed

enum Job { PICK_UP, DROP_OFF, PLACE_PLOT }

const GROUP: StringName = &"delivery_point"

## Betalda beställningar som inte har kommit än.
var orders: Array[BeanSpecies] = []

var _jobs: Array[Job] = []
var _current_job: Job = Job.PICK_UP
var _busy: bool = false
## Växtlådor som ska ställas ut: plats och vad som ska göras när drönaren är framme.
var _plot_spots: Array[Vector3] = []
var _plot_actions: Array[Callable] = []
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


## Skickar drönaren med en växtlåda. on_placed körs när den ställs ner.
func deliver_plot(spot: Vector3, on_placed: Callable) -> void:
	_plot_spots.append(spot)
	_plot_actions.append(on_placed)
	_add_job(Job.PLACE_PLOT)


func status() -> String:
	if _busy:
		match _current_job:
			Job.PICK_UP:
				return "Drone: picking up your beans"
			Job.DROP_OFF:
				return "Drone: delivering your order"
			Job.PLACE_PLOT:
				return "Drone: bringing a new plant box"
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
		match _current_job:
			Job.PICK_UP:
				_drone.fly_job(_cart_spot.global_position, Drone.Cargo.NONE, Drone.Cargo.CRATE)
			Job.DROP_OFF:
				_drone_load = orders.duplicate()
				orders.clear()
				_drone.fly_job(_box_spot.global_position, Drone.Cargo.CRATE, Drone.Cargo.NONE)
			Job.PLACE_PLOT:
				_drone.fly_job(_plot_spots.pop_front(), Drone.Cargo.PLANTBOX, Drone.Cargo.NONE)
	changed.emit()


## Fröpåsar som är på väg, beställda eller i luften.
func packs_on_the_way() -> int:
	return orders.size() + _drone_load.size()


func _on_drone_arrived() -> void:
	if _current_job == Job.DROP_OFF:
		box.add(_drone_load)
		_drone_load = []
		return
	if _current_job == Job.PLACE_PLOT:
		(_plot_actions.pop_front() as Callable).call()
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
