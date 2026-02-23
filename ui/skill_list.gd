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
	var display_value: float = skill.upgrade.upgrade_addend
	
	if skill.do_percent_format:
		display_value = (1.0 - skill.upgrade.upgrade_factor) * 100.0
		
	desc_label.text = skill.desc_text % str(display_value)
	
func _show_skill(index: int) -> void:
	upgrade_bars[index].show()
	
	var tween: Tween = get_tree().create_tween().set_parallel()
	tween.tween_property(upgrade_bars[index], "global_position", target_controls[index].global_position, reveal_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(upgrade_bars[index], "rotation", 0, reveal_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
