class_name LevelCamera
extends Camera2D

@export var camera_speed: float = 600 #camera scroll speed (px/s)
@export var zoom_step:float  = 0.1 #rate camera zooms in or out


var velocity: Vector2 = Vector2(0,0)


func _physics_process(delta: float) -> void:
	var move_dir = Input.get_vector("camera_scroll_left", "camera_scroll_right", "camera_scroll_up", "camera_scroll_down")
	velocity = move_dir * camera_speed * 1/zoom
	position += velocity * delta



func zoom_on_point(point: Vector2, scale: float):
	zoom *= Vector2(scale, scale)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_pressed():
			#zoom in
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				var zoom_pos = get_global_mouse_position()
				zoom_on_point(zoom_pos, 1+zoom_step)
			# zoom out
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				var zoom_pos = get_global_mouse_position()
				zoom_on_point(zoom_pos, 1-zoom_step)

			# call the zoom function
