class_name WinMenu
extends PanelContainer

@onready var animation_player: AnimationPlayer = $MenuAnimations
@onready var continue_button: Button = $MarginContainer/VBoxContainer/ContinueButton


func _ready() -> void:
	continue_button.pressed.connect(_on_continue_pressed)


func _on_continue_pressed():
	TransistionHandler.load_main_menu("level_select")


func open():
	animation_player.play("menu_open")


func close():
	animation_player.play("menu_close")
