class_name Sprinkler
extends Interactable
## Vattenspridaren på sin egen ruta. Sprutar av sig själv när en planta inom räckhåll börjar bli torr,
## och slutar när alla har fått nog. FarmPlots ställer ut den och håller reda på vad som står bredvid.

const CHECK_SECONDS: float = 0.5
const SPIN_SPEED: float = 7.0

var type: SprinklerType
var spraying: bool = false

var _check_in: float = 0.0

@onready var _head: Node3D = $Model/Head
@onready var _drops: Array[CPUParticles3D] = [$Model/Head/DropsA, $Model/Head/DropsB]


func get_prompt(player: Node3D) -> String:
	return type.display_name + ("   [Q] Pick up" if HeldPlot.can_lift(player, self) else "")


## Prompten informerar bara; E gör inget.
func can_press(_player: Node3D) -> bool:
	return false


func _process(delta: float) -> void:
	if spraying:
		_head.rotation.y += SPIN_SPEED * delta
		var all_full: bool = true
		for plot: Plantbox in _growing_plots():
			plot.add_water(delta * type.water_per_second, type.fill_to)
			all_full = all_full and plot.water >= type.fill_to
		if all_full:
			_set_spraying(false)
		return
	_check_in -= delta
	if _check_in <= 0.0:
		_check_in = CHECK_SECONDS
		if _growing_plots().any(func(plot: Plantbox) -> bool: return plot.water < type.start_below):
			_set_spraying(true)


func _set_spraying(on: bool) -> void:
	spraying = on
	for drops: CPUParticles3D in _drops:
		drops.emitting = on


func _growing_plots() -> Array[Plantbox]:
	var growing: Array[Plantbox] = []
	var farm := FarmPlots.find(self)
	var cell: Vector2i = FarmPlots.cell_at(global_position)
	for offset: Vector2i in type.reach:
		var plot: Plantbox = farm.plot_at(cell + offset)
		if plot and plot.state == Plantbox.State.GROWING:
			growing.append(plot)
	return growing
