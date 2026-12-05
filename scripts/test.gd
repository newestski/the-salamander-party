extends Node
@onready var dialogue_manager: DialogueManager = $DialogueManager
@export var die: DialogueFlow


func _ready():
	dialogue_manager.display_dialogue(die)
