extends CharacterBody3D

@export var walk_speed := 5.0
@export var run_speed := 7.5
@export var mouse_sensitivity := 0.003
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var pitch := 0.0
var joystick_touch := -1
var look_touch := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var sprint_touch := false
var hud: CanvasLayer

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    hud = CanvasLayer.new()
    add_child(hud)
    _build_hud()

func _build_hud() -> void:
    var label := Label.new()
    label.text = "THE LAST ROAD  |  DAY 1"
    label.position = Vector2(24, 18)
    label.add_theme_font_size_override("font_size", 22)
    label.add_theme_color_override("font_color", Color(0.92, 0.84, 0.65))
    hud.add_child(label)
    var hint := Label.new()
    hint.text = "ИССЛЕДУЙТЕ ДОРОГУ  •  НАЙДИТЕ ТОПЛИВО"
    hint.position = Vector2(24, 48)
    hint.add_theme_font_size_override("font_size", 14)
    hint.add_theme_color_override("font_color", Color(0.82, 0.80, 0.72))
    hud.add_child(hint)
    var sprint := Button.new()
    sprint.text = "БЕГ"
    sprint.position = Vector2(0, 0)
    sprint.size = Vector2(104, 64)
    sprint.anchor_left = 1.0
    sprint.anchor_right = 1.0
    sprint.anchor_top = 1.0
    sprint.anchor_bottom = 1.0
    sprint.offset_left = -132
    sprint.offset_right = -28
    sprint.offset_top = -100
    sprint.offset_bottom = -36
    sprint.add_theme_font_size_override("font_size", 18)
    sprint.button_down.connect(func(): sprint_touch = true)
    sprint.button_up.connect(func(): sprint_touch = false)
    hud.add_child(sprint)
    var center := Label.new()
    center.text = "+"
    center.set_anchors_preset(Control.PRESET_CENTER)
    center.position = Vector2(-8, -20)
    center.add_theme_font_size_override("font_size", 30)
    center.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
    hud.add_child(center)

func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.42 and event.position.y > get_viewport().get_visible_rect().size.y * 0.48 and joystick_touch == -1:
                joystick_touch = event.index
                joystick_origin = event.position
                joystick_vector = Vector2.ZERO
            elif event.position.x > get_viewport().get_visible_rect().size.x * 0.42 and look_touch == -1:
                look_touch = event.index
        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                joystick_vector = Vector2.ZERO
            if event.index == look_touch:
                look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == joystick_touch:
            var delta := event.position - joystick_origin
            joystick_vector = (delta / 90.0).limit_length(1.0)
        elif event.index == look_touch:
            _look(event.relative)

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
    else:
        velocity.y = 0.0
    move_and_slide()
