class_name FirstPersonController
extends CharacterBody3D
## Gå, titta, hoppa och springa i första person. Esc släpper musen, klick fångar den igen.

@export var walk_speed: float = 4.0
@export var sprint_speed: float = 6.5
@export var jump_height: float = 1.1
@export var gravity: float = 20.0
## Radianer per pixel musrörelse.
@export var mouse_sensitivity: float = 0.002
@export_range(0.0, 89.0) var max_pitch_degrees: float = 85.0

## Sätts till false av t.ex. menyer så att spelaren står still.
var control_enabled: bool = true

@onready var _head: Node3D = $Head


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and control_enabled \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look((event as InputEventMouseMotion).screen_relative)


## Vrider kroppen i sidled och huvudet upp/ner.
func look(mouse_delta: Vector2) -> void:
	rotate_y(-mouse_delta.x * mouse_sensitivity)
	var limit: float = deg_to_rad(max_pitch_degrees)
	_head.rotation.x = clampf(_head.rotation.x - mouse_delta.y * mouse_sensitivity, -limit, limit)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif control_enabled and Input.is_action_just_pressed("jump"):
		velocity.y = sqrt(2.0 * gravity * jump_height)

	var input: Vector2 = Vector2.ZERO
	if control_enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var speed: float = sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var direction: Vector3 = transform.basis * Vector3(input.x, 0.0, input.y)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()
