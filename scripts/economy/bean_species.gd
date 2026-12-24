class_name BeanSpecies
extends Resource
## En bönsort: allt som skiljer sorterna åt. Ligger i data/beans/. Lägg nya sorter i BeanCatalog.

enum Element { EARTH, FIRE, WATER, LIGHTNING, NONE, STEAM, LAVA, MUD, PLASMA, STORM, MAGNET }

## T.ex. "jumping_bean". Föremål i snabbfältet heter "jumping_bean_1" (böna) och "seed_pack_jumping_bean" (fröpåse).
@export var id: StringName
@export var display_name: String
@export var element: Element = Element.EARTH
## Bönans form med färger. Används för fienden, bönan i handen och på marken, fröpåsen och plantan.
@export var mesh: Mesh
## Färgen på fröpåsen.
@export var material: Material
@export var monster_scene: PackedScene
## Pris för en böna av normal kvalitet.
@export var sell_price: int = 4
## Pris för en fröpåse i butiken.
@export var seed_price: int = 10
## Sekunder som den mogna plantan väntar på att skördas innan den vissnar.
@export var harvest_time: float = 240.0
## De två bönorna som blandas till den här. Tomt för grundbönorna, som säljs i butiken.
## Resource i stället för BeanSpecies: ett skript som pekar på sig självt släpps inte när spelet stängs.
@export var parents: Array[Resource] = []
## Kortet när bönan inspekteras.
@export var info: BeanInfo


func seed_id() -> StringName:
	return StringName("seed_pack_" + id)


## Materialet som återvinnaren gör av bönan.
func powder_id() -> StringName:
	return StringName("powder_" + id)


## T.ex. "Chili Powder".
func powder_name() -> String:
	return display_name.get_slice(" ", 0) + " Powder"


func is_bean(item_id: StringName) -> bool:
	return String(item_id).begins_with(id + "_")


## False för bönor som bara ger 0 BC.
func is_worth_money() -> bool:
	return sell_price > 0


func price_for(quality: PlantCare.Quality) -> int:
	return roundi(sell_price * PlantCare.PRICE_FACTORS[quality])


## Bönan som en liten modell, centrerad och stående på längden.
func make_model(length: float) -> MeshInstance3D:
	var model := MeshInstance3D.new()
	model.mesh = mesh
	var box: AABB = mesh.get_aabb()
	var turn: Basis = Basis(Vector3.BACK, PI * 0.5) if box.size.x > box.size.y else Basis.IDENTITY
	turn = turn.scaled(Vector3.ONE * length / box.get_longest_axis_size())
	model.transform = Transform3D(turn, turn * -box.get_center())
	return model
