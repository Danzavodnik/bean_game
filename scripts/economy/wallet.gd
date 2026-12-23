class_name Wallet
extends Node
## Spelarens pengar i Bönkronor (BK).

signal changed(money: int)

var money: int = 0


func add(amount: int) -> void:
	money += amount
	changed.emit(money)


## Drar pengarna om de räcker.
func spend(amount: int) -> bool:
	if amount > money:
		return false
	money -= amount
	changed.emit(money)
	return true
