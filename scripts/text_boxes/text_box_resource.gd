class_name TextBoxBase
extends Resource

@export_multiline var text: String
@export var do_text_animation: bool = true
@export var dialogue_sound: DialogueSound
@export var output_indexes: Array[int] = [-1]
@export var focus: bool #true if you want to prevent clicking away from a dialogue
@export var do_tutorial_condition: int #goes to hardcoded conditions for progressing dialogue only if spesific conditions are met (see dialogue_manager.gd)
