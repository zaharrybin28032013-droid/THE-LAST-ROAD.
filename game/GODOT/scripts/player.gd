extends CharacterBody3D

@export var walk_speed := 5.0
@export var run_speed := 7.5
@export var jump_speed := 5.2
@export var mouse_sensitivity := 0.0035

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var pitch := 0.0
var joystick_touch := -1
var look_touch := -1
var joystick_vector := Vector2.ZERO
var sprint_touch := false
var hud: CanvasLayer
var overlay: Control
var joystick_base: Panel
var joystick_knob: Panel
var status_label: Label
var joystick_center := Vector2.ZERO

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    hud = CanvasLayer.new()
    add_child(hud)
    _build_hud()
    _layout_hud()
    get_viewport().size_changed.connect(_layout_hud)

func _make_circle(parent: Control, diameter: float, color: Color) -> Panel:
    var panel := Panel.new()
    panel.size = Vector2(diameter, diameter)
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = int(diameter / 2.0)
    style.corner_radius_top_right = int(diameter / 2.0)
    style.corner_radius_bottom_left = int(diameter / 2.0)
    style.corner_radius_bottom_right = int(diameter / 2.0)
    style.border_width_left = 3
    style.border_width_top = 3
    style.border_width_right = 3
    style.border_width_bottom = 3
    style.border_color = Color(0.9, 0.82, 0.62, 0.8)
    panel.add_theme_stylebox_override("panel", style)
    parent.add_child(panel)
    return panel

func _build_hud() -> void:
    overlay = Control.new()
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud.add_child(overlay)

    var title := Label.new()
    title.text = "THE LAST ROAD  |  ДЕНЬ 1"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.66))
    overlay.add_child(title)

    var hint := Label.new()
    hint.text = "ЛЕВАЯ СТОРОНА — ДВИЖЕНИЕ     ПРАВАЯ — ОБЗОР"
    hint.position = Vector2(24, 50)
    hint.add_theme_font_size_override("font_size", 15)
    hint.add_theme_color_override("font_color", Color(0.95, 0.93, 0.85))
    overlay.add_child(hint)

    status_label = Label.new()
    status_label.text = ""
    status_label.position = Vector2(24, 82)
    status_label.add_theme_font_size_override("font_size", 17)
    status_label.add_theme_color_override("font_color", Color(1.0, 0.83, 0.48))
    overlay.add_child(status_label)

    joystick_base = _make_circle(overlay, 148.0, Color(0.06, 0.08, 0.08, 0.48))
    joystick_knob = _make_circle(overlay, 66.0, Color(0.72, 0.62, 0.42, 0.78))

    var move_label := Label.new()
    move_label.text = "ДВИЖЕНИЕ"
    move_label.add_theme_font_size_override("font_size", 12)
    move_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
    move_label.position = Vector2(77, 0)
    move_label.size = Vector2(100, 24)
    joystick_base.add_child(move_label)

    var sprint := Button.new()
    sprint.text = "БЕГ"
    sprint.size = Vector2(112, 66)
    sprint.add_theme_font_size_override("font_size", 20)
    sprint.button_down.connect(func(): sprint_touch = true)
    sprint.button_up.connect(func(): sprint_touch = false)
    overlay.add_child(sprint)

    var jump := Button.new()
    jump.text = "ПРЫЖОК"
    jump.size = Vector2(112, 66)
    jump.add_theme_font_size_override("font_size", 17)
    jump.pressed.connect(_jump)
    overlay.add_child(jump)

    var action := Button.new()
    action.text = "ДЕЙСТВИЕ"
    action.size = Vector2(112, 54)
    action.add_theme_font_size_override("font_size", 15)
    action.pressed.connect(func(): status_label.text = "ПОКА НЕТ ДОСТУПНЫХ ПРЕДМЕТОВ")
    overlay.add_child(action)

    _layout_buttons(sprint, jump, action)

func _layout_buttons(sprint: Button, jump: Button, action: Button) -> void:
    var size := get_viewport().get_visible_rect().size
    sprint.position = Vector2(size.x - 142.0, size.y - 92.0)
    jump.position = Vector2(size.x - 272.0, size.y - 92.0)
    action.position = Vector2(size.x - 142.0, size.y - 158.0)

func _layout_hud() -> void:
    if overlay == null:
        return
    var size := get_viewport().get_visible_rect().size
    joystick_base.position = Vector2(34.0, size.y - 190.0)
    joystick_center = joystick_base.position + Vector2(74.0, 74.0)
    joystick_knob.position = joystick_center - Vector2(33.0, 33.0)
    for child in overlay.get_children():
        if child is Button:
            if child.text == "БЕГ":
                child.position = Vector2(size.x - 142.0, size.y - 92.0)
            elif child.text == "ПРЫЖОК":
                child.position = Vector2(size.x - 272.0, size.y - 92.0)
            elif child.text == "ДЕЙСТВИЕ":
                child.position = Vector2(size.x - 142.0, size.y - 158.0)

func _input(event: InputEvent) -> void:
    var screen_size := get_viewport().get_visible_rect().size
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        if event.position.x < screen_size.x * 0.45 and event.position.y > screen_size.y * 0.48:
            joystick_touch = -2
            _update_joystick(event.position)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        if joystick_touch == -2:
            _update_joystick(event.position)
        else:
            _look(event.relative)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
        if joystick_touch == -2:
            joystick_touch = -1
            joystick_vector = Vector2.ZERO
            _reset_joystick()
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < screen_size.x * 0.45 and event.position.y > screen_size.y * 0.42 and joystick_touch == -1:
                joystick_touch = event.index
                _update_joystick(event.position)
            elif event.position.x >= screen_size.x * 0.45 and not _over_action_buttons(event.position, screen_size) and look_touch == -1:
                look_touch = event.index
        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                joystick_vector = Vector2.ZERO
                _reset_joystick()
            if event.index == look_touch:
                look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == joystick_touch:
            _update_joystick(event.position)
        elif event.index == look_touch:
            _look(event.relative)

func _over_action_buttons(pos: Vector2, screen_size: Vector2) -> bool:
    return pos.x > screen_size.x - 300.0 and pos.y > screen_size.y - 185.0

func _update_joystick(pos: Vector2) -> void:
    var delta := pos - joystick_center
    joystick_vector = (delta / 58.0).limit_length(1.0)
    joystick_knob.position = joystick_center + joystick_vector * 48.0 - Vector2(33.0, 33.0)

func _reset_joystick() -> void:
    if is_instance_valid(joystick_knob):
        joystick_knob.position = joystick_center - Vector2(33.0, 33.0)

func _jump() -> void:
    if is_on_floor():
        velocity.y = jump_speed

func _look(delta: Vector2) -> void:
    rotation.y -= delta.x * mouse_sensitivity
    pitch = clampf(pitch - delta.y * mouse_sensitivity, -1.35, 1.35)
    $CameraPivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
    var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var move_input := joystick_vector if joystick_touch != -1 else keys
    var direction := (transform.basis * Vector3(move_input.x, 0, move_input.y)).normalized()
    var speed := run_speed if sprint_touch or Input.is_action_pressed("sprint") else walk_speed
    if direction.length() > 0.05:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, speed * 5.0 * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif velocity.y < 0.0:
        velocity.y = 0.0
    move_and_slide()
