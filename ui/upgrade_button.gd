class_name UpgradeButton
extends Control

signal buy_failed
signal buy_success

@export var disabled: bool = false

@export var do_percent_format: bool = false

@export var upgrade: Upgrade

@export var buy_button: Button
@export var cost_label: RichTextLabel
@export var name_label: RichTextLabel
@export var desc_label: RichTextLabel

@export_category("Audio")
@export var click_sound: AudioStream

#var _true_name: String
var _true_desc: String

func _ready() -> void:
	hide()
	
	#_true_name = name_label.text
	_true_desc = desc_label.text
	
	#name_label.text = "[i]???"
	#desc_label.text = "[i]??????????"
	
	upgrade._init()
	_update_label(str(upgrade.cost))
	
func _process(_delta: float) -> void:
	if upgrade.cost <= Stock.get_quantity(Stock.Type.SPARKS) and upgrade.upgrade_level < upgrade.max_upgrade_level:
		buy_button.disabled = false
	else:
		buy_button.disabled = true

func _update_label(concatenate: String) -> void:
	cost_label.text = "🔥 %s" % concatenate
	
	#special case
	if !_true_desc.contains("%s"):
		desc_label.text = _true_desc
		return
	
	if do_percent_format:
		desc_label.text = _true_desc % str(roundi((2.0 - Attributes.get_product_value(upgrade.product_attribute_type)) * 100.0))
		
	else:
		desc_label.text = _true_desc % str(ceili(Attributes.get_sum_value(upgrade.sum_attribute_type)))
	
#func reveal_label() -> void:
	#name_label.text = _true_name
	#desc_label.text = _true_desc

func _on_button_pressed() -> void:
	if !upgrade.increment_upgrade_level():
		buy_failed.emit()
		return
		
	SoundManager.play_sound_with_pitch(click_sound, randf_range(0.9, 1.1))
	_update_label(str(upgrade.cost))

	if upgrade.upgrade_level >= upgrade.max_upgrade_level:
		_update_label("MAX 🔥")
		buy_button.disabled = true
		
	#print("buy success")
	buy_success.emit()
		
	
