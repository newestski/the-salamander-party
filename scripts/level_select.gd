class_name LevelSelect
extends Control

@onready var menu_animations: AnimationPlayer = $MenuAnimations
@onready var title_screen: TitleScreen = %TitleScreen
@onready var back_button: Button = $VBoxContainer/HBoxContainer/BackButton


func _ready():
	back_button.button_down.connect(_on_back_pressed)

func _on_back_pressed():
	title_screen.open()
	close()

func open():
	menu_animations.play("menu_open")


func close():
	menu_animations.play("menu_close")
