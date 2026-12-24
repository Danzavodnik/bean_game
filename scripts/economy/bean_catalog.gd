class_name BeanCatalog
extends RefCounted
## Alla bönsorter i spelet. Hittar sorten för ett föremål i snabbfältet.

const JUMPING: BeanSpecies = preload("res://data/beans/jumping_bean_species.tres")
const CHILI: BeanSpecies = preload("res://data/beans/chili_bean_species.tres")
const NAVY: BeanSpecies = preload("res://data/beans/navy_bean_species.tres")
const COFFEE: BeanSpecies = preload("res://data/beans/coffee_bean_species.tres")
const ALL: Array[BeanSpecies] = [JUMPING, NAVY, CHILI, COFFEE]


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
