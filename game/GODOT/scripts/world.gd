extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var ground_mat: StandardMaterial3D
var road_mat: StandardMaterial3D
var concrete_mat: StandardMaterial3D
var rust_mat: StandardMaterial3D
var wall_mat: StandardMaterial3D
var grass_mat: StandardMaterial3D
var glass_mat: StandardMaterial3D
var metal_mat: StandardMaterial3D
var sign_mat: StandardMaterial3D

func _ready() -> void:
    _make_materials()
    _build_landscape()
    _build_road()
    _build_gate()
    _build_gas_station()
    _build_house()
    _build_abandoned_car()
    _spawn_player()
    _build_sky_and_lighting()

func _mat(color: Color, rough: float = 0.9, metal: float = 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = rough
    m.metallic = metal
    return m

func _make_materials() -> void:
    ground_mat = _mat(Color(0.39, 0.34, 0.22))
    road_mat = _mat(Color(0.105, 0.105, 0.095))
    concrete_mat = _mat(Color(0.36, 0.35, 0.31))
    rust_mat = _mat(Color(0.25, 0.14, 0.09), 0.82, 0.35)
    wall_mat = _mat(Color(0.52, 0.43, 0.30))
    grass_mat = _mat(Color(0.30, 0.31, 0.19))
    glass_mat = _mat(Color(0.055, 0.12, 0.15), 0.22, 0.35)
    metal_mat = _mat(Color(0.34, 0.32, 0.27), 0.42, 0.72)
    sign_mat = _mat(Color(0.68, 0.12, 0.055), 0.55, 0.15)

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, solid: bool = false) -> Node3D:
    var holder: Node3D
    if solid:
        holder = StaticBody3D.new()
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        holder.add_child(collision)
    else:
        holder = Node3D.new()
    holder.position = pos
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    mesh_node.material_override = material
    holder.add_child(mesh_node)
    parent.add_child(holder)
    return holder

func _build_landscape() -> void:
    _box(self, Vector3(700, 1, 700), Vector3(0, -0.65, -120), ground_mat, true)
    var rng := RandomNumberGenerator.new()
    rng.seed = 73421
    for i in range(300):
        var x := rng.randf_range(-220.0, 220.0)
        var z := rng.randf_range(-360.0, 180.0)
        if absf(x) < 14.0:
            continue
        var tuft := MeshInstance3D.new()
        var mesh := SphereMesh.new()
        mesh.radius = 0.55
        mesh.height = 1.1
        tuft.mesh = mesh
        tuft.position = Vector3(x, 0.0, z)
        tuft.scale = Vector3(rng.randf_range(0.7, 1.8), rng.randf_range(0.35, 0.9), rng.randf_range(0.7, 1.8))
        tuft.material_override = grass_mat
        add_child(tuft)
    for i in range(12):
        var x := -180.0 + float(i) * 32.0
        _box(self, Vector3(2.2, 1.2, 2.2), Vector3(x, 0.3, -95.0 - float(i % 3) * 18.0), _mat(Color(0.31, 0.29, 0.22)), false)

func _build_road() -> void:
    _box(self, Vector3(13, 0.18, 620), Vector3(0, -0.02, -135), road_mat, false)
    _box(self, Vector3(0.22, 0.03, 620), Vector3(-6.0, 0.09, -135), _mat(Color(0.78, 0.68, 0.43)), false)
    _box(self, Vector3(0.22, 0.03, 620), Vector3(6.0, 0.09, -135), _mat(Color(0.78, 0.68, 0.43)), false)
    for z in range(-430, 180, 18):
        _box(self, Vector3(0.18, 0.025, 7.0), Vector3(0, 0.09, float(z)), _mat(Color(0.82, 0.78, 0.63)), false)

