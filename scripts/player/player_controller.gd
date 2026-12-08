extends CharacterBody3D

signal interaction_requested

@export var move_speed: float = 5.0
@export var run_speed: float = 8.0
@export var rotation_speed: float = 10.0
@export var gravity: float = 18.0
@export var camera_sensitivity: float = 0.0035

var touch_movement := Vector2.ZERO
var is_running := false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var touch_controls: Control = $TouchControlsLayer/TouchControls

func _ready() -> void:
    touch_controls.connect("movement_changed", _on_movement_changed)
    touch_controls.connect("camera_dragged", _on_camera_dragged)
    touch_controls.connect("run_changed", _on_run_changed)
    touch_controls.connect("interact_pressed", _on_interact_pressed)

func _physics_process(delta: float) -> void:
    var keyboard_input := Input.get_vector(
        "ui_left",
        "ui_right",
        "ui_up",
        "ui_down"
    )

    var input_direction := touch_movement
    if keyboard_input.length_squared() > 0.001:
        input_direction = keyboard_input

    var camera_basis := camera_pivot.global_basis
    var direction := (
        camera_basis.x * input_direction.x
        + camera_basis.z * input_direction.y
    )

    direction.y = 0.0
    direction = direction.normalized()

    var active_speed := run_speed if is_running else move_speed

    if direction.length_squared() > 0.001:
        velocity.x = direction.x * active_speed
        velocity.z = direction.z * active_speed

        var target_angle := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(
            rotation.y,
            target_angle,
            rotation_speed * delta
        )
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 4.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 4.0 * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    move_and_slide()

func _on_movement_changed(direction: Vector2) -> void:
    touch_movement = direction

func _on_camera_dragged(relative_motion: Vector2) -> void:
    camera_pivot.rotation.y -= relative_motion.x * camera_sensitivity
    camera_pivot.rotation.x -= relative_motion.y * camera_sensitivity
    camera_pivot.rotation.x = clamp(
        camera_pivot.rotation.x,
        deg_to_rad(-55.0),
        deg_to_rad(-5.0)
    )

func _on_run_changed(active: bool) -> void:
    is_running = active

func _on_interact_pressed() -> void:
    interaction_requested.emit()
