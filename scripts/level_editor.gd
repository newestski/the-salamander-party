@tool
extends Node

@onready var party_vote_layer: TileMapLayer = $PartyVoteLayer
@onready var cell_type_layer: TileMapLayer = $CellTypeLayer

@export var packed_level: PackedLevel
@export_tool_button("Update Editor Data", "Callable") var update_cell_data_action = update_cell_data
@export_tool_button("Update Editor Display", "Callable") var update_map_data_action = update_map_data


func update_cell_data():
	packed_level.cell_data.clear()
	for coords in party_vote_layer.get_used_cells():c
		var new_cell = Cell.new()
		new_cell.coordinates = coords
		new_cell.party_vote = party_vote_layer.get_cell_atlas_coords(coords).x
		new_cell.population = cell_type_layer.get_cell_tile_data(coords).get_custom_data("population")
		packed_level.cell_data.append(new_cell)
		notify_property_list_changed()


func update_map_data():
	cell_type_layer.clear()
	party_vote_layer.clear()
	for cell in packed_level.cell_data:
		cell_type_layer.set_cell(cell.coordinates, 0, Vector2i(cell.population - 1, 0))
		party_vote_layer.set_cell(cell.coordinates, 0, Vector2i(cell.party_vote, 0))
