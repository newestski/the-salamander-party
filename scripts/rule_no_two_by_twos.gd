class_name RuleNoTwoByTwos
extends Rule

var target_shape = [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(1,0)]

func get_rule_description():
	return "Districts may not contain a 2x2 square of connected cells"


func is_district_valid(map_data: LevelMapData, district_index: int):
	var district = map_data.get_district_of_index(district_index)
	for district_coord in district.included_coordinates:
		var total_coords_in_shape = 0
		for shape_coord in target_shape:
			var test_coord = district_coord + shape_coord
			if district.included_coordinates.has(test_coord):
				total_coords_in_shape += 1
		if total_coords_in_shape >= target_shape.size():
			return false
	return true
