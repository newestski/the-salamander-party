class_name DialogueManager
extends Node

signal dialogue_progressed
signal skipped_text_animation

enum state{INACTIVE, TRANSITION, TEXT_ANIMATION, AWAITING_INPUT}

@export var text_animation_speed: float = 75
@export var default_dialogue_sound: DialogueSound

@onready var text_display: Control = $TextDisplay
@onready var text_box: Control = $TextDisplay/MarginContainer/Control/PanelContainer
@onready var plain_content: Control = $TextDisplay/MarginContainer/Control/PanelContainer/PlainContent
@onready var talk_sprite_content: Control = $TextDisplay/MarginContainer/Control/PanelContainer/TalkSpriteContent
@onready var choicer_content: Control = $TextDisplay/MarginContainer/Control/PanelContainer/ChoicerContent
@onready var choicer_button: Button = $Button
@onready var animation_player: AnimationPlayer = $TextDisplay/AnimationPlayer
@onready var audio_stream_player: AudioStreamPlayer = $TextDisplay/AudioStreamPlayer
@onready var dialogue_fade: FadeTransition = $DialogueFade
@onready var level_data_manager: LevelDataManager = %LevelDataManager
@onready var input_manager: InputManager = %InputManager

var current_state := state.INACTIVE
var current_content: Control
var current_text_box_data: TextBoxBase
var choicer_button_container: Container
var choicer_button_array: Array
var chosen_output: int = 0
var focused: bool = false
var _skip_text_animation: bool = false


func enter_dialogue_display():
	text_box.visible = true
	current_state = state.TRANSITION
	text_display.visible = true
	animation_player.play("open")
	await animation_player.current_animation_changed

func exit_dialogue_display():
	set_focus(false)
	current_state = state.TRANSITION
	animation_player.play("close")
	await animation_player.current_animation_changed
	text_display.visible = false
	current_state = state.INACTIVE
	text_box.visible = false


func parse_animation_tags_in_string(text):
	var results: Array
	var regex = RegEx.new()
	regex.compile(r"<([^=<>]+)=*([\d\.]+)*\>")
	var total_tag_length = 0
	for match in regex.search_all(text):
		var start_position := match.get_start()
		var type := match.get_string(1)
		var value := float(match.get_string(2))
		var tag_length := len(match.get_string())
		results.append({
			"position": start_position-total_tag_length,
			"type": type,
			"value": value,
			"tag_length": tag_length
		})
		total_tag_length += tag_length
	return results

func remove_animation_tags_from_string(text: String):
	var animation_tags = parse_animation_tags_in_string(text)
	var parsed_text = text
	for tag in animation_tags:
		parsed_text = parsed_text.erase(tag["position"], tag["tag_length"])
	return parsed_text


func animate_text(label: RichTextLabel):
	current_state = state.TEXT_ANIMATION
	var timer = Timer.new()
	add_child(timer)
	label.visible_characters = 0
	
	#parse animation tags
	var animation_tags = parse_animation_tags_in_string(label.get_parsed_text())
	label.text = remove_animation_tags_from_string(label.text)
	
	#setup dialogue sounds
	var current_dialogue_sound: DialogueSound
	if current_text_box_data.dialogue_sound:
		current_dialogue_sound = current_text_box_data.dialogue_sound
	else:
		current_dialogue_sound = default_dialogue_sound
	
	audio_stream_player.stream = current_dialogue_sound.sound
	audio_stream_player.volume_db = current_dialogue_sound.volume_db
	
	if !current_dialogue_sound.loops:
		audio_stream_player.pitch_scale = 1
		audio_stream_player.pitch_scale += randf_range(-current_dialogue_sound.random_pitch_range, current_dialogue_sound.random_pitch_range)
		audio_stream_player.play()
	
	#main loop
	var current_text_animation_speed = text_animation_speed
	while label.visible_characters < len(label.get_parsed_text()) and _skip_text_animation == false:
		timer.start(1/current_text_animation_speed)
		#play sounds
		if current_dialogue_sound.loops:
			audio_stream_player.pitch_scale = 1
			audio_stream_player.pitch_scale += randf_range(-current_dialogue_sound.random_pitch_range, current_dialogue_sound.random_pitch_range)
			audio_stream_player.play()
		
		#find and do animation tags
		if animation_tags.any(func(tag): if tag.get("position") == label.visible_characters: return true):
			var current_animation_tags = animation_tags.filter(
				func(tag): 
					if tag["position"] == label.visible_characters: 
						return true 
					else:
						return false
					)
			print(current_animation_tags)
			for tag in current_animation_tags:
				# <d=_> delay
				if tag["type"] == "d":
					timer.start(tag["value"])
				elif tag["type"] == "s":
				# <s=_> set speed
					current_text_animation_speed = tag["value"]
				# </s> reset speed
				elif tag["type"] == "/s":
					current_text_animation_speed = text_animation_speed
		await timer.timeout
		label.visible_characters += 1
	
	timer.queue_free()
	label.visible_characters = -1
	_skip_text_animation = false


