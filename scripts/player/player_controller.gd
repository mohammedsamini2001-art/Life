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
@onready var interaction_area: Area3D = $InteractionDetector
@onready var interaction_prompt: Label = $TouchControlsLayer/InteractionPrompt
@onready var dialogue_ui: CanvasLayer = $DialogueUI

var current_target: Area3D
var dialogue_open := false

func _ready() -> void:
    touch_controls.connect("movement_changed", _on_movement_changed)
    touch_controls.connect("camera_dragged", _on_camera_dragged)
    touch_controls.connect("run_changed", _on_run_changed)
    touch_controls.connect("interact_pressed", _on_interact_pressed)
    dialogue_ui.connect("dialogue_closed", _on_dialogue_closed)
    dialogue_ui.connect("mission_choice_selected", _on_mission_choice_selected)
    interaction_area.area_entered.connect(_on_interaction_area_entered)
    interaction_area.area_exited.connect(_on_interaction_area_exited)
    call_deferred("_refresh_interaction_target")

func _physics_process(delta: float) -> void:
    if dialogue_open:
        velocity.x = 0.0
        velocity.z = 0.0

        if not is_on_floor():
            velocity.y -= gravity * delta
        else:
            velocity.y = 0.0

        move_and_slide()
        return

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
    _refresh_interaction_target()

func _on_movement_changed(direction: Vector2) -> void:
    if dialogue_open:
        touch_movement = Vector2.ZERO
        return

    touch_movement = direction

func _on_camera_dragged(relative_motion: Vector2) -> void:
    if dialogue_open:
        return

    camera_pivot.rotation.y -= relative_motion.x * camera_sensitivity
    camera_pivot.rotation.x -= relative_motion.y * camera_sensitivity
    camera_pivot.rotation.x = clamp(
        camera_pivot.rotation.x,
        deg_to_rad(-55.0),
        deg_to_rad(-5.0)
    )

func _on_run_changed(active: bool) -> void:
    is_running = active and not dialogue_open

func _on_interaction_area_entered(area: Area3D) -> void:
    if area.is_in_group("interactable"):
        _refresh_interaction_target()

func _on_interaction_area_exited(area: Area3D) -> void:
    if area.is_in_group("interactable"):
        _refresh_interaction_target()

func _refresh_interaction_target() -> void:
    var nearest_target: Area3D = null
    var nearest_distance := INF

    for area in interaction_area.get_overlapping_areas():
        if not area.is_in_group("interactable"):
            continue

        var distance := global_position.distance_squared_to(area.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_target = area

    current_target = nearest_target

    if is_instance_valid(current_target):
        var target_name: String

        if current_target.get("npc_name") != null:
            target_name = str(current_target.get("npc_name"))
        else:
            target_name = current_target.get_parent().name

        var action_label := str(current_target.get("interaction_label"))
        interaction_prompt.text = action_label.to_upper() + " — " + target_name
        interaction_prompt.visible = true
    else:
        interaction_prompt.visible = false

func _on_interact_pressed() -> void:
    if dialogue_open:
        return

    interaction_requested.emit()

    if not is_instance_valid(current_target):
        return

    if current_target.has_signal("dialogue_requested"):
        if not current_target.is_connected(
            "dialogue_requested",
            _on_dialogue_requested
        ):
            current_target.connect(
                "dialogue_requested",
                _on_dialogue_requested
            )

    if current_target.has_method("interact"):
        current_target.interact(self)


func _on_dialogue_requested(message: String, show_choices: bool) -> void:
    var speaker := "Local Resident"

    if is_instance_valid(current_target):
        if current_target.get("npc_name") != null:
            speaker = str(current_target.get("npc_name"))

    dialogue_open = true
    touch_movement = Vector2.ZERO
    is_running = false
    velocity.x = 0.0
    velocity.z = 0.0

    touch_controls.call("reset_controls")
    interaction_prompt.hide()
    dialogue_ui.call("show_dialogue", speaker, message, show_choices)


func _on_mission_choice_selected(accepted: bool) -> void:
    if not is_instance_valid(current_target):
        return

    if current_target.has_method("resolve_mission_choice"):
        current_target.resolve_mission_choice(accepted)


func _on_dialogue_closed() -> void:
    dialogue_open = false
    _refresh_interaction_target()
