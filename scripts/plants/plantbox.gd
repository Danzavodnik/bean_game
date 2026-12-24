class_name Plantbox
extends Interactable
## En ruta på 1 x 1 m med plats för ett frö. E planterar, vattenkannan vattnar (PlotWatering), och när plantan
## är mogen har spelaren en stund på sig att skörda med E. Då hoppar bönan ut och slåss. Annars vissnar plantan.
## Rutor som ligger kant i kant blir en gemensam bädd. FarmPlots håller reda på var de står.

const GROUP: StringName = &"plantboxes"

enum State { EMPTY, GROWING, MONSTER, RIPE, WITHERED }

const DROP_SCENE: PackedScene = preload("res://scenes/enemies/bean_drop.tscn")
const RIPE_MATERIAL: Material = preload("res://materials/pal_ripe_plant.tres")
const WITHERED_MATERIAL: Material = preload("res://materials/pal_withered_plant.tres")
const RIPE_COLOR: Color = Color(1.0, 0.85, 0.3)
## Så många sekunder före slutet blir nedräkningen röd.
const HURRY_SECONDS: float = 30.0

## Sekunder till full växt utan bonus.
@export var grow_time: float = 60.0
## Vattennivå i procent.
@export var water_per_second: float = 8.0
@export var water_drain_per_second: float = 1.0
## Under den här nivån (det röda fältet) växer plantan inte.
@export var dry_below: float = 10.0
@export var sweet_spot_min: float = 60.0
@export var sweet_spot_max: float = 80.0
@export var sweet_spot_bonus: float = 1.2
## Hur långt isär bönorna hamnar när det blir flera.
@export var drop_spread: float = 0.4
## Hur långt från rutans mitt fienden landar.
@export var landing_distance: float = 1.9

var state: State = State.EMPTY
var water: float = 0.0
## 0-1.
var progress: float = 0.0
## Sekunder kvar att skörda innan plantan vissnar.
var harvest_left: float = 0.0
## Spelaren tittar på rutan: visa hela vattenmätaren. Sätts av PlotWatering.
var focused: bool = false

var _species: BeanSpecies
var _monster: BeanEnemy
var _care: PlantCare = PlantCare.new()

@onready var _shape: CollisionShape3D = $Shape
@onready var _plant_shape: CollisionShape3D = $PlantShape
@onready var _plant: Node3D = $Plant
@onready var _plant_parts: Array[MeshInstance3D] = [$Plant/Stem, $Plant/LeafLeft, $Plant/LeafRight]
## Här hänger bönor av den sort som växer.
@onready var _pods: Array[Node3D] = [$Plant/PodLeft, $Plant/PodRight]
@onready var _water_bar: WaterBar = $WaterBar
@onready var _sign: Label3D = $Sign


func _ready() -> void:
	add_to_group(GROUP)
	_set_state(State.EMPTY)


func get_prompt(player: Node3D) -> String:
	match state:
		State.RIPE:
			return "Harvest " + _species.display_name
		State.WITHERED:
			return "Remove withered plant"
	var text: String = "Plant " + HeldSeeds.of(player).species.display_name if can_press(player) else "Hold bean seeds to plant"
	return text + "   [Q] Pick up plot" if HeldPlot.can_lift(player, self) else text


func can_interact(_player: Node3D) -> bool:
	return state == State.EMPTY or state == State.RIPE or state == State.WITHERED


## En tom ruta kräver att spelaren håller fröpåsen.
func can_press(player: Node3D) -> bool:
	if state == State.EMPTY:
		var seeds := HeldSeeds.of(player)
		return seeds != null and seeds.can_plant()
	return can_interact(player)


func interact(player: Node3D) -> void:
	if not can_press(player):
		return
	match state:
		State.EMPTY:
			_plant_seed(HeldSeeds.of(player))
		State.RIPE:
			_spawn_monster()
		State.WITHERED:
			_set_state(State.EMPTY)
	super(player)


func _plant_seed(seeds: HeldSeeds) -> void:
	_species = seeds.species
	seeds.use_seed()
	for pod: Node3D in _pods:
		for old: Node in pod.get_children():
			old.free()
		pod.add_child(_species.make_model(0.26))
	water = 0.0
	progress = 0.0
	_care = PlantCare.new()
	_set_state(State.GROWING)


func _process(delta: float) -> void:
	if state == State.GROWING:
		_grow(delta)
	elif state == State.RIPE:
		harvest_left -= delta
		if harvest_left <= 0.0:
			_set_state(State.WITHERED)
		else:
			_show_countdown()


func _grow(delta: float) -> void:
	water = maxf(water - water_drain_per_second * delta, 0.0)
	_care.track_water(water, dry_below)
	if not is_dry():
		var growth: float = delta * (sweet_spot_bonus if is_in_sweet_spot() else 1.0) / grow_time
		_care.track_growth(growth, is_in_sweet_spot())
		progress = minf(progress + growth, 1.0)
	if progress >= 1.0:
		_ripen()
	else:
		_update_growth_visuals()


func _ripen() -> void:
	progress = 1.0
	harvest_left = _species.harvest_time
	_set_state(State.RIPE)


## Gör en växande planta mogen direkt (adminmenyn). False om inget växer här.
func finish_growing() -> bool:
	if state != State.GROWING:
		return false
	_ripen()
	return true


## Från kannan (PlotWatering) eller en vattenspridare. Över limit rinner det bara förbi.
func add_water(amount: float, limit: float = 100.0) -> void:
	if state == State.GROWING and water < limit:
		water = minf(water + amount, limit)


func is_dry() -> bool:
	return water < dry_below


