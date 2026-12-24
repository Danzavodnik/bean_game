class_name PlayerSlow
extends Node
## Gör spelaren långsammare en kort stund, t.ex. i lera. Skapas första gången den behövs och ligger i HUD:en,
## så att varken spelarens scen eller rörelsekod behöver ändras.

## Så länge sitter effekten i efter senaste beröringen.
const LINGER: float = 0.2

var _left: float = 0.0
var _player: FirstPersonController
var _walk: float
var _sprint: float
var _label: Label


static func of(health: PlayerHealth) -> PlayerSlow:
	var slow := health.owner.get_node_or_null("Slow") as PlayerSlow
	if slow == null:
		slow = PlayerSlow.new()
		slow.name = "Slow"
		slow._player = health.body() as FirstPersonController
		health.owner.add_child(slow)
		health.respawned.connect(slow._stop)
	return slow


func _ready() -> void:
	_label = Label.new()
	_label.text = "STUCK IN MUD"
	_label.add_theme_font_size_override("font_size", 22)
	_label.add_theme_color_override("font_color", Color(0.85, 0.62, 0.38))
	_label.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.04))
	_label.add_theme_constant_override("outline_size", 8)
	_label.position = Vector2(24, 128)
	_label.visible = false
	add_child(_label)


func is_slowed() -> bool:
	return _left > 0.0


## speed är andelen av farten som är kvar.
func slow(speed: float) -> void:
	if not is_slowed():
		_walk = _player.walk_speed
		_sprint = _player.sprint_speed
	_left = LINGER
	_player.walk_speed = _walk * speed
	_player.sprint_speed = _sprint * speed
	_label.visible = true


func _physics_process(delta: float) -> void:
	if is_slowed():
		_left -= delta
		if _left <= 0.0:
			_stop()


func _stop() -> void:
	if _label.visible:
		_player.walk_speed = _walk
		_player.sprint_speed = _sprint
	_left = 0.0
	_label.visible = false
