extends Node3D

@export_group("Properties")
@export var target: Vehicle

@onready var camera: Camera3D = $Camera
@onready var overhead_basis := global_basis.orthonormalized()
@onready var overhead_fov := camera.fov

var chase_view := false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_camera"):
		chase_view = not chase_view
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	var focus := target.get_vehicle_position()
	var speed := clampf(absf(target.linear_speed), 0.0, 1.0)
	var orientation := overhead_basis
	var distance := lerpf(10.0, 20.0, speed)
	var fov := overhead_fov
	var follow_rate := 4.0
	if chase_view:
		# Follow the chassis heading even in reverse, keeping the horizon level.
		var forward: Vector3 = target.vehicle_model.global_basis.z.slide(Vector3.UP).normalized()
		focus += Vector3.UP * 0.65 + forward * 1.0
		orientation = Basis.looking_at(forward - Vector3.UP * 0.42, Vector3.UP)
		distance = lerpf(4.8, 6.0, speed)
		fov = 59.0
		follow_rate = 14.0

	global_position = global_position.lerp(focus, 1.0 - exp(-follow_rate * delta))
	global_basis = global_basis.orthonormalized().slerp(orientation, 1.0 - exp(-8.0 * delta))
	var zoom_rate := 7.0 if chase_view or camera.position.z < 9.9 else 0.5
	camera.position.z = lerpf(camera.position.z, distance, 1.0 - exp(-zoom_rate * delta))
	camera.fov = lerpf(camera.fov, fov, 1.0 - exp(-7.0 * delta))
