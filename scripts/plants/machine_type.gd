class_name MachineType
extends Resource
## En sorts maskin som köps på datorn och ställs på rutnätet. Ligger i data/equipment/.
## Lägg nya sorter i BuildItems.MACHINES.

## Föremålets id i snabbfältet.
@export var id: StringName
@export var display_name: String
## Kort namn i snabbfältet.
@export var short_name: String
## Ordet i beställningar, t.ex. "2 sprinklers".
@export var noun: String
## Text i datorn.
@export var description: String
@export var price: int = 100
## Så många går det att köpa per klick.
@export var buy_amounts: Array[int] = [1]
## Maskinen på gården. Sökväg i stället för scen, så att maskinens skript kan läsa BuildItems utan cirkelberoende.
@export_file("*.tscn") var scene_path: String
## Bara modellen, för handen.
@export_file("*.tscn") var model_path: String
@export var held_scale: float = 0.5
## Antal rutor på bredden och djupet, sett framifrån.
@export var size: Vector2i = Vector2i.ONE
## Går inte att gå igenom: bönor landar inte där, och den kan inte ställas på spelaren.
@export var solid: bool = false
## Rutorna maskinen når, räknat från sin egen ruta. y är norr (-) och söder (+).
@export var reach: Array[Vector2i] = []
