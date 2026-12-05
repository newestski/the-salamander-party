class_name ElectionBar
extends Control

@onready var unit: Panel = $Unit
@onready var h_box_container: HBoxContainer = $HBoxContainer
@onready var goal_bar: VSeparator = $GoalBar

@export var parties: Array[PartyResource]
@export var fixed_unit_count: int = 3

var vote_tally: Dictionary[int, int]

func setup() -> void:
	set_displayed_tally({})


func set_displayed_tally(tally: Dictionary[int, int]):
	vote_tally = tally
	for child in h_box_container.get_children():
		child.queue_free()
	
	#add unit for every vote
	var total_units: int = 0
	for party in vote_tally:
		if party != -1:
			for vote in range(vote_tally[party]):
				total_units += 1
				var new_unit = unit.duplicate()
				#change color
				var style_box: StyleBoxFlat = theme.get_stylebox("panel", "Panel").duplicate()
				style_box.bg_color = parties[party].get_color()
				style_box.border_color = parties[party].get_shading_color()
				new_unit.add_theme_stylebox_override("panel", style_box)
				
				h_box_container.add_child(new_unit)
				new_unit.visible = true
	
	#add additonal padding units to hit fixed_unit_count
	if total_units <= fixed_unit_count:
		for i in range(fixed_unit_count-total_units):
			total_units += 1
			var new_unit = unit.duplicate()
			h_box_container.add_child(new_unit)
			new_unit.visible = true
	
	#add goal bar
	var new_goal_bar = goal_bar.duplicate()
	h_box_container.add_child(new_goal_bar)
	var goal_position: int = ceili((float(total_units*(parties.size()-1))/float(parties.size())))
	h_box_container.move_child(new_goal_bar, -goal_position)
	new_goal_bar.visible = true
	
