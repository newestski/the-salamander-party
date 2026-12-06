class_name SettingsMenu
extends Control

@onready var menu_animations: AnimationPlayer = $TabContainer/MenuAnimations
@onready var back_button: Button = $MarginContainer/BackButton
@onready var title_screen: TitleScreen = %TitleScreen
@onready var full_screen_setting: CheckButton = $TabContainer/Graphics/VBoxContainer/FullScreenSetting
@onready var high_contrast_setting: CheckButton = $TabContainer/Graphics/VBoxContainer/HighContrastSetting
@onready var cell_wiggle_setting: CheckButton = $TabContainer/Graphics/VBoxContainer/CellWiggleSetting
@onready var sounds_setting: HSlider = $TabContainer/Audio/VBoxContainer/HBoxContainer/VBoxContainer2/SoundsSetting
@onready var music_setting: HSlider = $TabContainer/Audio/VBoxContainer/HBoxContainer/VBoxContainer2/MusicSetting

func _ready():
	back_button.button_down.connect(_on_back_pressed)
	
	sounds_setting.value = AudioServer.get_bus_volume_linear(1)
	sounds_setting.drag_ended.connect(_update_sound)
	
	music_setting.value = AudioServer.get_bus_volume_linear(2)
	music_setting.drag_ended.connect(_update_music)	
	
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		full_screen_setting.button_pressed = true
	else:
		full_screen_setting.button_pressed = false
	full_screen_setting.toggled.connect(_update_full_screen)
	
	high_contrast_setting.button_pressed = SettingsManager.high_contrast_mode
	high_contrast_setting.toggled.connect(_update_high_contrast)
	
	cell_wiggle_setting.button_pressed = SettingsManager.cell_wiggle
	cell_wiggle_setting.toggled.connect(_update_cell_wiggle)


func _update_sound(_value_changed):
	print(sounds_setting.value)
	AudioServer.set_bus_volume_linear(1, sounds_setting.value)


func _update_music(_value_changed):
	print(music_setting.value)
	AudioServer.set_bus_volume_linear(2, music_setting.value)


func _update_full_screen(toggled_on: bool):
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _update_high_contrast(toggled_on):
	SettingsManager.high_contrast_mode = toggled_on


func _update_cell_wiggle(toggled_on):
	SettingsManager.cell_wiggle = toggled_on


func _on_back_pressed():
	close()
	title_screen.open()


func open():
	menu_animations.play("menu_open")


func close():
	menu_animations.play("menu_close")
