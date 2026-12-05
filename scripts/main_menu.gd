class_name MainMenu
extends Control

@onready var level_select: LevelSelect = %LevelSelect
@onready var title_screen: TitleScreen = %TitleScreen
@onready var settings_menu: Control = $MarginContainer/SettingsMenu


func _ready() -> void:
	$MarginContainer.visible = true
