class_name LevelCamera
extends Camera2D

@export var camera_speed: float = 600 #camera scroll speed (px/s)
@export var zoom_step:float  = 0.1 #rate camera zooms in or out
@export var max_zoom: float = 10
@export var min_zoom: float = 2

var velocity: Vector2 = Vector2(0,0)


func _physics_process(delta: float) -> void:
	var move_dir = Input.get_vector("camera_scroll_left", "camera_scroll_right", "camera_scroll_up", "camera_scroll_down")
	velocity = move_dir * camera_speed * 1/zoom
	position += velocity * delta


func zoom_on_point(_point: Vector2, zoom_amt: float):
	zoom *= Vector2(zoom_amt, zoom_amt)
	zoom = Vector2(clamp(zoom.x, min_zoom, max_zoom), clamp(zoom.x, min_zoom, max_zoom))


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
	if Input.is_action_just_pressed("camera_zoom_in"):
		zoom_on_point(get_screen_center_position(), 1+zoom_step*5)
	if Input.is_action_just_pressed("camera_zoom_out"):
		zoom_on_point(get_screen_center_position(), 1-zoom_step*5)
