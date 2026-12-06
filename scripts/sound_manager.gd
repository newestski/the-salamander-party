extends Node

@onready var place_sound: AudioStreamPlayer = $PlaceSound
@onready var erase_sound: AudioStreamPlayer = $EraseSound
@onready var level_music: AudioStreamPlayer = $LevelMusic


func _ready() -> void:
	fade_in_music(level_music)

func play_draw_sound():
	place_sound.pitch_scale = randf_range(0.7, 0.8)
	place_sound.play()

func play_erase_sound():
	erase_sound.pitch_scale = randf_range(0.9, 1.1)
	erase_sound.play()


func fade_in_music(audio_player: AudioStreamPlayer):
	var tween = get_tree().create_tween()
	audio_player.play()
	audio_player.volume_linear = 0.0
	tween.tween_property(audio_player, "volume_linear", 1.0, 1.0)	
