@tool
extends EditorPlugin

var editor_inspector: EditorInspector

var dock_ui: Control
var dock: EditorDock
var graph_node_plain_packed: PackedScene
var graph_node_talk_sprite_packed: PackedScene
var graph_node_choicer_packed: PackedScene
var graph_edit: GraphEdit
var save_as_dialogue: FileDialog
var load_dialogue: FileDialog

var dialogue_flow_edit: DialogueFlow

var node_dictionary: Dictionary[GraphNode, TextBoxBase]

func _enable_plugin() -> void:
	# Add autoloads here.
	pass

func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	dock_ui = preload("res://addons/dialogue_editor/dialogue_editor.tscn").instantiate()
	
	dock = EditorDock.new()
	dock.add_child(dock_ui)
	dock.title = "Dialogue Editor"
	dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM
	add_dock(dock)
	
	graph_edit = dock_ui.get_node("VBoxContainer/GraphEdit")
	graph_edit.connection_request.connect(connect_nodes)
	graph_edit.disconnection_request.connect(disconnect_nodes)
	graph_edit.node_selected.connect(node_selected)
	graph_edit.node_deselected.connect(node_deselected)
	
	save_as_dialogue = dock_ui.get_node("SaveAsDialogue")
	save_as_dialogue.file_selected.connect(save_as_file)
	load_dialogue = dock_ui.get_node("LoadDialogue")
	load_dialogue.file_selected.connect(load_file)
	
	graph_node_plain_packed = preload("res://addons/dialogue_editor/graph_node_plain.tscn")
	graph_node_talk_sprite_packed = preload("res://addons/dialogue_editor/graph_node_talk_sprite.tscn")
	graph_node_choicer_packed = preload("res://addons/dialogue_editor/graph_node_choicer.tscn")
	
	var add_node_plain_button: Button = dock_ui.get_node("VBoxContainer/HBoxContainer/AddNodePlainButton")
	var add_node_talk_sprite_button: Button = dock_ui.get_node("VBoxContainer/HBoxContainer/AddNodeTalkSpriteButton")
	var add_node_choicer_button: Button = dock_ui.get_node("VBoxContainer/HBoxContainer/AddNodeChoicerButton")
	var save_button: Button = dock_ui.get_node("VBoxContainer/HBoxContainer/SaveButton")
	var load_button: Button = dock_ui.get_node("VBoxContainer/HBoxContainer/LoadButton")
	var new_button: Button = dock_ui.get_node("VBoxContainer/HBoxContainer/NewButton")
	var refresh_button: Button = dock_ui.get_node("VBoxContainer/HBoxContainer/RefreshButton")
	
	add_node_plain_button.pressed.connect(add_node_plain)
	add_node_talk_sprite_button.pressed.connect(add_node_talk_sprite)
	add_node_choicer_button.pressed.connect(add_node_choicer)
	save_button.pressed.connect(open_save_as_menu)
	load_button.pressed.connect(open_load_menu)
	new_button.pressed.connect(generate_new_file)
	refresh_button.pressed.connect(refresh_graph_edit)
	
	editor_inspector = EditorInterface.get_inspector()
	
	dialogue_flow_edit = DialogueFlow.new()
	editor_inspector.property_edited.connect(property_edited)

func _exit_tree() -> void:
	remove_dock(dock)
	dock.queue_free()

func add_node_plain():
	var new_node: GraphNode = graph_node_plain_packed.instantiate()
	var new_text_box: TextBoxBase = TextBoxPlain.new()
	graph_edit.add_child(new_node)
	node_dictionary.set(new_node, new_text_box)
	dialogue_flow_edit.text_data_array.append(new_text_box)
	update_node_properties(new_node)
	new_node.set_position_offset(((graph_edit.size/2) + graph_edit.scroll_offset) / graph_edit.zoom)

func add_node_talk_sprite():
	var new_node: GraphNode = graph_node_talk_sprite_packed.instantiate()
	var new_text_box: TextBoxBase = TextBoxTalkSprite.new()
	graph_edit.add_child(new_node)
	node_dictionary.set(new_node, new_text_box)
	dialogue_flow_edit.text_data_array.append(new_text_box)
	update_node_properties(new_node)
	new_node.set_position_offset(((graph_edit.size/2) + graph_edit.scroll_offset) / graph_edit.zoom)

func add_node_choicer():
	var new_node: GraphNode = graph_node_choicer_packed.instantiate()
	var new_text_box: TextBoxBase = TextBoxChoicer.new()
	graph_edit.add_child(new_node)
	node_dictionary.set(new_node, new_text_box)
	dialogue_flow_edit.text_data_array.append(new_text_box)
	update_node_properties(new_node)
	new_node.set_position_offset(((graph_edit.size/2) + graph_edit.scroll_offset) / graph_edit.zoom)


func open_save_as_menu():
	save_as_dialogue.popup_centered()

func open_load_menu():
	load_dialogue.popup_centered()

func load_file(path: String):
	var resource = load(path)
	dialogue_flow_edit = resource
	refresh_graph_edit()

