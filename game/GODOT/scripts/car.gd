extends CharacterBody3D

@export var acceleration := 8.5
@export var braking := 15.0
@export var max_speed := 31.0
@export var reverse_speed := 10.0
@export var steering_rate := 1.35

var driver: CharacterBody3D
var speed := 0.0
var gas_pressed := false
var reverse_pressed := false
var left_pressed := false
var right_pressed := false
var look_touch := -1
var look_mouse := false
var touch_actions: Dictionary = {}
var look_yaw := 0.0
var look_pitch := 0.0
var camera: Camera3D
var camera_pivot: Node3D
var hud: CanvasLayer
var controls: Control
var speed_label: Label
var gas_button: Button
var reverse_button: Button
var left_button: Button
var right_button: Button
var exit_button: Button
var wheels: Array[Node3D] = []

func _ready() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.name = "VehicleCameraPivot"
    camera_pivot.position = Vector3(-0.48, 2.08, 0.28)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.name = "VehicleCamera"
    camera.fov = 88.0
    camera_pivot.add_child(camera)
    camera.current = false
    for node in get_children():
        if node is MeshInstance3D and String(node.name).begins_with("Wheel_"):
            wheels.append(node)
    _build_controls()
    get_viewport().size_changed.connect(_layout_controls)

func _build_controls() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    controls = Control.new()
    controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
    controls.visible = false
    hud.add_child(controls)
    speed_label = Label.new()
    speed_label.position = Vector2(24, 20)
    speed_label.add_theme_font_size_override("font_size", 21)
    speed_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.62))
    controls.add_child(speed_label)
    left_button = _make_button("◀", Vector2(104, 100))
    right_button = _make_button("▶", Vector2(104, 100))
    gas_button = _make_button("ГАЗ", Vector2(128, 100))
    reverse_button = _make_button("НАЗАД", Vector2(136, 100))
    exit_button = _make_button("ВЫЛЕЗТИ", Vector2(124, 56))
    for b in [left_button, right_button, gas_button, reverse_button, exit_button]:
        b.mouse_filter = Control.MOUSE_FILTER_IGNORE
        controls.add_child(b)
    left_button.button_down.connect(func(): left_pressed = true)
    left_button.button_up.connect(func(): left_pressed = false)
    right_button.button_down.connect(func(): right_pressed = true)
    right_button.button_up.connect(func(): right_pressed = false)
    gas_button.button_down.connect(func(): gas_pressed = true)
    gas_button.button_up.connect(func(): gas_pressed = false)
    reverse_button.button_down.connect(func(): reverse_pressed = true)
    reverse_button.button_up.connect(func(): reverse_pressed = false)
    exit_button.pressed.connect(exit_vehicle)
    _layout_controls()

func _make_button(caption: String, button_size: Vector2) -> Button:
    var b := Button.new()
    b.text = caption
    b.size = button_size
    b.add_theme_font_size_override("font_size", 16)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.055, 0.075, 0.075, 0.88)
    style.border_color = Color(0.90, 0.72, 0.42, 0.98)
    style.set_border_width_all(2)
    style.set_corner_radius_all(16)
    b.add_theme_stylebox_override("normal", style)
    b.add_theme_stylebox_override("hover", style)
    b.add_theme_stylebox_override("pressed", style)
    return b

func _layout_controls() -> void:
    if controls == null:
        return
    var s := get_viewport().get_visible_rect().size
    left_button.position = Vector2(24, s.y - 124)
    right_button.position = Vector2(136, s.y - 124)
    gas_button.position = Vector2(s.x - 144, s.y - 124)
    reverse_button.position = Vector2(s.x - 292, s.y - 124)
    exit_button.position = Vector2(s.x - 150, 22)

func _input(event: InputEvent) -> void:
    if driver == null:
        return
    var screen_size := get_viewport().get_visible_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            var action := _vehicle_button_at(event.position)
            if action != "":
                touch_actions[event.index] = action
                _set_vehicle_action(action, true)
                return
            if event.position.x > screen_size.x * 0.38 and event.position.y < screen_size.y - 132 and look_touch == -1:
                look_touch = event.index
        else:
            if touch_actions.has(event.index):
                _set_vehicle_action(String(touch_actions[event.index]), false)
                touch_actions.erase(event.index)
            if event.index == look_touch:
                look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == look_touch:
            _look_camera(event.relative)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            var action := _vehicle_button_at(event.position)
            if action != "":
                _set_vehicle_action(action, true)
            elif event.position.x > screen_size.x * 0.38:
                look_mouse = true
        else:
            gas_pressed = false
            reverse_pressed = false
            left_pressed = false
            right_pressed = false
            look_mouse = false
    elif event is InputEventMouseMotion and look_mouse:
        _look_camera(event.relative)

