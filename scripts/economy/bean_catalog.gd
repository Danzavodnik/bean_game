class_name BeanCatalog
extends RefCounted
## Alla bönsorter i spelet. Hittar sorten för ett föremål i snabbfältet.

## Grunden för blandning. Värd 0 BC.
const BORING: BeanSpecies = preload("res://data/beans/boring_bean_species.tres")
const JUMPING: BeanSpecies = preload("res://data/beans/jumping_bean_species.tres")
const CHILI: BeanSpecies = preload("res://data/beans/chili_bean_species.tres")
const NAVY: BeanSpecies = preload("res://data/beans/navy_bean_species.tres")
const COFFEE: BeanSpecies = preload("res://data/beans/coffee_bean_species.tres")
## Kombinationer: går bara att blanda fram.
const CANNELLINI: BeanSpecies = preload("res://data/beans/cannellini_bean_species.tres")
const DRAGON_TONGUE: BeanSpecies = preload("res://data/beans/dragon_tongue_bean_species.tres")
const PINTO: BeanSpecies = preload("res://data/beans/pinto_bean_species.tres")
const SCARLET_RUNNER: BeanSpecies = preload("res://data/beans/scarlet_runner_bean_species.tres")
const SOYBEAN: BeanSpecies = preload("res://data/beans/soybean_species.tres")
const BLACK: BeanSpecies = preload("res://data/beans/black_bean_species.tres")
const ALL: Array[BeanSpecies] = [BORING, JUMPING, NAVY, CHILI, COFFEE,
		CANNELLINI, DRAGON_TONGUE, PINTO, SCARLET_RUNNER, SOYBEAN, BLACK]


## Sorten för en böna i snabbfältet, eller null.
static func of_bean(item_id: StringName) -> BeanSpecies:
	for species: BeanSpecies in ALL:
		if species.is_bean(item_id):
			return species
	return null


## Sorten för en fröpåse i snabbfältet, eller null.
static func of_seeds(item_id: StringName) -> BeanSpecies:
	for species: BeanSpecies in ALL:
		if species.seed_id() == item_id:
			return species
	return null


## Sorten för ett material i snabbfältet, eller null.
static func of_powder(item_id: StringName) -> BeanSpecies:
	for species: BeanSpecies in ALL:
		if species.powder_id() == item_id:
			return species
	return null


## Kombinationen av två olika bönor, eller null om den inte finns än.
static func combo_of(a: BeanSpecies, b: BeanSpecies) -> BeanSpecies:
	for species: BeanSpecies in ALL:
		if a != b and species.parents.has(a) and species.parents.has(b):
			return species
	return null
