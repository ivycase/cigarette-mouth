extends Control

@export var upgrade_buttons: Array[UpgradeButton]
@export var target_controls: Array[Control]
@export var reveal_duration: float = 1.0

func _ready() -> void:
	for button in upgrade_buttons:
		button.reparent(self)
	
	Stock.update_stock.connect(_check_reveal_upgrade)
	_show_button(upgrade_buttons[0])
	
func _check_reveal_upgrade(type: Stock.Type, quantity: int) -> void:
	if type != Stock.Type.SPARKS:
		return
		
	var num_revealed: int = 0
	for button in upgrade_buttons:
		if button.upgrade.cost > quantity:
			continue
			
		button.reveal_label()
		if !button.visible:
			_show_button(button)
			num_revealed += 1
			
	if num_revealed <= 0:
		return	
			
	# also show the next one
	for button in upgrade_buttons:
		if !button.visible:
			_show_button(button)
			break
		
func _show_button(button: UpgradeButton) -> void:
	button.show()
	
	button.modulate.a = 0.0
	
	var index: int = upgrade_buttons.find(button)
	
	var tween: Tween = get_tree().create_tween().set_parallel()
	tween.tween_property(button, "global_position", target_controls[index].global_position, reveal_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "modulate", Color(button.modulate, 1.0), reveal_duration * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
