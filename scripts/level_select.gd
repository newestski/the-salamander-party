class_name LevelSelect
extends Control

@onready var menu_animations: AnimationPlayer = $MenuAnimations
@onready var title_screen: TitleScreen = %TitleScreen


func _ready():
	pass


func open():
	menu_animations.play("menu_open")


func close():
	menu_animations.play("menu_close")
