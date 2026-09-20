class_name RuleEqualDistrictSize
extends Rule

@export var target_district_size: int = 5


func get_rule_description():
	return "All districts must contain exactly "+str(target_district_size)+" cells."


func is_district_valid(map_data: LevelMapData, district_index: int):
	var district_data = map_data.get_district_of_index(district_index)
	if district_data.included_cells.size() == target_district_size:
		return true
	else:
		return false
