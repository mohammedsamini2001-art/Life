extends CharacterBody3D

@export var move_speed: float = 5.0
@export var rotation_speed: float = 10.0
@export var gravity: float = 18.0

@onready var camera_pivot: Node3D = $CameraPivot

func _physics_process(delta: float) -> void:
	var input_direction := Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	var camera_basis := camera_pivot.global_basis
	var direction := (
		camera_basis.x * input_direction.x
		+ camera_basis.z * input_direction.y
	)

	direction.y = 0.0
	direction = direction.normalized()

	if direction.length_squared() > 0.001:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed

		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(
			rotation.y,
			target_angle,
			rotation_speed * delta
		)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()
