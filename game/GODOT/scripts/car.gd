extends CharacterBody3D

@export var acceleration := 8.0
@export var braking := 13.0
@export var max_speed := 24.0
@export var reverse_speed := 7.0
@export var steering_rate := 1.25

var driver: CharacterBody3D
var speed := 0.0
var gas_pressed := false
var brake_pressed := false
var left_pressed := false
var right_pressed := false
var camera: Camera3D
var hud: CanvasLayer
var controls: Control
var speed_label: Label
var gas_button: Button
var brake_button: Button
var left_button: Button
var right_button: Button
var exit_button: Button
var wheels: Array[Node3D] = []

func _ready() -> void:
    camera = Camera3D.new()
    camera.name = "VehicleCamera"
    camera.position = Vector3(0, 1.78, 0.35)
    camera.fov = 82.0
    add_child(camera)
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
    speed_label.position = Vector2(26, 22)
    speed_label.add_theme_font_size_override("font_size", 22)
    speed_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.62))
    controls.add_child(speed_label)
    left_button = _make_button("◀", Vector2(82, 76))
    right_button = _make_button("▶", Vector2(82, 76))
    brake_button = _make_button("ТОРМОЗ", Vector2(116, 68))
    gas_button = _make_button("ГАЗ", Vector2(116, 82))
    exit_button = _make_button("ВЫЙТИ", Vector2(116, 58))
    for b in [left_button, right_button, brake_button, gas_button, exit_button]:
        controls.add_child(b)
    left_button.button_down.connect(func(): left_pressed = true)
    left_button.button_up.connect(func(): left_pressed = false)
    right_button.button_down.connect(func(): right_pressed = true)
    right_button.button_up.connect(func(): right_pressed = false)
    gas_button.button_down.connect(func(): gas_pressed = true)
    gas_button.button_up.connect(func(): gas_pressed = false)
    brake_button.button_down.connect(func(): brake_pressed = true)
    brake_button.button_up.connect(func(): brake_pressed = false)
    exit_button.pressed.connect(exit_vehicle)
    _layout_controls()

func _make_button(caption: String, button_size: Vector2) -> Button:
    var b := Button.new()
    b.text = caption
    b.size = button_size
    b.add_theme_font_size_override("font_size", 18)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.07, 0.10, 0.10, 0.82)
    style.border_color = Color(0.86, 0.72, 0.48, 0.95)
    style.set_border_width_all(2)
    style.set_corner_radius_all(14)
    b.add_theme_stylebox_override("normal", style)
    b.add_theme_stylebox_override("hover", style)
    b.add_theme_stylebox_override("pressed", style)
    return b

func _layout_controls() -> void:
    if controls == null:
        return
    var s := get_viewport().get_visible_rect().size
    left_button.position = Vector2(30, s.y - 112)
    right_button.position = Vector2(124, s.y - 112)
    gas_button.position = Vector2(s.x - 144, s.y - 104)
    brake_button.position = Vector2(s.x - 274, s.y - 94)
    exit_button.position = Vector2(s.x - 142, 24)

func enter_vehicle(player: CharacterBody3D) -> void:
    if driver != null:
        return
    driver = player
    driver.visible = false
    driver.set_physics_process(false)
    var player_camera := driver.get_node_or_null("CameraPivot/Camera3D") as Camera3D
    if player_camera:
        player_camera.current = false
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
    var player_camera := old_driver.get_node_or_null("CameraPivot/Camera3D") as Camera3D
    if player_camera:
        player_camera.current = true
    gas_pressed = false
    brake_pressed = false
    left_pressed = false
    right_pressed = false
    speed = 0.0

func _physics_process(delta: float) -> void:
    if driver == null:
        return
    if gas_pressed:
        speed = move_toward(speed, max_speed, acceleration * delta)
    elif brake_pressed:
        if speed > 0.4:
            speed = move_toward(speed, 0.0, braking * delta)
        else:
            speed = move_toward(speed, -reverse_speed, acceleration * 0.55 * delta)
    else:
        speed = move_toward(speed, 0.0, 1.7 * delta)
    var steer := float(right_pressed) - float(left_pressed)
    if absf(speed) > 0.15:
        rotation.y -= steer * steering_rate * delta * clampf(absf(speed) / 5.0, 0.2, 1.0) * signf(speed)
    velocity = -global_transform.basis.z * speed
    velocity.y -= 9.8 * delta
    move_and_slide()
    for wheel in wheels:
        wheel.rotate_x(speed * delta / 0.55)
    speed_label.text = "СКОРОСТЬ  %03d км/ч" % int(absf(speed) * 3.6)
