extends Node3D

var rotation_speed := 0.01

func _input(event):
	if event is InputEventScreenDrag:
		rotate_y(event.relative.x * rotation_speed)
	elif event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			rotate_y(event.relative.x * rotation_speed)
			
