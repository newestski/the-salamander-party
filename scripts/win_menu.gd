class_name WinMenu
extends PanelContainer

@onready var main_level_manager: MainLevelManager
@onready var animation_player: AnimationPlayer = $MenuAnimations
@onready var continue_button: Button = $MarginContainer/VBoxContainer/ContinueButton
@onready var menu_fade: FadeTransition = %MenuFade
@onready var level_select_button: Button = $MarginContainer/VBoxContainer/LevelSelectButton


func _ready() -> void: 
	main_level_manager = get_parent().get_parent().get_parent().get_parent()
	await main_level_manager.level_setup
	print(main_level_manager.packed_level.next_level_path)
	continue_button.pressed.connect(_on_continue_pressed)
	level_select_button.pressed.connect(_on_level_select_pressed)
	if !main_level_manager.packed_level.next_level_path.is_absolute_path():
		continue_button.visible = false
	if main_level_manager.packed_level.force_next_level:
		level_select_button.visible = false


func _on_continue_pressed():
	TransistionHandler.load_level(main_level_manager.packed_level.next_level_path)
	get_tree().paused = false


func _on_level_select_pressed():
	TransistionHandler.load_main_menu("level_select")
	get_tree().paused = false


func open():
	menu_fade.half_fade_out()
	get_tree().paused = true
	animation_player.play("menu_open")


func close():
	menu_fade.half_fade_in()
	get_tree().paused = false
	animation_player.play("menu_close")