func save_as_file(path: String):
	ResourceSaver.save(dialogue_flow_edit, path)

func generate_new_file():
	dialogue_flow_edit = DialogueFlow.new()
	refresh_graph_edit()

func property_edited(_property):
	update_all_node_properties()

func refresh_graph_edit():
	print("graph edit refreshed")
	#clear all graph nodes
	graph_edit.clear_connections()
	node_dictionary.clear()
	for node in graph_edit.get_children():
		if node is GraphNode:
			node.queue_free()
	
	print("NODES CLEARED")
	print(node_dictionary)
	
	#add new graph nodes
	for text_box in dialogue_flow_edit.text_data_array:
		var new_node: GraphNode
		if text_box is TextBoxPlain:
			new_node = graph_node_plain_packed.instantiate()
		elif text_box is TextBoxTalkSprite:
			new_node = graph_node_talk_sprite_packed.instantiate()
		elif text_box is TextBoxChoicer:
			new_node = graph_node_choicer_packed.instantiate()
		graph_edit.add_child(new_node)
		node_dictionary.set(new_node, text_box)
		print(new_node)
	
	print("NODES ADDED")
	print(node_dictionary)
	
	update_all_node_properties.call_deferred()
	
	print("PROPERTIES UPDATED")
	print(node_dictionary)
	
	graph_edit.arrange_nodes.call_deferred()

func delete_node(node):
	node

func update_all_node_properties():
	for node in node_dictionary:
		update_node_properties(node)

func update_node_properties(node: GraphNode):
	print(str(node)+" properties updated")
	var text_box = node_dictionary[node]
	change_node_output_count(node, len(text_box.output_indexes))
	#clear connections
	for connection in graph_edit.connections:
		if connection["from_node"] == node.name:
			graph_edit.disconnect_node(connection["from_node"],connection["from_port"],connection["to_node"],connection["to_port"])
	#add connections
	for i in range(len(text_box.output_indexes)):
		if text_box.output_indexes[i] >= 0:
			print(str(text_box) + str(text_box.output_indexes[i]))
			var from_node = node_dictionary.find_key(text_box).name
			var from_port = i
			var to_node = node_dictionary.find_key(dialogue_flow_edit.text_data_array.get(text_box.output_indexes.get(i))).name
			var to_port = 0
			graph_edit.connect_node(str(from_node), from_port, str(to_node), to_port)
	#update node text and displays
	node.get_node("Input").text = "Index = "+str(get_index_from_text_box(text_box))
	if text_box is TextBoxPlain:
		node.get_node("TextLabel").text = text_box.text
	elif text_box is TextBoxTalkSprite:
		node.get_node("HBoxContainer/TextLabel").text = text_box.text
		node.get_node("HBoxContainer/TextureRect").texture = text_box.talk_sprite_texture
	if text_box is TextBoxChoicer:
		node.get_node("TextLabel").text = text_box.text
		var outputs = get_node_outputs(node)
		var i = 0
		for output in outputs:
			if text_box.choicer_button_labels.get(i):
				output.text = text_box.choicer_button_labels[i]
			else:
				output.text = "MISSING BUTTON LABEL"
			i += 1
	
func connect_nodes(from_node, from_port, to_node, to_port):
	#check if port is already in use
	var from_text_box = node_dictionary[get_node_from_name(from_node)]
	var to_text_box = node_dictionary[get_node_from_name(to_node)]
	from_text_box.output_indexes.set(from_port, get_index_from_text_box(to_text_box))
	editor_inspector.notify_property_list_changed()
	update_all_node_properties()

func disconnect_nodes(from_node, from_port, to_node, to_port):
	var from_text_box = node_dictionary[get_node_from_name(from_node)]
	from_text_box.output_indexes.set(from_port, -1)
	editor_inspector.notify_property_list_changed()
	update_all_node_properties()

func get_node_outputs(node):
	var found: Array[Control]
	for child in node.get_children():
		if child.is_in_group("node_output"):
			found.append(child)
	return found

func change_node_output_count(node: GraphNode, goal_count: int):
	var outputs: Array[Control] = get_node_outputs(node)
	var counted_outputs: int = 0
	for output: Control in outputs:
		counted_outputs += 1
		if counted_outputs > goal_count:
			node.set_slot_enabled_right(output.get_index(), false)
			output.queue_free()
	if counted_outputs < goal_count:
		for i in range(goal_count - counted_outputs):
			var new_output = get_node_outputs(node)[0].duplicate()
			node.add_child(new_output)
			node.set_slot_enabled_right(new_output.get_index(), true)

func node_selected(node):
	EditorInterface.get_inspector().edit(node_dictionary[node])

func node_deselected(node):
	EditorInterface.get_inspector().edit(dialogue_flow_edit)

func get_node_from_name(name: String) -> GraphNode:
	return graph_edit.get_node(name)

func get_index_from_text_box(text_box: TextBoxBase) -> int:
	return dialogue_flow_edit.text_data_array.find(text_box)

func get_text_box_from_index(index):
	return dialogue_flow_edit.text_data_array[index]
