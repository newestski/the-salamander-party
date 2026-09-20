class_name TitleScreen
extends Control

@onready var menu_animations: AnimationPlayer = $MenuAnimations
@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var level_select: Control = %LevelSelect


func _ready():
	open()
	play_button.button_down.connect(_on_play)
	quit_button.button_down.connect(_on_quit)


func _on_play():
	close()
	level_select.open()


func _on_quit():
	get_tree().quit()


func open():
	menu_animations.play("menu_open")


func close():
	menu_animations.play("menu_close")
