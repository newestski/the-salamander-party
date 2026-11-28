class_name PauseMenu
extends PanelContainer

@onready var animation_player: AnimationPlayer = $MenuAnimations
@onready var play_button: Button = $MarginContainer/VBoxContainer/PlayButton
@onready var menu_button: Button = $MarginContainer/VBoxContainer/MenuButton
@onready var level_button: Button = $MarginContainer/VBoxContainer/LevelButton
@onready var menu_fade: FadeTransition = %MenuFade

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	level_button.pressed.connect(_on_level_pressed)


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause"):
		if get_tree().paused:
			close()
		else:
			open()


func _on_play_pressed():
	get_tree().paused = false
	close()


func _on_menu_pressed():
	get_tree().paused = false
	TransistionHandler.load_main_menu("title_screen")


func _on_level_pressed():
	get_tree().paused = false
	TransistionHandler.load_main_menu("level_select")


func open():
	get_tree().paused = true
	menu_fade.half_fade_out()
	animation_player.play("menu_open")
	menu_fade.half_fade_out()


func close():
	get_tree().paused = false
	menu_fade.half_fade_in()
	animation_player.play("menu_close")
	menu_fade.half_fade_in()
