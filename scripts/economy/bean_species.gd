class_name BeanSpecies
extends Resource
## En bönsort: allt som skiljer sorterna åt. Ligger i data/beans/. Lägg nya sorter i BeanCatalog.

enum Element { EARTH, FIRE, WATER }

## T.ex. "green_bean". Föremål i snabbfältet heter "green_bean_1" (böna) och "seed_pack_green_bean" (fröpåse).
@export var id: StringName
@export var display_name: String
@export var element: Element = Element.EARTH
## Färgen på bönan, bladen och fröpåsen.
@export var material: Material
@export var monster_scene: PackedScene
## Kortet när bönan inspekteras.
@export var info: BeanInfo


func seed_id() -> StringName:
	return StringName("seed_pack_" + id)


func is_bean(item_id: StringName) -> bool:
	return String(item_id).begins_with(id + "_")
