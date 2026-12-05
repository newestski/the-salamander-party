class_name LevelVisualManager
extends Node2D


@export var camera_limit_margin: int = 100 # how many pixels past the edge of the level your camera can scroll

@onready var cell_layer: Node2D = $CellLayer
@onready var base_district_layer: TileMapLayer = $DistrictLayer
@onready var base_cell_display: CellDisplay = $CellDisplay
@onready var tile_set_refrence: TileMapLayer = $TileSetRefrence #STUPID WORKAROUND
@onready var level_data_manager: LevelDataManager = %LevelDataManager
@onready var camera_2d: Camera2D = $Camera2D
@onready var background_layer: TileMapLayer = $BackgroundLayer
@onready var background_scroll: Parallax2D = $BackgroundScroll

var district_layers: Array[TileMapLayer]
var cell_layers: Array[TileMapLayer]
var cell_data: Array[Cell]
var district_data: Array[District]

var party_list: Array[PartyResource]

func setup():
	create_new_tilemap_layers()
	refresh_cells()
	refresh_districts()
	create_background_layer()
	setup_camera()


func clear_tilemap_layers():
	for tilemap_layer in cell_layers:
		if tilemap_layer.is_in_group("duplicated_tilemap_layer"):
			tilemap_layer.queue_free()
		
	for tilemap_layer in district_layers:
		if tilemap_layer.is_in_group("duplicated_tilemap_layer"):
			tilemap_layer.queue_free()


func create_new_tilemap_layers():
	for party in party_list:
		var new_district_layer: TileMapLayer = base_district_layer.duplicate()
		new_district_layer.modulate = party.get_color()
		new_district_layer.clear()
		new_district_layer.add_to_group("duplicated_tilemap_layer")
		add_child(new_district_layer)
		district_layers.append(new_district_layer)


func create_background_layer():
	for cell in cell_data:
		var coord: Vector2i = cell.coordinates
		background_layer.set_cell(coord, 0, Vector2i(int((coord.x+coord.y+100) % 2), 0))


func refresh_cells():
	cell_layer.get_children().all(func():queue_free())
	for cell in cell_data:
		var cell_party = cell.party_vote
		if cell_party >= 0 and cell.population >= 0:
			if cell_party + 1 <= party_list.size():
				var cell_display: CellDisplay = base_cell_display.duplicate()
				cell_layer.add_child(cell_display)
				cell_display.visible = true
				cell_display.global_position = cell.coordinates * 16
				cell_display.cell = cell
				cell_display.update()
			else:
				printerr("Cell at "+str(cell.coordinates)+" has a party_vote that exceeds total number of defined parties")
		else:
			base_district_layer.set_cell(cell.coordinates, 0, Vector2i(0,3))


func refresh_districts():
	base_district_layer.clear()
	for layer in district_layers:
		layer.clear()
	var i = 0
	for district in district_data:
		level_data_manager.level_map_data.find_majority_party_in_district_of_index(i)
		for cell_coord in district.included_coordinates:
			var atlas_coords: Vector2i
			
			#changes outlines based on validity
			if district.valid:
				atlas_coords = find_tile_with_peering_bits(district.get_peering_bits(cell_coord),0)
			else:
				atlas_coords = find_tile_with_peering_bits(district.get_peering_bits(cell_coord),1)
			
			#changes color based on majority
			if district.current_majority_party == -1:
				base_district_layer.set_cell(cell_coord,0,atlas_coords)
			else:
				district_layers[district.current_majority_party].set_cell(cell_coord, 0, atlas_coords)
		i += 1


func find_tile_with_peering_bits(peering_bits: int, target_terrain: int) -> Vector2i:	
	#loops through every tile in the the tileset to find the tile that matches peering bits
	for cell_coord in tile_set_refrence.get_used_cells():
		var tile_data:TileData = tile_set_refrence.get_cell_tile_data(cell_coord)
		#generates bitfield from peering bits for the tile being compared to
		if tile_data.terrain == target_terrain:
			#compares tile bits to inputed bits, and returns if atlas co"text"ords of found tile if matching
			if get_tile_peering_bits(cell_coord) == peering_bits:
				return cell_coord
	#if no matching tile can be found, return deafult tile
	return Vector2i(2,0)


#returns a bitmap of a tiles peering bits
func get_tile_peering_bits(atlas_coordinates: Vector2i) -> int:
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
			tile_peering_bits = tile_peering_bits + 2**j
	return tile_peering_bits


func get_mapspace_coord_of_mouse() -> Vector2i:
	return base_district_layer.local_to_map(get_global_mouse_position())


func mapspace_to_worldspace(coord: Vector2i) -> Vector2:
	return base_district_layer.map_to_local(coord)


func worldspace_to_mapspace(pos: Vector2) -> Vector2i:
	return base_district_layer.map_to_local(pos)


func setup_camera():
	var cell_position_total: Vector2 = Vector2(0,0)
	var x_min: float
	var x_max: float
	var y_min: float
	var y_max: float
	for cell in level_data_manager.level_map_data.cell_data:
		var cell_position: Vector2 = mapspace_to_worldspace(cell.coordinates)
		cell_position_total += cell_position
		if cell_position.x < x_min:
			x_min = cell_position.x
		if cell_position.x > x_max:
			x_max = cell_position.x
		if cell_position.y < y_min:
			y_min = cell_position.y
		if cell_position.y > y_max:
			y_max = cell_position.y
	var cell_position_average = cell_position_total/level_data_manager.level_map_data.cell_data.size()
	#cneter camera
	camera_2d.position = cell_position_average
	#set camera limits
	camera_2d.limit_left = int(x_min) - camera_limit_margin
	camera_2d.limit_top = int(y_min) - camera_limit_margin
	camera_2d.limit_right = int(x_max) + camera_limit_margin
	camera_2d.limit_bottom = int(y_max) + camera_limit_margin
	camera_2d.scale = Vector2(x_min/16, y_max/16)
