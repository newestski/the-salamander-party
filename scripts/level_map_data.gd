class_name LevelMapData
extends Resource

#the datatype for storing the layout of the active level, including all cells and districts

var district_data: Array[District]
var cell_data: Array[Cell]

signal districts_updated
signal district_completly_erased
signal district_cell_drawn

#called after every change to districts
func _on_districts_updated():
	update_district_metadata()
	districts_updated.emit()


func update_district_metadata():
	for i in range(district_data.size()):
		find_majority_party_in_district_of_index(i)

func find_edges():
	var leftest_coord: int
	var rightest_coord: int
	var highest_coord: int
	var lowest_coord: int
	for cell in cell_data:
		var coord: Vector2i = cell.coordinates
		if coord.x < leftest_coord:
			leftest_coord = coord.x
		if coord.x > rightest_coord:
			rightest_coord = coord.x
		if coord.y < highest_coord:
			highest_coord = coord.y
		if coord.y > lowest_coord:
			lowest_coord = coord.y
	var output = {
		"left": leftest_coord, 
		"top": highest_coord, 
		"right": rightest_coord, 
		"bottom": lowest_coord
		}
	return output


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
		total_cells_covered += district.included_coordinates.size()
	if total_cells_covered >= cell_data.size():
		return true
	else:
		return false


#adds a cell to the district of the spesfied index. if index is -1, then it puts the cell in a new district. if paint over is true new cells will overide cells in other distircts
func add_cell_to_district(district_index: int, cell_coord: Vector2i, paint_over: bool = true):
	var offset_index: int = 0
	
	#checks to see if district already contains this cell
	if !district_data.is_empty():
		var clicked_district_index: int = get_district_index_at_coord(cell_coord) 
		if clicked_district_index != district_index or clicked_district_index == -1:
			if paint_over == true:
				#removes cell and accounts for indecies shifting when a distirict is deleted (janky ik)
				var district_data_starting_size: int = district_data.size()
				print(clicked_district_index)
				remove_cell_from_district(cell_coord)
				if district_data.size() != district_data_starting_size and district_index > clicked_district_index:
					offset_index = -1
			else: #does nothing if not paint over
				return 0
		else:
			return 0
	
	#checks to see cell is at this position
	if !get_cell_at_coord(cell_coord):
		return 0
	else:
		district_cell_drawn.emit()
	
	
	if district_index >= 0: #adds to correct district
		district_data[district_index + offset_index].included_coordinates.append(cell_coord)
	else: 
		var new_district = District.new()
		new_district.included_coordinates.append(cell_coord)
		district_data.append(new_district)
	if !district_data[district_index+offset_index].is_contigous():
		break_district_into_contigous_islands(district_data[district_index+offset_index])
	_on_districts_updated()
	return offset_index


#returns the index of the district at a spesific coordinate, or -1 if there is none
func get_district_index_at_coord(coord: Vector2i) -> int:
	var i = 0
	for district in district_data:
		for district_coord in district.included_coordinates:
			if coord == district_coord:
				return i
		i += 1
	return -1


#returns the data of the district with the spesified index.
func get_district_of_index(index: int) -> District:
	return district_data[index]


#returns the district at a spesific coordinate, or null if there is none
func get_district_at_coord(coord: Vector2i) -> District:
	for district in district_data:
		for cell in district.included_coordinates:
			if coord == cell:
				return district
	return null


#returns an array of cells that fall within the district of the spesified index
func get_cells_in_district_of_index(district_index) -> Array[Cell]:
	var district: District = get_district_of_index(district_index)
	var included_cells: Array[Cell]
	for cell in cell_data:
		for district_coordinates: Vector2i in district.included_coordinates:
			if cell.coordinates == district_coordinates:
				included_cells.append(cell)
	return included_cells

#does what the name says idk
func break_district_into_contigous_islands(district: District):
	for island in district.get_contigous_islands():
		var new_district = District.new()
		for coord in island:
			new_district.included_coordinates.append(coord)
		district_data.append(new_district)
	district_data.erase(district)
	_on_districts_updated()


#removes cell at coordinates from any district it may be in.
func remove_cell_from_district(cell_coord):
	if get_district_index_at_coord(cell_coord) == -1:
		return
	for district in district_data:
		for cell in district.included_coordinates:
			if cell_coord == cell:
				district.included_coordinates.erase(cell)
				if district.included_coordinates.is_empty():
					district_data.erase(district)
					district_completly_erased.emit()
				if !district.is_contigous():
					break_district_into_contigous_islands(district)
				_on_districts_updated()
				return


# finds and sets the current majority vote for the party, returns -1 for a tie
func find_majority_party_in_district_of_index(district_index: int) -> int:
	#tallies votes
	var vote_tally: Dictionary[int, int]
	for coord in district_data[district_index].included_coordinates:
		var cell = get_cell_at_coord(coord)
		if cell:
			var cell_vote = cell.party_vote
			var new_vote_count = vote_tally.get_or_add(cell_vote, 0) + cell.population
			vote_tally.set(cell_vote, new_vote_count)
	var winner = first_past_the_post(vote_tally)
	district_data[district_index].current_majority_party = winner
	return winner


func find_population_of_district_of_index(district_index: int) -> int:
	var district_cells: Array[Cell] = get_cells_in_district_of_index(district_index)
	var population_tally: int = 0
	for cell in district_cells:
		population_tally += cell.population
	return population_tally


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
