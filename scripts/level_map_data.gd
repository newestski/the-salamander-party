class_name LevelMapData
extends Resource

var district_data: Array[District]
@export var cell_data: Array[Cell]

signal districts_updated


#called after every change to districts
func _on_districts_updated():
	districts_updated.emit()


#returns dictionary of {party index, vote count}
func get_vote_tally() -> Dictionary[int, int]:
	var vote_tally: Dictionary[int, int]
	for district in district_data:
		if district.valid:
			var new_vote_count = vote_tally.get_or_add(district.current_majority_party, 0) + 1
			vote_tally.set(district.current_majority_party, new_vote_count)
	vote_tally.sort()
	return vote_tally


func get_overall_winning_party():
	return first_past_the_post(get_vote_tally())


func are_all_cells_covered():
	var total_cells_covered: int = 0
	for district in district_data:
		total_cells_covered += district.included_cells.size()
	if total_cells_covered >= cell_data.size():
		return true
	else:
		return false


#adds a cell to the district of the spesfied index. if index is -1, then it puts the cell in a new district
func add_cell_to_district(district_index: int, cell_coord: Vector2i):
	#checks to see no district already contains this cell
	if !district_data.is_empty():
		for district in district_data:
			if district.included_cells.has(cell_coord):
				return
	#checks to see cell is at this position
	if !get_cell_at_coord(cell_coord):
		return
	
	if district_index >= 0: #adds to correct district
		district_data[district_index].included_cells.append(cell_coord)
	else: 
		var new_district = District.new()
		new_district.included_cells.append(cell_coord)
		district_data.append(new_district)
	if !district_data[district_index].is_contigous():
		break_district_into_contigous_islands(district_data[district_index])
	_on_districts_updated()


#returns the index of the district at a spesific coordinate, or -1 if there is none
func get_district_index_at_coord(coord: Vector2i) -> int:
	var i = 0
	for district in district_data:
		for cell in district.included_cells:
			if coord == cell:
				return i
		i += 1
	return -1


#returns the data of the district with the spesified index.
func get_district_of_index(index: int) -> District:
	return district_data[index]


#returns the district at a spesific coordinate, or null if there is none
func get_district_at_coord(coord: Vector2i) -> District:
	for district in district_data:
		for cell in district.included_cells:
			if coord == cell:
				return district
	return null


func break_district_into_contigous_islands(district: District):
	for island in district.get_contigous_islands():
		var new_district = District.new()
		for coord in island:
			new_district.included_cells.append(coord)
		district_data.append(new_district)
	district_data.erase(district)
	_on_districts_updated()


#removes cell at coordinates from any district it may be in.
func remove_cell_from_district(cell_coord):
	for district in district_data:
		for cell in district.included_cells:
			if cell_coord == cell:
				district.included_cells.erase(cell)
				if district.included_cells.is_empty():
					district_data.erase(district)
				if !district.is_contigous():
					break_district_into_contigous_islands(district)
				_on_districts_updated()
				return


# finds and sets the current majority vote for the party, returns -1 for a tie
func find_majority_party_in_district_of_index(district_index: int) -> int:
	#tallies votes
	var vote_tally: Dictionary[int, int]
	for coord in district_data[district_index].included_cells:
		var cell = get_cell_at_coord(coord)
		if cell:
			var cell_vote = cell.party_vote
			var new_vote_count = vote_tally.get_or_add(cell_vote, 0) + 1
			vote_tally.set(cell_vote, new_vote_count)
	var winner = first_past_the_post(vote_tally)
	district_data[district_index].current_majority_party = winner
	return winner


#finds witch element of the dictionary has the highest value, or returns -1 if there is none
func first_past_the_post(vote_tally: Dictionary[int, int]):
	var current_best: int = -1
	var current_best_key: int = -1
	var tied: bool = false
	for key in vote_tally.keys():
		if vote_tally[key] > current_best:
			tied = false
			current_best = vote_tally[key]
			current_best_key = key
		elif vote_tally[key] == current_best:
			tied = true
	if tied:
		current_best_key = -1
	return current_best_key

#adds a new cell to the map
func add_cell(coords, vote):
	var new_cell = Cell.new()
	new_cell.coordinates = coords
	new_cell.party_vote = vote
	cell_data.append(new_cell)


#gets the cell at the spesified coordinate, (returns null if none)
func get_cell_at_coord(coord) -> Cell:
	for cell in cell_data:
		if cell.coordinates == coord:
			return cell
	return null
