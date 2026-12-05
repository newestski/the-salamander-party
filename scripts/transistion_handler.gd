extends Node

var main: Node
var level_manager: MainLevelManager

var level_manager_path: String = "res://scenes/main_level_manager.tscn"
var main_menu_path: String = "res://scenes/main_menu.tscn"
var fade_transition: FadeTransition 

func _ready() -> void:
	main = get_tree().get_root().get_node("/root/Main")
	fade_transition = get_tree().get_nodes_in_group("fade_transition").get(0)
	await main.ready
	
	#initally load main menu
	var packed_main_menu: PackedScene = load(main_menu_path)
	var main_menu: MainMenu = packed_main_menu.instantiate()
	main.add_child(main_menu)
	main_menu.title_screen.open()


func unload():
	fade_transition.fade_out()
	await fade_transition.animation_finished
	
	for child in main.get_children():
		if !child.is_in_group("save_on_transition"):
			child.queue_free()


func load_main_menu(menu_section: String):
	await unload()
	
	fade_transition.fade_in()
	
	var packed_main_menu: PackedScene = load(main_menu_path)
	var main_menu: MainMenu = packed_main_menu.instantiate()
	main.add_child(main_menu)
	
	if menu_section == "level_select":
		main_menu.level_select.open()
	elif menu_section == "title_screen":
		main_menu.title_screen.open()
	elif menu_section == "settings_menu":
		main_menu.settings_menu.open()
	else:
		printerr("Transition to main menu failed. I don't know what the fuck a '"+str(menu_section)+"' but that's not a part of the main menu. Fuck you for even asking for it.")


func load_level(level_path: String):
	await unload()
	
	fade_transition.fade_in()
	
	#loads main level manager
	var packed_level_manager: PackedScene = load(level_manager_path)
	level_manager = packed_level_manager.instantiate()
	main.add_child(level_manager)
	
	#loads level data
	var packed_level: PackedLevel = ResourceLoader.load(level_path)
	level_manager.packed_level = packed_level
	level_manager.setup_level()
	
	get_tree().paused = false
