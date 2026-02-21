extends Node

enum CurrencyType {SPARKS}

var quantities: Dictionary[CurrencyType, int]

func add_currency(type: CurrencyType, amount: int) -> void:
	if amount < 0:
		push_error("[Currency] Add amount must be positive")
	
	quantities[type] += amount
	
func try_spend_currency(type: CurrencyType, amount: int) -> bool:
	if quantities[type] < amount:
		return false
		
	quantities[type] -= amount
	return true

func get_currency_amount(type: CurrencyType) -> int:
	print("{0}: {1}".format([type, quantities[type]]))
	return quantities[type]
