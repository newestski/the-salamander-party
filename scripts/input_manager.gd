class_name InputManager
extends Node

@onready var level_visual_manager: LevelVisualManager = %LevelVisualManager
@onready var rule_manager: RuleManager = %RuleManager
@onready var level_data_manager: LevelDataManager = %LevelDataManager
@onready var map_data = level_data_manager.level_map_data

var input_supresion = false
var last_district_clicked: int = -1
var last_coord_clicked: Vector2i
var index_offset: int = 0


func _process(_delta: float) -> void:
	if input_supresion:
		return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		update_last_coord_clicked()
		var current_district_clicked: int = map_data.get_district_index_at_coord(last_coord_clicked)
		if last_district_clicked == -1:
			last_district_clicked = current_district_clicked
		if (last_district_clicked != current_district_clicked or current_district_clicked == -1) and map_data.get_cell_at_coord(last_coord_clicked):
			SoundManager.play_draw_sound()
			print("PLACE")
			index_offset = map_data.add_cell_to_district(last_district_clicked, last_coord_clicked, true)
		else:
			index_offset = 0
		last_district_clicked += index_offset
		
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		update_last_coord_clicked()
		if map_data.get_district_index_at_coord(last_coord_clicked) != -1:
			SoundManager.play_erase_sound()
		level_data_manager.level_map_data.remove_cell_from_district(last_coord_clicked)
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
		pass


func _input(event) -> void:
	if event is InputEventMouseButton:
		update_last_coord_clicked()
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				update_last_coord_clicked()
				last_district_clicked = level_data_manager.level_map_data.get_district_index_at_coord(last_coord_clicked)
			else:
				last_district_clicked = -1


func update_last_coord_clicked():
	last_coord_clicked = level_visual_manager.get_mapspace_coord_of_mouse()
