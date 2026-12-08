extends Control

signal movement_changed(direction: Vector2)
signal camera_dragged(relative_motion: Vector2)
signal run_changed(active: bool)
signal interact_pressed

const JOYSTICK_RADIUS := 68.0
const BUTTON_RADIUS := 43.0
const CAMERA_SENSITIVITY := 0.005

var joystick_vector := Vector2.ZERO
var touch_modes: Dictionary = {}
var joystick_touch := -1

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _notification(what: int) -> void:
    if what == NOTIFICATION_RESIZED:
        queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            _begin_touch(event.index, event.position)
        else:
            _end_touch(event.index)
        accept_event()

    elif event is InputEventScreenDrag:
        _move_touch(event.index, event.position, event.relative)
        accept_event()

func _begin_touch(index: int, position: Vector2) -> void:
    var size := get_rect().size

    if _inside_button(position, Vector2(size.x * 0.86, size.y * 0.72)):
        touch_modes[index] = "run"
        run_changed.emit(true)
        return

    if _inside_button(position, Vector2(size.x * 0.86, size.y * 0.89)):
        touch_modes[index] = "interact"
        interact_pressed.emit()
        return

    if position.x < size.x * 0.45 and position.y > size.y * 0.45:
        if joystick_touch == -1:
            joystick_touch = index
            touch_modes[index] = "joystick"
            _update_joystick(position)
    elif position.x >= size.x * 0.45:
        touch_modes[index] = "camera"

    queue_redraw()

func _move_touch(index: int, position: Vector2, relative: Vector2) -> void:
    if not touch_modes.has(index):
        return

    match touch_modes[index]:
        "joystick":
            _update_joystick(position)
        "camera":
            camera_dragged.emit(relative)

func _end_touch(index: int) -> void:
    if not touch_modes.has(index):
        return

    match touch_modes[index]:
        "joystick":
            joystick_touch = -1
            joystick_vector = Vector2.ZERO
            movement_changed.emit(Vector2.ZERO)
        "run":
            run_changed.emit(false)

    touch_modes.erase(index)
    queue_redraw()

func _update_joystick(position: Vector2) -> void:
    var size := get_rect().size
    var center := Vector2(size.x * 0.18, size.y * 0.78)
    var offset := position - center

    joystick_vector = offset.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS
    movement_changed.emit(joystick_vector)
    queue_redraw()

func _inside_button(position: Vector2, center: Vector2) -> bool:
    return position.distance_to(center) <= BUTTON_RADIUS * 1.5

func reset_controls() -> void:
    touch_modes.clear()
    joystick_touch = -1
    joystick_vector = Vector2.ZERO
    movement_changed.emit(Vector2.ZERO)
    run_changed.emit(false)
    queue_redraw()


func _draw() -> void:
    var size := get_rect().size
    var font := ThemeDB.fallback_font

    var joystick_center := Vector2(size.x * 0.18, size.y * 0.78)
    var joystick_knob := joystick_center + joystick_vector * JOYSTICK_RADIUS

    draw_circle(joystick_center, JOYSTICK_RADIUS, Color(0.08, 0.10, 0.12, 0.38))
    draw_arc(joystick_center, JOYSTICK_RADIUS, 0.0, TAU, 48, Color(0.85, 0.88, 0.90, 0.65), 2.0)
    draw_circle(joystick_knob, 27.0, Color(0.88, 0.90, 0.92, 0.78))

    var run_center := Vector2(size.x * 0.86, size.y * 0.72)
    var interact_center := Vector2(size.x * 0.86, size.y * 0.89)

    draw_circle(run_center, BUTTON_RADIUS, Color(0.15, 0.45, 0.25, 0.75))
    draw_circle(interact_center, BUTTON_RADIUS, Color(0.20, 0.35, 0.58, 0.78))

    if font:
        draw_string(font, run_center + Vector2(-19, 5), "RUN", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
        draw_string(font, interact_center + Vector2(-27, 5), "ACTION", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
