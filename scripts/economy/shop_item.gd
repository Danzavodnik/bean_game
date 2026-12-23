class_name ShopItem
extends Resource
## En vara på butiksväggen: antingen ett frö (species satt) eller ett verktyg.

@export var id: StringName
@export var display_name: String
## Pris för verktyg. Frön använder artens seed_price.
@export var tool_price: int = 0
@export var species: BeanSpecies
## Verktygsvärden, används av striden i M7.
@export var damage: int = 0
@export var reach: float = 0.0


func is_seed() -> bool:
	return species != null


func price() -> int:
	return species.seed_price if is_seed() else tool_price
