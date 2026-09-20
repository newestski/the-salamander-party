class_name RuleManager
extends Node

@export var rules_list: Array[Rule]

@onready var level_visual_manager: LevelVisualManager = %LevelVisualManager
@onready var level_data_manager: LevelDataManager = %LevelDataManager
@onready var rules_list_display: RulesList = %RulesList


func _ready():
	pass


func is_district_valid(map_data: LevelMapData, district_index: int):
	for rule in rules_list:
		if rule.is_district_valid(map_data, district_index) == false:
			return false
	return true


func is_map_valid(map_data: LevelMapData):
	for rule in rules_list:
		if rule.is_map_valid(map_data) == false:
			return false
	return true


func is_rule_satisfied(rule: Rule) -> bool:
	var i = 0
	var map_data = level_data_manager.level_map_data
	
	#loops through every district
	for district in map_data.district_data:
		if rule.is_district_valid(map_data, i) == false:
			return false
		i += 1
	
	if rule.is_map_valid(map_data) == false:
		return false
	
	return true


func are_all_rules_satisfied():
	for rule in rules_list:
		if !is_rule_satisfied(rule):
			return false
	return true
