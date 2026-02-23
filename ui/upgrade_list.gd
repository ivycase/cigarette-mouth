extends Control

@export var button_parent: Control
@export var target_parent: Control
@export var reveal_duration: float = 1.0

var upgrade_buttons: Array[UpgradeButton]
var target_controls: Array[Control]

func _ready() -> void:
	for button in button_parent.get_children():
		if typeof(button) != typeof(UpgradeButton):
			continue
		if button.disabled:
			continue
			
		upgrade_buttons.append(button)
		
	for target in target_parent.get_children():
		if typeof(target) != typeof(Control):
			continue
		target_controls.append(target)
	
	for i in len(upgrade_buttons):
		upgrade_buttons[i].reparent(self)
		
		upgrade_buttons[i].buy_success.connect(_show_button_at.bind(i + 1))
	
	Stock.update_stock.connect(_check_reveal_upgrade)
	_show_button(upgrade_buttons[0])
	
func _check_reveal_upgrade(type: Stock.Type, quantity: int) -> void:
	if type != Stock.Type.SPARKS:
		return
		
	for button in upgrade_buttons:
		if button.upgrade.cost > quantity:
			continue
			
		#button.reveal_label()
		if !button.visible:
			_show_button(button)
			
func _show_button_at(index: int) -> void:
	if index >= len(upgrade_buttons):
		return
		
	_show_button(upgrade_buttons[index])
		
func _show_button(button: UpgradeButton) -> void:
	if button.visible:
		return
	
	button.show()
	
	button.modulate.a = 0.0
	
	var index: int = upgrade_buttons.find(button)
	
	var tween: Tween = get_tree().create_tween().set_parallel()
	tween.tween_property(button, "global_position", target_controls[index].global_position, reveal_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "modulate", Color(button.modulate, 1.0), reveal_duration * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