func is_in_sweet_spot() -> bool:
	return water >= sweet_spot_min and water <= sweet_spot_max


## Går att lyfta och flytta.
func is_movable() -> bool:
	return state == State.EMPTY


## Döljer kanten mot rutor som ligger intill, så att de blir en bädd.
func show_edges(north: bool, south: bool, east: bool, west: bool) -> void:
	$EdgeNorth.visible = north
	$EdgeSouth.visible = south
	$EdgeEast.visible = east
	$EdgeWest.visible = west


## Allt som bara beror på läget: vad som syns, vad som går att träffa och om rutan behöver tid.
func _set_state(new_state: State) -> void:
	state = new_state
	var has_plant: bool = state != State.EMPTY
	_plant.visible = has_plant
	# Träffytan får inte skymma fienden eller bönorna den tappar.
	_shape.set_deferred("disabled", state == State.MONSTER)
	_plant_shape.set_deferred("disabled", not has_plant or state == State.MONSTER)
	set_process(state == State.GROWING or state == State.RIPE)
	_water_bar.visible = false
	_sign.visible = state == State.RIPE
	var material: Material = null
	if state == State.RIPE:
		material = RIPE_MATERIAL
	elif state == State.WITHERED:
		material = WITHERED_MATERIAL
	for part: MeshInstance3D in _plant_parts:
		part.material_override = material
	for pod: Node3D in _pods:
		pod.visible = state != State.WITHERED
	_plant.rotation.z = 0.5 if state == State.WITHERED else 0.0
	if state == State.GROWING:
		_update_growth_visuals()
	else:
		_plant.scale = Vector3(1.0, 0.6, 1.0) if state == State.WITHERED else Vector3.ONE
	if state == State.RIPE:
		_show_countdown()


## Mätaren syns bara på rutan spelaren tittar på; torra plantor längre bort har en skylt.
func _update_growth_visuals() -> void:
	_plant.scale = Vector3.ONE * lerpf(0.15, 1.0, progress)
	_water_bar.visible = focused
	_sign.visible = is_dry() and not focused
	if _sign.visible:
		_sign.text = "Dry!"
		_sign.modulate = WaterBar.WARNING_COLOR
	if focused:
		_water_bar.show_level(water)
		if is_dry():
			_water_bar.show_status("Too dry! Not growing", true)
		else:
			_water_bar.show_status("Quality: " + PlantCare.NAMES[_care.quality()], false)


func _show_countdown() -> void:
	_sign.text = "Ready!\n" + time_text(harvest_left)
	_sign.modulate = WaterBar.WARNING_COLOR if harvest_left <= HURRY_SECONDS else RIPE_COLOR


## T.ex. "3:05".
static func time_text(seconds: float) -> String:
	var whole: int = ceili(seconds)
	return "%d:%02d" % [whole / 60, whole % 60]


## Bönan hoppar ur plantan och landar bredvid. Plantan står kvar tills striden är slut.
func _spawn_monster() -> void:
	_set_state(State.MONSTER)
	_monster = _species.monster_scene.instantiate() as BeanEnemy
	_monster.died.connect(_on_monster_died)
	_monster.activated.connect(_remind_empty_hands)
	add_child(_monster)
	_monster.jump_to(global_position + Vector3.UP * 0.6, _landing_spot())
	var health := PlayerHealth.find(self)
	if health and not health.respawned.is_connected(_on_player_respawned):
		health.respawned.connect(_on_player_respawned)


## Med något i händerna går det inte att slå, så säg till när striden börjar.
func _remind_empty_hands() -> void:
	var camera := get_viewport().get_camera_3d()
	var hands := camera.get_node_or_null("Hands") if camera else null
	if hands and (hands.is_holding() or hands.is_right_hand_busy()):
		camera.owner.get_node("HUD").show_message("Put away what you're holding to punch!")


func _on_monster_died() -> void:
	_set_state(State.EMPTY)
	_drop_beans(_care.quality())


## Bättre kvalitet ger fler bönor.
func _drop_beans(quality: PlantCare.Quality) -> void:
	var amount: int = PlantCare.YIELDS[quality]
	for index: int in amount:
		var drop := DROP_SCENE.instantiate() as BeanDrop
		drop.species = _species
		drop.quality = quality
		get_parent().add_child(drop)
		var offset: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * index / amount) * drop_spread if amount > 1 else Vector3.ZERO
		drop.global_position = _monster.global_position + offset + Vector3.UP * 0.15
	var camera := get_viewport().get_camera_3d()
	if camera and camera.owner and camera.owner.has_node("HUD"):
		camera.owner.get_node("HUD").show_message("%s quality: %d %s" % [PlantCare.NAMES[quality], amount, "bean" if amount == 1 else "beans"])


## Spelaren förlorade: striden börjar om.
func _on_player_respawned() -> void:
	if state == State.MONSTER:
		_monster.reset_fight()


## Vid sidan av rutan, helst tvärs mot spelaren och inåt på gården. Aldrig i skjulet eller på andra sidan staketet.
func _landing_spot() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	var towards: Vector3 = camera.global_position - global_position if camera else Vector3.BACK
	towards.y = 0.0
	towards = towards.normalized() if towards.length() > 0.1 else Vector3.BACK
	var side: Vector3 = towards.cross(Vector3.UP)
	if side.dot(FarmPlots.YARD_CENTER - global_position) < 0.0:
		side = -side
	var farm := FarmPlots.find(self)
	for direction: Vector3 in [side, -side, -towards, towards]:
		var landing: Vector3 = global_position + direction * landing_distance
		if farm == null:
			return landing
		landing = farm.inside_fence(landing)
		if farm.is_open_ground(landing):
			return landing
	return global_position
