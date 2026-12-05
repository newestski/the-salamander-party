extends Sprite2D

@onready var back_sprite: Sprite2D = $BackSprite
@onready var eye: Sprite2D = $Eye

var size = 1


func _ready():
	blink_loop()


func blink_loop():
	await get_tree().create_timer(randf_range(1,60)).timeout
	eye.visible = false
	await get_tree().create_timer(0.25).timeout
	eye.visible = true
	blink_loop()


func _physics_process(_delta: float) -> void:
	if SettingsManager.cell_wiggle:
		var mouse_pos = get_global_mouse_position()
		var distance_to_mouse = (global_position-mouse_pos).length()
		var scale_factor = size*(1/(distance_to_mouse+50)+0.06)
		scale = Vector2(scale_factor, scale_factor)
		offset = Vector2(0,-100/(distance_to_mouse+20))
	else:
		scale = Vector2(size * 0.06, size * 0.06)