func _on_skipped_text_animation() -> void:
	_skip_text_animation = true


func display_text_box(text_box_data: TextBoxBase):
	text_box.visible = true
	chosen_output = 0
	var main_text_label: RichTextLabel
	#generate correct textbox
	if text_box_data is TextBoxPlain:
		current_content = plain_content
		main_text_label = current_content.get_node("RichTextLabel")
		main_text_label.text = text_box_data.text
	elif text_box_data is TextBoxTalkSprite:
		current_content = talk_sprite_content
		main_text_label = current_content.get_node("HBoxContainer/RichTextLabel")
		main_text_label.text = text_box_data.text
		var texture_rect: TextureRect = current_content.get_node("HBoxContainer/TextureRect")
		var h_box_container: HBoxContainer = current_content.get_node("HBoxContainer")
		texture_rect.texture = text_box_data.talk_sprite_texture
		if text_box_data.talk_sprite_texture_side == TextBoxTalkSprite.sides.LEFT:
			h_box_container.move_child(texture_rect, 0)
		else:
			h_box_container.move_child(texture_rect, 1)
	elif text_box_data is TextBoxChoicer:
		current_content = choicer_content
		main_text_label = current_content.get_node("VBoxContainer/RichTextLabel")
		main_text_label.text = text_box_data.text
		choicer_button_container = current_content.get_node("VBoxContainer/HBoxContainer")
		for i in range(len(text_box_data.choicer_button_labels)):
			var button: Button = choicer_button.duplicate()
			button.text = text_box_data.choicer_button_labels[i]
			button.visible = true
			choicer_button_container.add_child(button)
			choicer_button_array.append(button)
			button.pressed.connect(
				func():
					chosen_output = button.get_index()
					dialogue_progressed.emit()
					)
	if text_box_data.do_tutorial_condition:
		do_tutorial_condition(text_box_data.do_tutorial_condition)
	current_content.visible = true
	#do text animation
	if text_box_data.do_text_animation == true:
		await animate_text(main_text_label)
	
	current_state = state.AWAITING_INPUT
	await dialogue_progressed
	#clear choicer buttons
	for i in len(choicer_button_array):
		choicer_button_array[i].queue_free()
	choicer_button_array.clear()
	current_content.visible = false
	
	return chosen_output


func set_focus(focus: bool):
	if focus == true and focused == false:
		input_manager.input_supresion = true
		dialogue_fade.half_fade_out()
		text_box.set_anchor_and_offset(SIDE_TOP, 0.5, -50, true)
		text_box.set_anchor_and_offset(SIDE_BOTTOM, 0.5, 50, true)
		focused = true
	elif focus == false and focused == true: 
		input_manager.input_supresion = false
		dialogue_fade.half_fade_in()
		text_box.set_anchor_and_offset(SIDE_TOP, 0, 20)
		text_box.set_anchor_and_offset(SIDE_BOTTOM, 0, 120)
		focused = false


func display_dialogue(dialogue_flow_data: DialogueFlow):
	enter_dialogue_display()
	var current_text_box_index = dialogue_flow_data.start_index
	while current_text_box_index >= 0:
		current_text_box_data = dialogue_flow_data.text_data_array[current_text_box_index]
		set_focus(current_text_box_data.focus)
		current_state = state.TRANSITION
		chosen_output = await display_text_box(current_text_box_data)
		var next_index = current_text_box_data.output_indexes[chosen_output]
		if next_index >= 0:
			animation_player.play("transition")
			await animation_player.animation_finished
			current_text_box_index = next_index
		else:
			exit_dialogue_display()
			return

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("progress_dialogue") and !(current_text_box_data is TextBoxChoicer):
			if current_state == state.AWAITING_INPUT:
				if focused:
					dialogue_progressed.emit()
			elif current_state == state.TEXT_ANIMATION:
				skipped_text_animation.emit()
				

func do_tutorial_condition(condition: int):
	if condition == 1:
		await level_data_manager.level_map_data.district_cell_drawn
		await level_data_manager.level_map_data.district_completly_erased
		dialogue_progressed.emit()
