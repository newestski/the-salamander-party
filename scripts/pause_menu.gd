class_name PauseMenu
extends PanelContainer

@onready var animation_player: AnimationPlayer = $MenuAnimations
@onready var play_button: Button = $MarginContainer/VBoxContainer/PlayButton
@onready var menu_button: Button = $MarginContainer/VBoxContainer/MenuButton
@onready var level_button: Button = $MarginContainer/VBoxContainer/LevelButton

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	level_button.pressed.connect(_on_level_pressed)


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause"):
		open()


func _on_play_pressed():
	close()
	

func _on_menu_pressed():
	get_tree().paused = false
	TransistionHandler.load_main_menu("title_screen")


func _on_level_pressed():
	get_tree().paused = false
	TransistionHandler.load_main_menu("level_select")



func open():
	get_tree().paused = true
	animation_player.play("menu_open")


func close():
	get_tree().paused = false
	animation_player.play("menu_close")
