class_name PartyResource
extends Resource

@export var name: String
@export var color: Color
@export var shading_color: Color
@export var hc_color: Color
@export var hc_shading_color: Color
@export var symbol: DPITexture
@export var eye_pos: Vector2


func get_color() -> Color:
	if SettingsManager.high_contrast_mode:
		return hc_color
	else:
		return color

func get_shading_color():
	if SettingsManager.high_contrast_mode:
		return hc_shading_color
	else:
		return shading_color
