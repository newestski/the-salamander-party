class_name PackedLevel
extends Resource

@export var party_list: Array[PartyResource] #list of available parties for this level
@export var target_party: int #the party out of the list that has to win for the win condition to be met
@export var expected_district_count: int #expected number of districts required to win (will affect election bar)
@export var level_rules: Array[Rule] #list of level rules
@export var cell_data: Array[Cell]
@export var starting_dialogue: DialogueFlow
@export_file_path() var next_level_path: String
@export var force_next_level: bool
