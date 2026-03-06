extends Node

enum CurrencyType {SPARKS}

var quantities: Dictionary[CurrencyType, int]

func add_currency(type: CurrencyType, amount: int) -> void:
	if amount < 0:
		push_error("[Currency] Add amount must be positive")
	
	if !(type in quantities.keys()):
		quantities[type] = 0
	
	quantities[type] += amount
	
func try_spend_currency(type: CurrencyType, amount: int) -> bool:
	if quantities[type] < amount:
		return false
		
	if !(type in quantities.keys()):
		quantities[type] = 0
		
	quantities[type] -= amount
	return true

func get_currency_amount(type: CurrencyType) -> int:
	#print("{0}: {1}".format([CurrencyType.keys()[type], quantities[type]]))
	return quantities[type]
