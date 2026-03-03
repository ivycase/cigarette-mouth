extends Control

@export var desc_label: RichTextLabel
@export var upgrade_bars: Array[UpgradeBar]
@export var target_controls: Array[Control]
@export var reveal_duration: float = 1.0

func _ready() -> void:
	for bar in upgrade_bars:
		bar.reparent(self)
		bar.rotation_degrees -= 30
		bar.selected.connect(set_desc.bind(bar))
		bar.upgraded.connect(set_desc.bind(bar))
	
	Attributes.unlock_skill.connect(_show_skill)
	
func set_desc(skill: UpgradeBar) -> void:
	# special case
	if skill.upgrade.sum_attribute_type == Attributes.Sum.WASTED_WORTH:
		desc_label.text = skill.desc_text % Attributes.get_sum_value(Attributes.Sum.WASTED_WORTH)
	
	elif skill.do_percent_format:
		desc_label.text = skill.desc_text % roundi((2.0 - Attributes.get_product_value(skill.upgrade.product_attribute_type)) * 100.0)
		
	else:
		desc_label.text = skill.desc_text % ceili(Attributes.get_sum_value(skill.upgrade.sum_attribute_type))
	
func _show_skill(index: int) -> void:
	upgrade_bars[index].show()
	
	var tween: Tween = get_tree().create_tween().set_parallel()
	tween.tween_property(upgrade_bars[index], "global_position", target_controls[index].global_position, reveal_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(upgrade_bars[index], "rotation", 0, reveal_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
