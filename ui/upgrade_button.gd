class_name UpgradeButton
extends Control

signal buy_failed
signal buy_success

@export var upgrade: Upgrade

@export var buy_button: Button
@export var cost_label: RichTextLabel

func _ready() -> void:
	upgrade._init()
	_update_label(str(upgrade.cost))

func _update_label(concatenate: String) -> void:
	cost_label.text = "🔥 %s" % concatenate

func _on_button_pressed() -> void:
	if !upgrade.increment_upgrade_level():
		buy_failed.emit()
		return
		
	_update_label(str(upgrade.cost))

	if upgrade.upgrade_level >= upgrade.max_upgrade_level:
		_update_label("MAX 🔥")
		buy_button.disabled = true
		
	print("buy success")
	buy_success.emit()
		
	
