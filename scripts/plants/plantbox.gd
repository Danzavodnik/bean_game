class_name Plantbox
extends Interactable
## En ruta, ett frö: E planterar med fröpåsen i handen, håll vänster musknapp för att vattna, och den färdiga bönan blir en fiende.

const GROUP: StringName = &"plantboxes"

enum State { EMPTY, GROWING, MONSTER }

const DROP_SCENE: PackedScene = preload("res://scenes/enemies/bean_drop.tscn")
## Tider i kannans "pour"-animation (sekunder): vattnet börjar, lutningen hålls, vattnet slutar.
const WATER_START_TIME: float = 0.38
const POUR_HOLD_TIME: float = 1.0
const WATER_END_TIME: float = 1.55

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
## Hur långt från lådans mitt fienden landar.
@export var landing_distance: float = 1.9

var state: State = State.EMPTY
var water: float = 0.0
## 0-1.
var progress: float = 0.0

var _species: BeanSpecies
var _monster: BeanEnemy
var _care: PlantCare = PlantCare.new()

@onready var _shape: CollisionShape3D = $Shape
@onready var _plant: Node3D = $Plant
## Här hänger bönor av den sort som växer.
@onready var _pods: Array[Node3D] = [$Plant/PodLeft, $Plant/PodRight]
@onready var _water_bar: WaterBar = $WaterBar


func _ready() -> void:
	add_to_group(GROUP)
	_plant.visible = false
	_water_bar.visible = false


func get_prompt(player: Node3D) -> String:
	return "Plant " + HeldSeeds.of(player).species.display_name if can_press(player) else "Hold bean seeds to plant"


func can_interact(_player: Node3D) -> bool:
	return state == State.EMPTY


## Kräver att spelaren håller fröpåsen.
func can_press(player: Node3D) -> bool:
	var seeds := HeldSeeds.of(player)
	return state == State.EMPTY and seeds != null and seeds.can_plant()


func interact(player: Node3D) -> void:
	if not can_press(player):
		return
	_species = HeldSeeds.of(player).species
	HeldSeeds.of(player).use_seed()
	for pod: Node3D in _pods:
		for old: Node in pod.get_children():
			old.free()
		pod.add_child(_species.make_model(0.26))
	state = State.GROWING
	water = 0.0
	progress = 0.0
	_care = PlantCare.new()
	_plant.visible = true
	_water_bar.visible = true
	_update_visuals()
	super(player)


func _process(delta: float) -> void:
	var pouring_here: bool = _hold_pour()
	if state != State.GROWING:
		return
	if pouring_here:
		water = minf(water + water_per_second * delta, 100.0)
	water = maxf(water - water_drain_per_second * delta, 0.0)
	_care.track_water(water, dry_below)
	if not is_dry():
		var growth: float = delta * (sweet_spot_bonus if is_in_sweet_spot() else 1.0) / grow_time
		_care.track_growth(growth, is_in_sweet_spot())
		progress = minf(progress + growth, 1.0)
	_update_visuals()
	if progress >= 1.0:
		_spawn_monster()


## Kort läge för datorn.
func status_text() -> String:
	match state:
		State.GROWING:
			var text: String = "%s: %d%% grown, water %d%%" % [_species.display_name, floori(progress * 100.0), roundi(water)]
			return text + "  Too dry!" if is_dry() else text
		State.MONSTER:
			return _species.display_name + " is loose!"
	return "Ready to plant"


func is_dry() -> bool:
	return water < dry_below


func is_in_sweet_spot() -> bool:
	return water >= sweet_spot_min and water <= sweet_spot_max


## Håller kannan lutad så länge knappen är nere. True när vattnet rinner och spelaren tittar på lådan.
func _hold_pour() -> bool:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return false
	var can := camera.get_node_or_null("WateringCan") as WateringCan
	var interactor := camera.get_node_or_null("Interactor") as RayCast3D
	if can == null or interactor == null:
		return false
	var animation := can.get_node("AnimationPlayer") as AnimationPlayer
	var held: bool = can.visible and Input.is_action_pressed("use_tool") \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if held and not can.is_pouring():
		can.pour()
	# Pausa mitt i hällningen medan knappen hålls; annars spelas animationen klart.
	var paused: bool = held and can.is_pouring() and animation.current_animation_position >= POUR_HOLD_TIME
	animation.speed_scale = 0.0 if paused else 1.0
	if not held or not can.is_pouring():
		return false
	var position_in_pour: float = animation.current_animation_position
	return position_in_pour >= WATER_START_TIME and position_in_pour <= WATER_END_TIME \
			and interactor.get_collider() == self


func _update_visuals() -> void:
	_plant.scale = Vector3.ONE * lerpf(0.15, 1.0, progress)
	_water_bar.show_level(water)
	if is_dry():
		_water_bar.show_status("Too dry! Not growing", true)
	else:
		_water_bar.show_status("Quality: " + PlantCare.NAMES[_care.quality()], false)


## Bönan hoppar ur plantan och landar bredvid lådan. Plantan står kvar tills striden är slut.
func _spawn_monster() -> void:
	state = State.MONSTER
	_water_bar.visible = false
	# Lådans träffyta får inte skymma fienden.
	_shape.disabled = true
	_monster = _species.monster_scene.instantiate() as BeanEnemy
	_monster.died.connect(_on_monster_died)
	_monster.activated.connect(_remind_empty_hands)
	add_child(_monster)
	_monster.jump_to(global_position + Vector3.UP * 0.6, global_position + _landing_offset())
	var health := PlayerHealth.find(self)
	if health and not health.respawned.is_connected(_on_player_respawned):
		health.respawned.connect(_on_player_respawned)


## Med kannan eller saxen framme går det inte att slå, så säg till när striden börjar.
func _remind_empty_hands() -> void:
	var camera := get_viewport().get_camera_3d()
	var hands := camera.get_node_or_null("Hands") if camera else null
	if hands and (hands.is_holding() or hands.is_right_hand_busy()):
		camera.owner.get_node("HUD").show_message("Put away what you're holding to punch!")


func _on_monster_died() -> void:
	state = State.EMPTY
	_plant.visible = false
	_shape.set_deferred("disabled", false)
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


## Vid sidan av lådan, tvärs mot spelaren och inåt på gården.
func _landing_offset() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	var towards: Vector3 = camera.global_position - global_position if camera else Vector3.BACK
	towards.y = 0.0
	var side: Vector3 = towards.normalized().cross(Vector3.UP)
	if side.dot(-global_position) < 0.0:
		side = -side
	# Inte för nära staketet (gården är 30 x 20 m).
	var landing: Vector3 = global_position + side * landing_distance
	landing.x = clampf(landing.x, -14.0, 14.0)
	landing.z = clampf(landing.z, -19.0, -1.0)
	return landing - global_position
