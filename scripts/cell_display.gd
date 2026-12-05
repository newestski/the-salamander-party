class_name CellDisplay
extends Node2D

@onready var sprite: Sprite2D = $FrontSprite
@onready var back_sprite: Sprite2D = $FrontSprite/BackSprite
@onready var eye: Sprite2D = $FrontSprite/Eye
@onready var sprite_list: Array[Sprite2D] = [sprite]

@export var level_visual_manager: LevelVisualManager
@export var cell: Cell

var party_index: int
var party_resource: PartyResource
var texture: DPITexture

var pop_pos_list: Array[Array] = [[Vector2(8,8)],[Vector2(5,5),Vector2(10,10)],[Vector2(4,10),Vector2(8,4),Vector2(12,10)]]
var pop_size_list: Array[float] = [1, 0.65, 0.6]

func _ready():
	pass

func update():
	#texture sprite
	party_resource = level_visual_manager.party_list[cell.party_vote]
	texture = party_resource.symbol
	sprite.texture = texture
	back_sprite.texture = texture
	eye.position = party_resource.eye_pos
	sprite.self_modulate = party_resource.get_color()
	back_sprite.self_modulate = party_resource.get_shading_color()

	
	#copy sprite
	for i in range(cell.population-1):
		var new_sprite = sprite.duplicate()
		add_child(new_sprite)
		sprite_list.append(new_sprite)
	
	#size and scale sprite
	for i in range(0,cell.population):
		sprite_list[i].size = pop_size_list[cell.population-1]
		sprite_list[i].position = pop_pos_list[cell.population-1][i]
	
