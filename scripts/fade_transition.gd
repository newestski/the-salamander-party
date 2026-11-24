class_name FadeTransition
extends Panel

@onready var animation_player: AnimationPlayer = $AnimationPlayer
signal animation_finished


func fade_out():
	animation_player.play("fade_out")
	await animation_player.animation_finished
	animation_finished.emit()


func fade_in():
	animation_player.play("fade_in")
	await animation_player.animation_finished
	animation_finished.emit()


func half_fade_out():
	animation_player.play("half_fade_out")
	await animation_player.animation_finished
	animation_finished.emit()


func half_fade_in():
	animation_player.play("half_fade_in")
	await animation_player.animation_finished
	animation_finished.emit()
