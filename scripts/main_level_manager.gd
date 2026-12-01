class_name MainLevelManager
extends Node

@onready var rule_manager: RuleManager = %RuleManager
@onready var level_data_manager: LevelDataManager = %LevelDataManager
@onready var input_manager: InputManager = %InputManager
@onready var election_bar: ElectionBar = %ElectionBar
@onready var rules_list_display: RulesList = %RulesList
@onready var level_visual_manager: LevelVisualManager = %LevelVisualManager
@onready var win_menu: WinMenu = %WinMenu
@onready var dialogue_manager: DialogueManager = $LevelUI/DialogueManager

@export var packed_level: PackedLevel

signal level_win
signal level_setup


func _on_win():
	level_win.emit()
	win_menu.open()


func setup_level():
	#level data manager
	level_data_manager.assign_cell_data(packed_level.cell_data)
	level_data_manager.setup()
	
	#level rules manager
	rule_manager.rules_list = packed_level.level_rules
	
	#level visual manager
	level_visual_manager.party_list = packed_level.party_list
	level_visual_manager.cell_data = level_data_manager.level_map_data.cell_data
	level_visual_manager.setup()
	
	#election bar
	election_bar.parties = packed_level.party_list
	election_bar.fixed_unit_count = packed_level.expected_district_count
	election_bar.setup()
	
	#rules list
	rules_list_display.set_rules_list.call_deferred(rule_manager.rules_list)
	
	#dialogue
	if packed_level.starting_dialogue:
		dialogue_manager.display_dialogue(packed_level.starting_dialogue)
	
	#connect signals
	level_data_manager.districts_updated.connect(_on_districts_updated)
	
	level_setup.emit()

func _on_districts_updated(map_data: LevelMapData):
	do_rules_update()
	level_visual_manager.district_data = level_data_manager.level_map_data.district_data
	level_visual_manager.refresh_districts()
	election_bar.set_displayed_tally(map_data.get_vote_tally())
	if check_win_condition():
		_on_win()


func do_rules_update():
	var i = 0
	var level_map_data = level_data_manager.level_map_data
	for district in level_map_data.district_data:
		district.valid = rule_manager.is_district_valid(level_map_data, i)
		i += 1


func check_win_condition() -> bool:
	var level_map_data = level_data_manager.level_map_data
	if !level_map_data.get_overall_winning_party() == packed_level.target_party:
		return false
	if !level_map_data.are_all_cells_covered():
		return false
	if !rule_manager.are_all_rules_satisfied():
		return false
	return true
