class_name LevelDataManager
extends Node
@onready var audio_manager: AudioManager = %AudioManager

signal districts_updated

var level_map_data: LevelMapData = LevelMapData.new()

func _ready() -> void:
	pass


func setup():
	level_map_data.districts_updated.connect(_on_districts_updated)


func assign_cell_data(cells: Array[Cell]):
	level_map_data.cell_data = cells


func _on_districts_updated():
	districts_updated.emit(level_map_data)
