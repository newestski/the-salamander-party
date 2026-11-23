class_name RuleTargetDistrictPopulation
extends Rule

@export var target_district_population: int = 5


func get_rule_description():
	return "All districts must have a population of exactly "+str(target_district_population)


func is_district_valid(map_data: LevelMapData, district_index: int):
	if map_data.find_population_of_district_of_index(district_index) == target_district_population:
		return true
	else:
		return false
