class_name RulesList
extends Control

@onready var v_box_container: VBoxContainer = $PanelContainer/VBoxContainer
@onready var text_label: RulesListText = $PanelContainer/RulesListText
@onready var rule_manager: RuleManager =  %RuleManager

@export var rules: Array[Rule]

func _ready() -> void:
	pass


func set_rules_list(new_rules: Array[Rule]):
	rules = new_rules
	
	for child in v_box_container.get_children():
		if !child.is_in_group("save_on_clear"):
			child.queue_free()
	
	for rule in rules:
		var new_text_label = text_label.duplicate()
		new_text_label.text = rule.get_rule_description()
		print(rule_manager.is_rule_satisfied(rule))
		new_text_label.set_rule_complete_display(!rule_manager.is_rule_satisfied(rule))
		v_box_container.add_child(new_text_label)
		new_text_label.visible = true
