class_name Credits
extends Control

@onready var menu_animations: AnimationPlayer = $MarginContainer/MenuAnimations
@onready var back_button: Button = $MarginContainer/BackButton
@onready var title_screen: TitleScreen = %TitleScreen


func _ready() -> void:
	back_button.pressed.connect(_on_back)


func open():
	menu_animations.play("menu_open")


func close():
	menu_animations.play("menu_close")


func _on_back():
	title_screen.open()
	close()
