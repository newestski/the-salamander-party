class_name Rule
extends Resource

@export var visible: bool = true

#abstract functions to be used by inhereting classes
func get_rule_description() -> String:
	return "Rule description"


func is_district_valid(_map_data: LevelMapData, _district_index: int) -> bool:
	return true


func is_map_valid(_map_data: LevelMapData) -> bool:
	return true
