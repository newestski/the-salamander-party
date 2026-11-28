class_name TextBoxBase
extends Resource

@export_multiline var text: String
@export var do_text_animation: bool = true
@export var dialogue_sound: DialogueSound
@export var output_indexes: Array[int] = [-1]
@export var focus: bool #tru if you want to prevent clicking away from a dialogue
