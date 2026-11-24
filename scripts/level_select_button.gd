class_name LevelSelectButton
extends Button

@export_file_path() var level_path


func _ready() -> void:
	pressed.connect(_pressed)


func _pressed() -> void:
	TransistionHandler.load_level(level_path)
