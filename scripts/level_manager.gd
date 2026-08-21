class_name LevelManager
extends Node2D

@onready var base_cell_layer: TileMapLayer = $CellLayer
@onready var base_district_layer: TileMapLayer = $DistrictLayer
@onready var tile_set_refrence: TileMapLayer = $TileSetRefrence #STUPID WORKAROUND
@onready var tile_set: TileSet = base_cell_layer.tile_set

var district_layers: Array[TileMapLayer]
var cell_layers: Array[TileMapLayer]
var level_map_data: LevelMapData = LevelMapData.new()
 
var last_district_clicked: int = -1

@export var level_data:LevelResource


func _ready() -> void:
	level_map_data.districts_updated.connect(refresh_districts)
	setup_level()
	print(get_tile_peering_bitmap(Vector2i(12,1)))


func _process(_delta: float) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var coord_clicked = base_cell_layer.local_to_map(get_global_mouse_position())
		level_map_data.add_cell_to_district(last_district_clicked, coord_clicked)
		if last_district_clicked == -1:
			last_district_clicked = level_map_data.get_district_index_at_coord(base_cell_layer.local_to_map(get_global_mouse_position()))
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		var coord_clicked = base_cell_layer.local_to_map(get_global_mouse_position())
		level_map_data.remove_cell_from_district(coord_clicked)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
		var coord_clicked = base_cell_layer.local_to_map(get_global_mouse_position())
		print(level_map_data.get_district_at_coord(coord_clicked).get_all_adjacent_cells_bitmap(coord_clicked))
		print(level_map_data.get_district_at_coord(coord_clicked).get_peering_bits(coord_clicked))


func _input(event) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				last_district_clicked = level_map_data.get_district_index_at_coord(base_cell_layer.local_to_map(get_global_mouse_position()))
			else:
				last_district_clicked = -1

func setup_level():
	create_new_tilemap_layers()
	refresh_cells()
	refresh_districts()


func create_new_tilemap_layers():
	for party in level_data.parties:
		var new_district_layer: TileMapLayer = base_district_layer.duplicate()
		new_district_layer.modulate = party.color
		new_district_layer.clear()
		add_child(new_district_layer)
		district_layers.append(new_district_layer)
		var new_cell_layer: TileMapLayer = base_cell_layer.duplicate()
		new_cell_layer.modulate = party.color
		new_cell_layer.clear()
		add_child(new_cell_layer)
		cell_layers.append(new_cell_layer)


func refresh_cells():
	for cell_coord in base_cell_layer.get_used_cells():
		var cell_party = base_cell_layer.get_cell_tile_data(cell_coord).get_custom_data("Party")
		if cell_party >= 0:
			cell_layers[cell_party].set_cell(cell_coord, 0, Vector2i(2,0))
		level_map_data.add_cell(cell_coord, cell_party)


func refresh_districts():
	base_district_layer.clear()
	for layer in district_layers:
		layer.clear()
	var i = 0
	for district in level_map_data.district_data:
		level_map_data.find_majority_party_in_district_of_index(i)
		for cell_coord in district.included_cells:
			var atlas_coords = find_tile_with_peering_bits(district.get_peering_bits(cell_coord),1)
			if district.current_majority_party == -1:
				base_district_layer.set_cell(cell_coord,0,atlas_coords)
			else:
				district_layers[district.current_majority_party].set_cell(cell_coord,0,atlas_coords)
		i += 1


func find_tile_with_peering_bits(peering_bits: int, target_terrain: int) -> Vector2i:	
	#loops through every tile in the the tileset to find the tile that matches peering bits
	for cell_coord in tile_set_refrence.get_used_cells():
		var tile_data:TileData = tile_set_refrence.get_cell_tile_data(cell_coord)
		#generates bitfield from peering bits for the tile being compared to
		if tile_data.terrain == target_terrain:
			#compares tile bits to inputed bits, and returns if atlas coords of found tile if matching
			if get_tile_peering_bitmap(cell_coord) == peering_bits:
				return cell_coord
	#if no matching tile can be found, return deafult tile
	return Vector2i(2,0)


func get_tile_peering_bitmap(atlas_coordinates: Vector2i) -> int:
	var tile_data:TileData = tile_set_refrence.get_cell_tile_data(atlas_coordinates)
	var valid_directions = [
		TileSet.CELL_NEIGHBOR_RIGHT_SIDE, 
		TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER, 
		TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, 
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER, 
		TileSet.CELL_NEIGHBOR_LEFT_SIDE, 
		TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER, 
		TileSet.CELL_NEIGHBOR_TOP_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER
	]
	var tile_peering_bits: int
	
	for j in range(8):
		if tile_data.get_terrain_peering_bit(valid_directions[j]) != -1:
			print(valid_directions[j])
			tile_peering_bits = tile_peering_bits + 2**j
	return tile_peering_bits
