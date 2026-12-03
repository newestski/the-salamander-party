class_name AudioManager
extends Node

@onready var place_sound: AudioStreamPlayer = $PlaceSound
@onready var erase_sound: AudioStreamPlayer = $EraseSound

func play_draw_sound():
	place_sound.pitch_scale = randf_range(0.9, 1.1)
	place_sound.play()

func play_erase_sound():
	erase_sound.pitch_scale = randf_range(0.9, 1.1)
	erase_sound.play()