func _build_gate() -> void:
    _box(self, Vector3(1.0, 8.0, 1.0), Vector3(-7.0, 4.0, -42.0), rust_mat, true)
    _box(self, Vector3(1.0, 8.0, 1.0), Vector3(7.0, 4.0, -42.0), rust_mat, true)
    _box(self, Vector3(15.0, 1.0, 1.0), Vector3(0, 8.0, -42.0), rust_mat, true)
    _box(self, Vector3(13.5, 4.5, 0.45), Vector3(0, 2.3, -42.0), _mat(Color(0.16, 0.18, 0.16)), true)
    _box(self, Vector3(11.0, 0.12, 0.08), Vector3(0, 3.2, -41.72), _mat(Color(0.78, 0.12, 0.07)), false)
    _box(self, Vector3(8.0, 0.12, 0.08), Vector3(0, 2.4, -41.72), _mat(Color(0.78, 0.12, 0.07)), false)
    _box(self, Vector3(10.0, 0.08, 0.08), Vector3(0, 1.6, -41.72), _mat(Color(0.78, 0.12, 0.07)), false)
    _box(self, Vector3(13.0, 0.06, 0.2), Vector3(0, 9.0, -42.0), _mat(Color(0.8, 0.08, 0.04)), false)

func _build_gas_station() -> void:
    # Wide concrete forecourt and layered station building.
    _box(self, Vector3(34, 0.38, 29), Vector3(24, -0.02, -69), concrete_mat, true)
    _box(self, Vector3(20, 7.2, 15), Vector3(24, 3.8, -79), wall_mat, true)
    _box(self, Vector3(22, 0.45, 16.5), Vector3(24, 7.55, -79), metal_mat, false)
    # Front entrance and shop windows.
    _box(self, Vector3(3.0, 3.7, 0.18), Vector3(24, 2.05, -71.38), metal_mat, false)
    _box(self, Vector3(2.35, 3.0, 0.12), Vector3(24, 2.0, -71.25), glass_mat, false)
    for x in [18.0, 30.0]:
        _box(self, Vector3(5.0, 2.7, 0.16), Vector3(x, 4.15, -71.35), glass_mat, false)
        _box(self, Vector3(5.25, 0.16, 0.22), Vector3(x, 5.58, -71.25), metal_mat, false)
        _box(self, Vector3(0.16, 2.85, 0.22), Vector3(x - 2.58, 4.15, -71.25), metal_mat, false)
        _box(self, Vector3(0.16, 2.85, 0.22), Vector3(x + 2.58, 4.15, -71.25), metal_mat, false)
    _box(self, Vector3(13.0, 0.85, 0.28), Vector3(24, 6.35, -71.25), sign_mat, false)
    _box(self, Vector3(11.0, 0.12, 0.08), Vector3(24, 6.38, -71.05), _mat(Color(1.0, 0.83, 0.54), 0.4), false)
    # Large canopy and four steel supports.
    _box(self, Vector3(31, 0.65, 14), Vector3(24, 6.5, -55), sign_mat, false)
    _box(self, Vector3(30, 0.18, 13), Vector3(24, 6.12, -55), metal_mat, false)
    for x in [11.0, 37.0]:
        for z in [-60.0, -50.0]:
            _box(self, Vector3(0.55, 6.0, 0.55), Vector3(x, 3.0, z), metal_mat, true)
            _box(self, Vector3(0.8, 0.22, 0.8), Vector3(x, 5.8, z), sign_mat, false)
    # Three complete fuel pumps with displays and hoses.
    for x in [17.0, 24.0, 31.0]:
        _box(self, Vector3(2.0, 0.28, 1.8), Vector3(x, 0.32, -55), metal_mat, true)
        _box(self, Vector3(1.35, 2.7, 1.0), Vector3(x, 1.78, -55), _mat(Color(0.72, 0.69, 0.59), 0.5, 0.25), true)
        _box(self, Vector3(0.92, 0.62, 0.08), Vector3(x, 2.35, -54.47), glass_mat, false)
        _box(self, Vector3(0.72, 0.12, 0.09), Vector3(x, 1.78, -54.45), sign_mat, false)
        _box(self, Vector3(0.12, 1.25, 0.12), Vector3(x + 0.76, 1.65, -55.0), metal_mat, false)
        _box(self, Vector3(0.12, 0.65, 0.12), Vector3(x + 0.76, 1.15, -54.4), _mat(Color(0.035, 0.035, 0.03)), false)
    # Exterior warm lamps.
    for x in [15.0, 33.0]:
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(x, 5.7, -68.5)
        lamp.light_color = Color(1.0, 0.72, 0.42)
        lamp.light_energy = 0.7
        lamp.omni_range = 9.0
        add_child(lamp)
        _box(self, Vector3(0.9, 0.16, 0.45), Vector3(x, 5.65, -68.5), _mat(Color(1.0, 0.78, 0.48), 0.3), false)

