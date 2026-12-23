extends Node3D
## Spelarens nävar. Syns när inget hålls i handen.

@export var held_item: Node3D


func _ready() -> void:
	if held_item == null:
		held_item = get_node_or_null("../WateringCan") as Node3D
	if held_item:
		held_item.visibility_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	visible = held_item == null or not held_item.visible
