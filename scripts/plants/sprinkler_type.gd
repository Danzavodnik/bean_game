class_name SprinklerType
extends Resource
## En sorts vattenspridare: vilka rutor den når och hur bra den vattnar. Ligger i data/equipment/.
## Lägg nya sorter i BuildItems.SPRINKLERS.

## Föremålets id i snabbfältet.
@export var id: StringName
@export var display_name: String
## Text i datorn.
@export var description: String
@export var price: int = 100
## Rutorna den vattnar, räknat från sin egen ruta. y är norr (-) och söder (+).
@export var reach: Array[Vector2i] = []
## Börjar spruta när en planta har mindre vatten än så här (procent).
@export var start_below: float = 40.0
## Fyller på hit och inte mer. Under det gula fältet blir kvaliteten Normal.
@export var fill_to: float = 50.0
@export var water_per_second: float = 10.0