func _build_house() -> void:
    _box(self, Vector3(15, 6, 12), Vector3(-27, 3, -68), wall_mat, true)
    _box(self, Vector3(17, 1, 14), Vector3(-27, 6.5, -68), rust_mat, false)
    _box(self, Vector3(3.0, 3.5, 0.18), Vector3(-27, 2.0, -61.85), _mat(Color(0.15, 0.12, 0.09)), false)
    _box(self, Vector3(3.0, 2.0, 0.2), Vector3(-32, 3.8, -61.8), _mat(Color(0.12, 0.18, 0.20)), false)
    _box(self, Vector3(3.0, 2.0, 0.2), Vector3(-22, 3.8, -61.8), _mat(Color(0.12, 0.18, 0.20)), false)

func _build_abandoned_car() -> void:
    var car := Node3D.new()
    car.position = Vector3(-11, 0, -25)
    car.rotation.y = -0.22
    add_child(car)
    _box(car, Vector3(5.2, 1.2, 2.5), Vector3(0, 1.0, 0), _mat(Color(0.20, 0.23, 0.22), 0.7, 0.25), true)
    _box(car, Vector3(2.8, 1.0, 2.1), Vector3(-0.15, 2.0, 0), _mat(Color(0.10, 0.15, 0.17), 0.25, 0.25), false)
    for x in [-1.7, 1.7]:
        for z in [-1.3, 1.3]:
            var wheel := MeshInstance3D.new()
            var mesh := CylinderMesh.new()
            mesh.top_radius = 0.52
            mesh.bottom_radius = 0.52
            mesh.height = 0.32
            wheel.mesh = mesh
            wheel.rotation.z = PI * 0.5
            wheel.position = Vector3(x, 0.55, z)
            wheel.material_override = _mat(Color(0.035, 0.035, 0.03))
            car.add_child(wheel)

func _build_sky_and_lighting() -> void:
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.22, 0.32, 0.43)
    sky_mat.sky_horizon_color = Color(0.72, 0.64, 0.49)
    sky_mat.ground_bottom_color = Color(0.19, 0.18, 0.13)
    sky_mat.ground_horizon_color = Color(0.54, 0.47, 0.34)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.68, 0.66, 0.58)
    env.ambient_light_energy = 0.8
    env.fog_enabled = true
    env.fog_light_color = Color(0.67, 0.61, 0.49)
    env.fog_density = 0.00125
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.ambient_light_sky_contribution = 0.35
    var world_env := WorldEnvironment.new()
    world_env.environment = env
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-38, -28, 0)
    sun.light_color = Color(1.0, 0.82, 0.62)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 85.0
    sun.shadow_bias = 0.08
    add_child(sun)

func _spawn_player() -> void:
    var player := CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.2, 12)
    player.set_script(PLAYER_SCRIPT)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.36
    capsule.height = 1.8
    collision.shape = capsule
    player.add_child(collision)
    var pivot := Node3D.new()
    pivot.name = "CameraPivot"
    pivot.position = Vector3(0, 0.55, 0)
    player.add_child(pivot)
    var camera := Camera3D.new()
    camera.name = "Camera3D"
    camera.current = true
    camera.fov = 78.0
    pivot.add_child(camera)
    add_child(player)
