class_name WinMenu
extends PanelContainer

@onready var animation_player: AnimationPlayer = $MenuAnimations
@onready var continue_button: Button = $MarginContainer/VBoxContainer/ContinueButton
@onready var menu_fade: FadeTransition = %MenuFade


func _ready() -> void:
	continue_button.pressed.connect(_on_continue_pressed)


func _on_continue_pressed():
	get_tree().paused = false
	TransistionHandler.load_main_menu("level_select")


func open():
	menu_fade.half_fade_out()
	get_tree().paused = true
	animation_player.play("menu_open")


func close():
	menu_fade.half_fade_in()
	get_tree().paused = false
	animation_player.play("menu_close")
