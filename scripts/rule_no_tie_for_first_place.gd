class_name RuleNoTieForFirstPlace
extends Rule


func get_rule_description():
	return "Districts may not have a tie for first place"


func is_district_valid(map_data: LevelMapData, district_index: int):
	map_data.districts_updated
	if map_data.get_district_of_index(district_index).current_majority_party == -1:
		return false
	else:
		return true
