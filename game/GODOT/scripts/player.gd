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
var sprint_touch_ids: Dictionary = {}
var button_touch_ids: Dictionary = {}
var hud: CanvasLayer
var overlay: Control
var joystick_base: Panel
var joystick_knob: Panel
var status_label: Label
var joystick_center := Vector2.ZERO
var sprint_button: Button
var jump_button: Button
var action_button: Button
var nearby_vehicle: Node3D
var in_vehicle := false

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
    hint.text = "ДЖОЙСТИК — ДВИЖЕНИЕ     СВОБОДНАЯ ПРАВАЯ ЗОНА — ОБЗОР"
    hint.position = Vector2(24, 50)
    hint.add_theme_font_size_override("font_size", 14)
    hint.add_theme_color_override("font_color", Color(0.95, 0.93, 0.85))
    overlay.add_child(hint)

    status_label = Label.new()
    status_label.position = Vector2(24, 82)
    status_label.add_theme_font_size_override("font_size", 17)
    status_label.add_theme_color_override("font_color", Color(1.0, 0.83, 0.48))
    overlay.add_child(status_label)

    joystick_base = _make_circle(overlay, 148.0, Color(0.06, 0.08, 0.08, 0.48))
    joystick_knob = _make_circle(overlay, 66.0, Color(0.72, 0.62, 0.42, 0.82))
    var move_label := Label.new()
    move_label.text = "ХОДЬБА"
    move_label.add_theme_font_size_override("font_size", 12)
    move_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
    move_label.position = Vector2(39, 62)
    move_label.size = Vector2(80, 24)
    joystick_base.add_child(move_label)

    sprint_button = _make_button("БЕГ", Vector2(112, 66), 20)
    jump_button = _make_button("ПРЫЖОК", Vector2(112, 66), 17)
    action_button = _make_button("СЕСТЬ", Vector2(112, 54), 15)
    action_button.visible = true
    action_button.text = "ВЗАИМОДЕЙСТВИЕ"
    for button in [sprint_button, jump_button, action_button]:
        button.mouse_filter = Control.MOUSE_FILTER_IGNORE
        overlay.add_child(button)

func _make_button(caption: String, button_size: Vector2, font_size: int) -> Button:
    var button := Button.new()
    button.text = caption
    button.size = button_size
    button.add_theme_font_size_override("font_size", font_size)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.10, 0.13, 0.13, 0.78)
    normal.border_color = Color(0.83, 0.69, 0.43, 0.95)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(13)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", normal)
    button.add_theme_stylebox_override("pressed", normal)
    return button

func _layout_hud() -> void:
    if overlay == null:
        return
    var size := get_viewport().get_visible_rect().size
    joystick_base.position = Vector2(34.0, size.y - 190.0)
    joystick_center = joystick_base.position + Vector2(74.0, 74.0)
    _reset_joystick()
    if is_instance_valid(sprint_button):
        sprint_button.position = Vector2(size.x - 142.0, size.y - 92.0)
        jump_button.position = Vector2(size.x - 272.0, size.y - 92.0)
        action_button.position = Vector2(size.x - 142.0, size.y - 158.0)

func _button_at(pos: Vector2) -> String:
    if in_vehicle:
        return ""
    if sprint_button.get_global_rect().has_point(pos):
        return "sprint"
    if jump_button.get_global_rect().has_point(pos):
        return "jump"
    if action_button.get_global_rect().has_point(pos):
        return "action"
    return ""

func _input(event: InputEvent) -> void:
    if in_vehicle:
        return
    var screen_size := get_viewport().get_visible_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            var button_name := _button_at(event.position)
            if button_name != "":
                button_touch_ids[event.index] = button_name
                if button_name == "sprint":
                    sprint_touch_ids[event.index] = true
                elif button_name == "jump":
                    _jump()
                elif button_name == "action":
                    _try_vehicle_interaction()
                return
            if event.position.x < screen_size.x * 0.45 and event.position.y > screen_size.y * 0.42 and joystick_touch == -1:
                joystick_touch = event.index
                _update_joystick(event.position)
            elif event.position.x >= screen_size.x * 0.45 and look_touch == -1:
                look_touch = event.index
        else:
            if button_touch_ids.has(event.index):
                if button_touch_ids[event.index] == "sprint":
                    sprint_touch_ids.erase(event.index)
                button_touch_ids.erase(event.index)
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
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            if event.position.x < screen_size.x * 0.45 and event.position.y > screen_size.y * 0.42 and joystick_touch == -1:
                joystick_touch = -2
                _update_joystick(event.position)
            else:
                var button_name := _button_at(event.position)
                if button_name == "sprint":
                    sprint_touch_ids[-2] = true
                elif button_name == "jump":
                    _jump()
                elif button_name == "action":
                    status_label.text = "ПОКА НЕТ ДОСТУПНЫХ ПРЕДМЕТОВ"
                else:
                    look_touch = -2
        else:
            if joystick_touch == -2:
                joystick_touch = -1
                joystick_vector = Vector2.ZERO
                _reset_joystick()
            sprint_touch_ids.erase(-2)
            if look_touch == -2:
                look_touch = -1
    elif event is InputEventMouseMotion:
        if joystick_touch == -2 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            _update_joystick(event.position)
        elif look_touch == -2 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            _look(event.relative)

func _update_vehicle_prompt() -> void:
    nearby_vehicle = null
    var nearest_distance := 3.4
    for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
        if candidate.get("driver") != null:
            continue
        var distance := global_position.distance_to(candidate.global_position)
        if distance < nearest_distance:
            nearby_vehicle = candidate
            nearest_distance = distance
    action_button.visible = not in_vehicle
    action_button.text = "СЕСТЬ" if nearby_vehicle != null else "ВЗАИМОДЕЙСТВИЕ"

func set_vehicle_mode(active: bool) -> void:
    in_vehicle = active
    overlay.visible = not active
    action_button.visible = not active
    joystick_vector = Vector2.ZERO
    joystick_touch = -1
    look_touch = -1
    sprint_touch_ids.clear()
    button_touch_ids.clear()
    _reset_joystick()

func _try_vehicle_interaction() -> void:
    if nearby_vehicle != null and is_instance_valid(nearby_vehicle) and nearby_vehicle.has_method("enter_vehicle"):
        nearby_vehicle.enter_vehicle(self)
        status_label.text = "ВЫ ЗА РУЛЁМ"
    else:
        status_label.text = "РЯДОМ НЕТ ОБЪЕКТОВ ДЛЯ ВЗАИМОДЕЙСТВИЯ"
    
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
    if not in_vehicle:
        _update_vehicle_prompt()
    var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var move_input := joystick_vector if joystick_touch != -1 else keys
    var direction := (transform.basis * Vector3(move_input.x, 0, move_input.y)).normalized()
    var speed := run_speed if not sprint_touch_ids.is_empty() or Input.is_action_pressed("sprint") else walk_speed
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
