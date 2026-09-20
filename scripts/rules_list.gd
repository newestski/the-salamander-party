class_name RulesList
extends Control

@onready var v_box_container: VBoxContainer = $VBoxContainer
@onready var text_label: RichTextLabel = $RulesListText

@export var rules: Array[Rule]

func _ready() -> void:
	set_rules_list([RuleEqualDistrictSize.new()])


func set_rules_list(new_rules: Array[Rule]):
	rules = new_rules
	
	for child in v_box_container.get_children():
		if !child.is_in_group("save_on_clear"):
			child.queue_free()
	
	for rule in rules:
		var new_text_label = text_label.duplicate()
		new_text_label.text = rule.get_rule_description()
		v_box_container.add_child(new_text_label)
		new_text_label.visible = true
