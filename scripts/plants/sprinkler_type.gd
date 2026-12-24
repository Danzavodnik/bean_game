class_name SprinklerType
extends MachineType
## En sorts vattenspridare: hur bra den vattnar rutorna den når.

## Börjar spruta när en planta har mindre vatten än så här (procent).
@export var start_below: float = 40.0
## Fyller på hit och inte mer. Under det gula fältet blir kvaliteten Normal.
@export var fill_to: float = 50.0
@export var water_per_second: float = 10.0
