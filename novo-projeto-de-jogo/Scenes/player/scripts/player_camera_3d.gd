class_name PlayerCamera3D
extends Camera3D

var home_position: Vector3
var rotation_tween: Tween
var is_rotation_tween_running: bool
var target_y: float = 0.0

var aproximation_tween: Tween

var angles_walls: Array = [0.0, 90.0, 180.0, 270.0]

func _ready() -> void:
	#connect_signals()
	#ShiftTranslator.both_held.connect(on_both_held)
	home_position = global_position

func connect_signals() -> void:
	#ShiftTranslator.both_tapped.connect(print.bind("Both"))
	#ShiftTranslator.right_tapped.connect(rotate_camera_right)
	#ShiftTranslator.left_tapped.connect(rotate_camera_left)
	pass

func rotate_camera_right() -> void:
	if rotation_tween and rotation_tween.is_running():
		rotation_tween.kill()
	
	rotation_tween = create_tween()
	
	is_rotation_tween_running = true
	
	var target_y_before = target_y + 10 * 1
	target_y = get_target_y(-1)
	#print(target_y)
	
	rotation_tween.tween_property(self, "rotation_degrees:y", target_y_before, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	rotation_tween.tween_property(self, "rotation_degrees:y", target_y, 0.35).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_EXPO)
	
	rotation_tween.finished.connect(
		func():
			if not rotation_tween.is_running():
				is_rotation_tween_running = false
	)
	
func rotate_camera_left() -> void:
	if rotation_tween and rotation_tween.is_running():
		rotation_tween.kill()
	
	rotation_tween = create_tween()
	
	is_rotation_tween_running = true
	
	var target_y_before = target_y + 10 * -1
	target_y = get_target_y(1)
	#print(target_y)
	
	rotation_tween.tween_property(self, "rotation_degrees:y", target_y_before, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	rotation_tween.tween_property(self, "rotation_degrees:y", target_y, 0.35).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_EXPO)
	
	rotation_tween.finished.connect(
		func():
			if not rotation_tween.is_running():
				is_rotation_tween_running = false
	)
	
# 1 -> left and -1 -> right
func get_target_y(direction: int) -> float:
	var target_angle: float
	
	target_angle = target_y + 90.0 * direction
	
	return target_angle
	
func zoom_in(current_wall: BunkerState.States) -> void:
	if is_rotation_tween_running:
		return
	
	if aproximation_tween and aproximation_tween.is_running():
		aproximation_tween.kill()
	
	aproximation_tween = create_tween()
	
	var target_x_or_z := get_target_x_or_z(current_wall)
	#print(target_x_or_z)
	
	aproximation_tween.tween_property(self, "global_position", target_x_or_z, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)

func zoom_out() -> void:
	if is_rotation_tween_running:
		return
	
	if aproximation_tween and aproximation_tween.is_running():
		aproximation_tween.kill()
	
	aproximation_tween = create_tween()
	
	#var target_x_or_z := get_target_x_or_z()
	var target_x_or_z := home_position
	
	aproximation_tween.tween_property(self, "global_position", target_x_or_z, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	
func get_target_x_or_z(current_wall: BunkerState.States) -> Vector3:
	match current_wall:
		BunkerState.States.RADIO:
			return Vector3(home_position.x,home_position.y, home_position.z - 0.4)
		BunkerState.States.MAP:
			return Vector3(home_position.x + 0.4, home_position.y, home_position.z)
		BunkerState.States.SECURITY:
			return Vector3(home_position.x - 0.4, home_position.y, home_position.z)
		BunkerState.States.MIRROR:
			return Vector3(home_position.x, home_position.y, home_position.z + 0.4)
	
	return home_position
	
	
	
	
	
	