func _vehicle_button_at(p: Vector2) -> String:
    if left_button.get_global_rect().has_point(p):
        return "left"
    if right_button.get_global_rect().has_point(p):
        return "right"
    if gas_button.get_global_rect().has_point(p):
        return "gas"
    if reverse_button.get_global_rect().has_point(p):
        return "reverse"
    if exit_button.get_global_rect().has_point(p):
        return "exit"
    return ""

func _set_vehicle_action(action: String, pressed: bool) -> void:
    match action:
        "left":
            left_pressed = pressed
        "right":
            right_pressed = pressed
        "gas":
            gas_pressed = pressed
        "reverse":
            reverse_pressed = pressed
        "exit":
            if pressed:
                exit_vehicle()

func _over_vehicle_button(p: Vector2) -> bool:
    for b in [left_button, right_button, gas_button, reverse_button, exit_button]:
        if is_instance_valid(b) and b.get_global_rect().has_point(p):
            return true
    return false

func _look_camera(delta: Vector2) -> void:
    look_yaw = clampf(look_yaw - delta.x * 0.0042, -1.35, 1.35)
    look_pitch = clampf(look_pitch - delta.y * 0.0035, -0.65, 0.55)
    camera_pivot.rotation.y = look_yaw
    camera_pivot.rotation.x = look_pitch

func enter_vehicle(player: CharacterBody3D) -> void:
    if driver != null:
        return
    driver = player
    if driver.has_method("set_vehicle_mode"):
        driver.set_vehicle_mode(true)
    driver.visible = false
    driver.set_physics_process(false)
    var player_camera := driver.get_node_or_null("CameraPivot/Camera3D") as Camera3D
    if player_camera:
        player_camera.current = false
    camera_pivot.rotation = Vector3.ZERO
    look_yaw = 0.0
    look_pitch = 0.0
    camera.current = true
    controls.visible = true
    speed = 0.0

func exit_vehicle() -> void:
    if driver == null:
        return
    camera.current = false
    controls.visible = false
    var old_driver := driver
    driver = null
    old_driver.global_position = global_position + global_transform.basis.x * 2.8 + Vector3.UP * 0.2
    old_driver.rotation.y = rotation.y
    old_driver.visible = true
    old_driver.set_physics_process(true)
    if old_driver.has_method("set_vehicle_mode"):
        old_driver.set_vehicle_mode(false)
    var player_camera := old_driver.get_node_or_null("CameraPivot/Camera3D") as Camera3D
    if player_camera:
        player_camera.current = true
    gas_pressed = false
    reverse_pressed = false
    left_pressed = false
    right_pressed = false
    look_touch = -1
    look_mouse = false
    touch_actions.clear()
    speed = 0.0

func _physics_process(delta: float) -> void:
    if driver == null:
        return
    if gas_pressed and not reverse_pressed:
        speed = move_toward(speed, max_speed, acceleration * delta)
    elif reverse_pressed and not gas_pressed:
        speed = move_toward(speed, -reverse_speed, acceleration * delta)
    elif gas_pressed and reverse_pressed:
        speed = move_toward(speed, 0.0, braking * delta)
    else:
        speed = move_toward(speed, 0.0, 2.0 * delta)
    var steer := float(right_pressed) - float(left_pressed)
    if absf(speed) > 0.15:
        rotation.y -= steer * steering_rate * delta * clampf(absf(speed) / 5.0, 0.2, 1.0) * signf(speed)
    # The pickup model is authored with its length along local +X, not -Z.
    # Rotate the vehicle root to align +X with the road, and drive along that axis.
    velocity = global_transform.basis.x * speed
    velocity.y -= 9.8 * delta
    move_and_slide()
    for wheel in wheels:
        wheel.rotate_x(speed * delta / 0.52)
    speed_label.text = "СКОРОСТЬ  %03d км/ч" % int(absf(speed) * 3.6)
