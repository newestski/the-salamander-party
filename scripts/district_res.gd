class_name District
extends Resource

#Resource storing a list of vect2i coordinates plus some utilities for manupulating those coordinates.
#also stores some metadata like validity and current winning party

var included_coordinates: Array[Vector2i]
var current_majority_party: int
var valid: bool = false

var full_adjacency_vectors: Array[Vector2i] = [Vector2i(1,0),Vector2i(1,1),Vector2i(0,1),Vector2i(-1,1),Vector2i(-1,0),Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1)]
var edge_adjacency_vectors: Array[Vector2i] = [Vector2i(0,-1),Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0)]


#returns a array of arrays of coordinates, where each array is its own island of contigous cells.
#essentially gives the district broken into its contigous parts
func get_contigous_islands() -> Array:
	if included_coordinates.is_empty():
		return [[]]
	var unchecked_cells: Array[Vector2i] = included_coordinates.duplicate()
	var checked_cells: Array[Vector2i]
	var preparing_cells: Array[Vector2i]
	var active_cells: Array[Vector2i]
	var output: Array
	
	while !unchecked_cells.is_empty():
		preparing_cells.append(unchecked_cells[0])
		unchecked_cells.remove_at(0)
		var cells_added: int = 1
		while cells_added > 0:
			cells_added = 0
			active_cells = preparing_cells.duplicate()
			preparing_cells.clear()
			for cell in active_cells:
				for adjacent_cell in get_edge_adjacent_cells_coords(cell):
					if unchecked_cells.has(adjacent_cell):
						unchecked_cells.erase(adjacent_cell)
						preparing_cells.append(adjacent_cell)
						cells_added += 1
			checked_cells.append_array(active_cells)
			active_cells.clear()
			
		output.append(checked_cells.duplicate())
		checked_cells.clear()
	return output


func is_contigous() -> bool:
	if get_contigous_islands().size() == 1:
		return true
	else:
		return false


#generates an bitmap where each bit represents the presence of a cell adjacent to the provided cell (including corners)
#from LSB to MSB, counts from the right clockwise
func get_all_adjacent_cells_bitmap(cell: Vector2i) -> int:
	var adjacent: int = 0b00000000
	var i: int = 0
	for vector in full_adjacency_vectors:
		if included_coordinates.has(cell+vector):
			adjacent += 2**i 
		i += 1
	return adjacent


#generates an array of coords of all adjacent cells to the provided cell (including corners)
#counts from the right clockwise
func get_all_adjacent_cells_coords(cell: Vector2i) -> Array[Vector2i]:
	var adjacent: Array[Vector2i]
	for vector in full_adjacency_vectors:
		if included_coordinates.has(cell+vector):
			adjacent.append(cell+vector)
	return adjacent



#generates an bitmap where each bit represents the presence of a cell adjacent to the provided cell (only edges)
#from LSB to MSB, counts from the right clockwise
func get_edge_adjacent_cells_bitmap(cell: Vector2i) -> int:
	var adjacent: int = 0b0000
	var i: int = 0
	for vector in edge_adjacency_vectors:
		if included_coordinates.has(cell+vector):
			adjacent += 2**i 
		i += 1
	return adjacent


#generates an array of coords of all adjacent cells to the provided cell (exluding corners)
#counts from the right clockwise
func get_edge_adjacent_cells_coords(cell: Vector2i) -> Array[Vector2i]:
	var adjacent: Array[Vector2i]
	for vector in edge_adjacency_vectors:
		if included_coordinates.has(cell+vector):
			adjacent.append(cell+vector)
	return adjacent


#returns a bitfield matching the coorisponding peering bits of the tile for the purposes of picking the correct tile to display
#(essecntially just removes corners if both edges arent there to connect)
func get_peering_bits(cell: Vector2i) -> int:
	var adjacent = get_all_adjacent_cells_bitmap(cell)
	if adjacent & 0b01010000 != 0b01010000:
		adjacent = adjacent & 0b11011111
	if adjacent & 0b00010100 != 0b00010100:
		adjacent = adjacent & 0b11110111
	if adjacent & 0b00000101 != 0b00000101:
		adjacent = adjacent & 0b11111101
	if adjacent & 0b01000001 != 0b01000001:
		adjacent = adjacent & 0b01111111
	return adjacent
	
