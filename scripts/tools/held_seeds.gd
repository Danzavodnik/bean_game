class_name HeldSeeds
extends Node3D
## Fröpåsen i höger hand. Håll den och tryck E på växtlådan för att plantera.
## En påse per bönsort. När fröna tar slut lämnar påsen snabbfältet.

@export var seeds_per_pack: int = 5

## Sorten som hålls just nu, eller null.
var species: BeanSpecies

## BeanSpecies -> antal frön kvar.
var _seeds_left: Dictionary[BeanSpecies, int] = {}

@onready var _pack: SeedPack = $SeedPack


## Spelarens fröpåse, eller null.
static func of(player: Node3D) -> HeldSeeds:
	return player.get_node_or_null("Head/Camera/HeldSeeds") as HeldSeeds


## Null = ingen påse i handen.
func set_equipped(new_species: BeanSpecies) -> void:
	species = new_species
	if species:
		_pack.show_species(species)
	visible = species != null


func count(of_species: BeanSpecies) -> int:
	return _seeds_left.get(of_species, 0)


## Fler frön av samma sort får alltid plats i samma påse.
func can_pick_up(new_species: BeanSpecies) -> bool:
	return _inventory().has_tool(new_species.seed_id()) or _inventory().has_free_slot()


## Lägger en full påse i snabbfältet och tar fram den. False om det inte finns plats.
func pick_up(new_species: BeanSpecies) -> bool:
	if not can_pick_up(new_species):
		return false
	_seeds_left[new_species] = count(new_species) + seeds_per_pack
	if _inventory().has_tool(new_species.seed_id()):
		_inventory().slots_changed.emit()
	else:
		_inventory().add_tool(new_species.seed_id())
	_inventory().select_tool(new_species.seed_id())
	return true


## Lägger till frön, eller tar bort dem om amount är negativt. Byter inte föremål i handen.
func add_seeds(of_species: BeanSpecies, amount: int) -> void:
	_seeds_left[of_species] = maxi(count(of_species) + amount, 0)
	if _seeds_left[of_species] == 0:
		_inventory().remove_tool(of_species.seed_id())
	elif not _inventory().add_tool(of_species.seed_id()):
		_inventory().slots_changed.emit()


func can_plant() -> bool:
	return visible and count(species) > 0


func use_seed() -> void:
	var used: BeanSpecies = species
	_seeds_left[used] -= 1
	if _seeds_left[used] > 0:
		# Snabbfältet visar antalet.
		_inventory().slots_changed.emit()
		return
	_inventory().remove_tool(used.seed_id())


func _inventory() -> Inventory:
	return owner.get_node("Inventory") as Inventory
