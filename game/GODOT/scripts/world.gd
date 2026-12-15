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
var wood_mat: StandardMaterial3D
var tire_mat: StandardMaterial3D

func _ready() -> void:
    _make_materials()
    _build_landscape()
    _build_road()
    _build_gate()
    _spawn_random_locations()
    _build_drivable_car()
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
    wood_mat = _mat(Color(0.24, 0.17, 0.11), 0.92)
    tire_mat = _mat(Color(0.025, 0.026, 0.024), 0.96)

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, solid: bool = false) -> Node3D:
    var holder: Node3D = StaticBody3D.new() if solid else Node3D.new()
    if solid:
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        holder.add_child(collision)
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
    _box(self, Vector3(1200, 1, 1400), Vector3(0, -0.65, -480), ground_mat, true)
    var rng := RandomNumberGenerator.new()
    rng.seed = 73421
    for i in range(420):
        var x := rng.randf_range(-410.0, 410.0)
        var z := rng.randf_range(-1180.0, 180.0)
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
        _box(self, Vector3(2.2, 1.2, 2.2), Vector3(x, 0.3, -95.0 - float(i % 3) * 18.0), _mat(Color(0.31, 0.29, 0.22)))

func _build_road() -> void:
    _box(self, Vector3(13, 0.18, 1250), Vector3(0, -0.02, -445), road_mat)
    _box(self, Vector3(0.22, 0.03, 1250), Vector3(-6.0, 0.09, -135), _mat(Color(0.78, 0.68, 0.43)))
    _box(self, Vector3(0.22, 0.03, 620), Vector3(6.0, 0.09, -135), _mat(Color(0.78, 0.68, 0.43)))
    for z in range(-1070, 180, 18):
        _box(self, Vector3(0.18, 0.025, 7.0), Vector3(0, 0.09, float(z)), _mat(Color(0.82, 0.78, 0.63)))

func _build_gate() -> void:
    # The checkpoint is deliberately open: only side pillars and the overhead beam remain.
    _box(self, Vector3(1.0, 8.0, 1.0), Vector3(-7.0, 4.0, -42.0), rust_mat, true)
    _box(self, Vector3(1.0, 8.0, 1.0), Vector3(7.0, 4.0, -42.0), rust_mat, true)
    _box(self, Vector3(15.0, 1.0, 1.0), Vector3(0, 8.0, -42.0), rust_mat, true)
    _box(self, Vector3(13.0, 0.12, 0.12), Vector3(0, 6.7, -41.42), sign_mat)
    _box(self, Vector3(13.0, 0.06, 0.2), Vector3(0, 9.0, -42.0), sign_mat)
    # Open gate leaves folded back beside the pillars.
    for side in [-1.0, 1.0]:
        var leaf := _box(self, Vector3(0.18, 4.5, 2.2), Vector3(side * 6.0, 2.3, -40.0), metal_mat)
        leaf.rotation.y = side * 0.55

func _spawn_random_locations() -> void:
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    var station_slots := [-330.0, -780.0, -1050.0]
    var house_slots := [-190.0, -410.0, -630.0, -850.0, -1070.0]
    # One roadside fuel stop and two houses per run, at shuffled road intervals.
    var station_z: float = station_slots[rng.randi_range(0, station_slots.size() - 1)]
    var station_side: float = -1.0 if rng.randf() < 0.5 else 1.0
    _build_gas_station(Vector3(station_side * 23.0, 0.0, station_z))
    var chosen: Array = []
    while chosen.size() < 3:
        var idx := rng.randi_range(0, house_slots.size() - 1)
        if not chosen.has(idx) and absf(house_slots[idx] - station_z) > 75.0:
            chosen.append(idx)
    for idx in chosen:
        var side: float = -1.0 if rng.randf() < 0.5 else 1.0
        _build_house(Vector3(side * rng.randf_range(25.0, 34.0), 0.0, house_slots[idx]), int(rng.randi_range(0, 2)))

func _build_gas_station(origin: Vector3) -> void:
    var site := Node3D.new()
    site.position = origin
    add_child(site)
    # Forecourt and shop shell with a real walk-through doorway.
    _box(site, Vector3(34, 0.38, 29), Vector3(0, -0.02, 0), concrete_mat, true)
    _box(site, Vector3(20, 0.35, 15), Vector3(0, 0.2, -10), concrete_mat)
    _box(site, Vector3(20, 7.2, 0.55), Vector3(0, 3.8, -17.2), wall_mat, true)
    _box(site, Vector3(0.55, 7.2, 15), Vector3(-9.72, 3.8, -10), wall_mat, true)
    _box(site, Vector3(0.55, 7.2, 15), Vector3(9.72, 3.8, -10), wall_mat, true)
    # Front wall split around a 2.5m entrance.
    _box(site, Vector3(8.7, 7.2, 0.55), Vector3(-5.65, 3.8, -2.8), wall_mat, true)
    _box(site, Vector3(8.7, 7.2, 0.55), Vector3(5.65, 3.8, -2.8), wall_mat, true)
    _box(site, Vector3(2.6, 2.2, 0.55), Vector3(0, 6.3, -2.8), wall_mat, true)
    _box(site, Vector3(20.8, 0.55, 16.0), Vector3(0, 7.55, -10), metal_mat)
    _box(site, Vector3(2.2, 0.18, 0.16), Vector3(0, 4.85, -2.42), sign_mat)
    # Door frame and open door leaf (door stands ajar, leaving the opening clear).
    for x in [-1.35, 1.35]:
        _box(site, Vector3(0.16, 3.2, 0.22), Vector3(x, 1.8, -2.45), metal_mat)
    var shop_door := _box(site, Vector3(2.1, 3.0, 0.12), Vector3(-1.3, 1.65, -2.8), wood_mat)
    shop_door.rotation.y = PI * 0.5
    # Interior floor, back counter, shelves and ceiling lights.
    _box(site, Vector3(18.8, 0.18, 13.8), Vector3(0, 0.12, -10), concrete_mat, true)
    _box(site, Vector3(7.5, 1.1, 1.0), Vector3(-4.8, 1.0, -15.0), wood_mat, true)
    for x in [-8.0, -5.0, 5.0, 8.0]:
        _box(site, Vector3(0.18, 3.2, 0.35), Vector3(x, 2.0, -14.5), metal_mat)
    for x in [-5.0, 0.0, 5.0]:
        var light := OmniLight3D.new()
        light.position = Vector3(x, 5.7, -10)
        light.light_color = Color(1.0, 0.78, 0.52)
        light.light_energy = 0.55
        light.omni_range = 7.0
        site.add_child(light)
    # Canopy, steel supports, pumps with displays and hoses.
    _box(site, Vector3(31, 0.65, 14), Vector3(0, 6.5, 14), sign_mat)
    _box(site, Vector3(30, 0.18, 13), Vector3(0, 6.12, 14), metal_mat)
    for x in [-13.0, 13.0]:
        for z in [9.0, 19.0]:
            _box(site, Vector3(0.55, 6.0, 0.55), Vector3(x, 3.0, z), metal_mat, true)
    for x in [-7.0, 0.0, 7.0]:
        _box(site, Vector3(2.0, 0.28, 1.8), Vector3(x, 0.32, 14), metal_mat, true)
        _box(site, Vector3(1.35, 2.7, 1.0), Vector3(x, 1.78, 14), _mat(Color(0.72, 0.69, 0.59), 0.5, 0.25), true)
        _box(site, Vector3(0.92, 0.62, 0.08), Vector3(x, 2.35, 14.53), glass_mat)
        _box(site, Vector3(0.12, 1.25, 0.12), Vector3(x + 0.76, 1.65, 14), metal_mat)
        var hose := MeshInstance3D.new()
        var hose_mesh := TorusMesh.new()
        hose_mesh.inner_radius = 0.045
        hose_mesh.outer_radius = 0.075
        hose.mesh = hose_mesh
        hose.position = Vector3(x + 0.8, 1.0, 14.45)
        hose.material_override = tire_mat
        site.add_child(hose)
    _box(site, Vector3(12.0, 0.5, 0.6), Vector3(0, 8.0, 21.3), sign_mat)
    _box(site, Vector3(10.0, 0.12, 0.08), Vector3(0, 8.02, 21.0), _mat(Color(1.0, 0.83, 0.54), 0.4))

func _build_house(origin: Vector3, variant: int) -> void:
    var house := Node3D.new()
    var wall_colors := [Color(0.60, 0.48, 0.34), Color(0.43, 0.48, 0.43), Color(0.58, 0.40, 0.32)]
    var roof_colors := [Color(0.25, 0.18, 0.13), Color(0.19, 0.24, 0.24), Color(0.34, 0.22, 0.16)]
    var interior_colors := [Color(0.28, 0.20, 0.13), Color(0.20, 0.23, 0.20), Color(0.31, 0.25, 0.19)]
    var house_wall := _mat(wall_colors[variant], 0.94)
    var house_roof := _mat(roof_colors[variant], 0.82, 0.12)
    var house_wood := _mat(interior_colors[variant], 0.9)
    var house_glass := _mat([Color(0.08, 0.15, 0.17), Color(0.12, 0.16, 0.12), Color(0.18, 0.11, 0.08)][variant], 0.25, 0.2)
    house.position = origin
    add_child(house)
    # A small abandoned roadside house, built around an accessible doorway.
    _box(house, Vector3(15, 0.3, 12), Vector3(0, 0.15, -5), concrete_mat, true)
    _box(house, Vector3(15, 5.8, 0.5), Vector3(0, 3.0, -11), house_wall, true)
    _box(house, Vector3(0.5, 5.8, 12), Vector3(-7.25, 3.0, -5), house_wall, true)
    _box(house, Vector3(0.5, 5.8, 12), Vector3(7.25, 3.0, -5), house_wall, true)
    _box(house, Vector3(5.6, 5.8, 0.5), Vector3(-4.7, 3.0, 1), house_wall, true)
    _box(house, Vector3(5.6, 5.8, 0.5), Vector3(4.7, 3.0, 1), house_wall, true)
    _box(house, Vector3(2.8, 2.0, 0.5), Vector3(0, 4.9, 1), house_wall, true)
    # Classic Dead Rails-style pitched wooden roof with deep overhang.
    var roof_left := _box(house, Vector3(16.2, 0.38, 7.8), Vector3(0, 6.75, -8.0), house_roof)
    roof_left.rotation.x = -0.39
    var roof_right := _box(house, Vector3(16.2, 0.38, 7.8), Vector3(0, 6.75, -2.0), house_roof)
    roof_right.rotation.x = 0.39
    _box(house, Vector3(0.42, 0.42, 12.5), Vector3(0, 8.15, -5.0), house_wood)
    # Weathered horizontal timber courses on the front and side walls.
    for y in [0.72, 1.22, 1.72, 2.22, 2.72, 3.22, 3.72, 4.22, 4.72, 5.22]:
        _box(house, Vector3(14.9, 0.10, 0.13), Vector3(0, y, 1.31), house_wood)
    for side in [-1.0, 1.0]:
        for y in [0.75, 1.35, 1.95, 2.55, 3.15, 3.75, 4.35, 4.95]:
            _box(house, Vector3(0.13, 0.12, 11.6), Vector3(side * 7.31, y, -5.0), house_wood)
        _box(house, Vector3(0.28, 6.2, 0.28), Vector3(side * 7.22, 3.1, 1.12), house_wood)
    # Covered frontier porch, posts, railing and rough wooden steps.
    _box(house, Vector3(17.2, 0.32, 3.8), Vector3(0, 0.38, 3.05), house_wood, true)
    _box(house, Vector3(17.8, 0.24, 4.2), Vector3(0, 6.05, 3.05), house_roof)
    for x in [-7.8, -4.0, 4.0, 7.8]:
        _box(house, Vector3(0.24, 5.45, 0.24), Vector3(x, 3.25, 4.55), house_wood, true)
    _box(house, Vector3(17.0, 0.22, 0.22), Vector3(0, 1.0, 4.55), house_wood)
    for x in [-1.5, 0.0, 1.5]:
        _box(house, Vector3(1.35, 0.28, 1.15), Vector3(x, 0.20, 5.5), house_wood, true)
    # Chimney and old stovepipe.
    _box(house, Vector3(1.35, 3.0, 1.35), Vector3(5.2, 7.15, -8.7), concrete_mat)
    _box(house, Vector3(1.65, 0.22, 1.65), Vector3(5.2, 8.72, -8.7), house_wood)
    var house_door := _box(house, Vector3(2.1, 3.5, 0.18), Vector3(-1.9, 1.9, 1.0), house_wood)
    house_door.rotation.y = PI * 0.5
    _box(house, Vector3(3.2, 0.18, 0.2), Vector3(0, 5.95, 1.2), house_wood)
    # Interior floor, partition and furniture silhouettes.
    _box(house, Vector3(14.2, 0.16, 11.2), Vector3(0, 0.32, -5), concrete_mat, true)
    _box(house, Vector3(0.18, 2.8, 5.0), Vector3(-2.2, 1.8, -7.5), house_wood)
    _box(house, Vector3(3.6, 0.65, 1.6), Vector3(3.0, 0.7, -8.0), house_wood, true)
    # A more complete abandoned home interior: sleeping area, kitchen and storage.
    _box(house, Vector3(3.4, 0.42, 2.1), Vector3(-4.6, 0.48, -8.4), house_wood, true)
    _box(house, Vector3(3.0, 0.18, 1.8), Vector3(-4.6, 0.78, -8.4), _mat(Color(0.38, 0.31, 0.23)))
    _box(house, Vector3(0.18, 1.2, 1.8), Vector3(-6.0, 1.05, -8.4), house_wood, true)
    _box(house, Vector3(2.8, 1.25, 0.75), Vector3(4.8, 0.9, -4.0), house_wood, true)
    _box(house, Vector3(2.9, 0.12, 0.82), Vector3(4.8, 1.58, -4.0), metal_mat)
    # Furniture layout differs between the three abandoned house types.
    if variant == 1:
        _box(house, Vector3(3.2, 0.75, 1.1), Vector3(4.5, 0.65, -7.2), house_wood, true)
        _box(house, Vector3(1.2, 1.8, 0.9), Vector3(-5.0, 1.0, -4.0), house_roof, true)
    elif variant == 2:
        _box(house, Vector3(3.8, 0.8, 1.0), Vector3(4.4, 0.7, -7.0), house_wood, true)
        _box(house, Vector3(1.4, 1.5, 0.7), Vector3(-5.0, 0.9, -4.0), metal_mat, true)
        _box(house, Vector3(2.0, 0.18, 1.2), Vector3(0.0, 0.55, -3.2), house_roof)
    # Dining table and two chairs.
    _box(house, Vector3(2.2, 0.14, 1.35), Vector3(0.0, 1.15, -3.4), house_wood, true)
    for x in [-1.25, 1.25]:
        _box(house, Vector3(0.65, 0.16, 0.65), Vector3(x, 0.62, -3.4), house_wood, true)
        _box(house, Vector3(0.65, 0.9, 0.14), Vector3(x, 1.05, -3.7), house_wood, true)
    # Kitchen counter, sink and upper cupboards.
    _box(house, Vector3(4.6, 0.95, 0.8), Vector3(0.0, 0.85, -10.0), house_wood, true)
    _box(house, Vector3(1.0, 0.12, 0.62), Vector3(-1.1, 1.38, -10.0), metal_mat)
    _box(house, Vector3(1.4, 1.15, 0.55), Vector3(2.0, 3.4, -10.15), house_wood, true)
    _box(house, Vector3(1.4, 1.15, 0.55), Vector3(4.0, 3.4, -10.15), house_wood, true)
    # Rug and scattered storage boxes add depth without blocking the entrance.
    _box(house, Vector3(4.2, 0.035, 2.6), Vector3(0.0, 0.43, -6.1), _mat(Color(0.27, 0.20, 0.15)))
    _box(house, Vector3(0.9, 0.75, 0.9), Vector3(-5.6, 0.7, -3.0), house_roof, true)
    for x in [-4.7, 4.7]:
        # Deep-set western windows with dark frames, crossbars and wooden shutters.
        _box(house, Vector3(2.5, 1.8, 0.16), Vector3(x, 3.6, 1.28), house_glass)
        for dx in [-1.34, 1.34]:
            _box(house, Vector3(0.16, 2.15, 0.22), Vector3(x + dx, 3.6, 1.38), house_wood)
        for wy in [2.62, 4.58]:
            _box(house, Vector3(2.82, 0.16, 0.22), Vector3(x, wy, 1.38), house_wood)
        _box(house, Vector3(2.5, 0.12, 0.24), Vector3(x, 3.6, 1.40), house_wood)
        _box(house, Vector3(0.12, 1.8, 0.24), Vector3(x, 3.6, 1.40), house_wood)
        for side in [-1.0, 1.0]:
            _box(house, Vector3(0.55, 1.9, 0.18), Vector3(x + side * 1.55, 3.6, 1.30), house_wood)
            _box(house, Vector3(0.58, 0.12, 0.2), Vector3(x + side * 1.55, 3.6, 1.42), metal_mat)
    # Door frame, porch lantern and a weathered hanging sign.
    for x in [-3.05, -0.75]:
        _box(house, Vector3(0.18, 3.7, 0.24), Vector3(x, 1.95, 1.42), house_wood)
    _box(house, Vector3(2.5, 0.20, 0.28), Vector3(-1.9, 3.82, 1.42), house_wood)
    _box(house, Vector3(1.5, 0.9, 0.16), Vector3(0.0, 5.1, 1.52), house_roof)
    _box(house, Vector3(0.16, 1.0, 0.16), Vector3(0.0, 5.85, 1.5), house_wood)
    for x in [-4.5, 4.5]:
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(x, 4.8, -5)
        lamp.light_color = Color(1.0, 0.72, 0.48)
        lamp.light_energy = 0.22
        lamp.omni_range = 5.0
        house.add_child(lamp)

func _car_box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)
    return node

func _car_sphere(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 1.0
    mesh.height = 2.0
    mesh.radial_segments = 24
    mesh.rings = 12
    node.mesh = mesh
    node.scale = size * 0.5
    node.position = pos
    node.material_override = material
    parent.add_child(node)
    return node

func _build_drivable_car() -> void:
    var car := CharacterBody3D.new()
    car.name = "DrivableCar"
    car.position = Vector3(-11, 0, -25)
    car.rotation.y = -0.22
    car.set_script(load("res://scripts/car.gd"))
    car.add_to_group("drivable_vehicle")
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(4.8, 1.8, 2.35)
    collision.shape = shape
    collision.position = Vector3(0, 1.0, 0)
    car.add_child(collision)
    add_child(car)

    var paint := _mat(Color(0.24, 0.31, 0.27), 0.30, 0.52)
    var paint_dark := _mat(Color(0.075, 0.10, 0.085), 0.42, 0.32)
    var black := _mat(Color(0.018, 0.022, 0.020), 0.88)
    var rubber := _mat(Color(0.012, 0.014, 0.013), 0.98)
    var glass := _mat(Color(0.045, 0.105, 0.13, 0.72), 0.12, 0.38)
    glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.cull_mode = BaseMaterial3D.CULL_DISABLED
    var chrome := _mat(Color(0.55, 0.57, 0.52), 0.23, 0.84)
    var headlamp := _mat(Color(1.0, 0.84, 0.60), 0.18, 0.12)
    var taillamp := _mat(Color(0.72, 0.025, 0.012), 0.24, 0.08)
    var leather := _mat(Color(0.13, 0.085, 0.055), 0.88)
    var bed_mat := _mat(Color(0.105, 0.13, 0.12), 0.75, 0.22)

    # Pickup chassis, rounded front fenders and distinct rear bed.
    _car_sphere(car, Vector3(4.65, 0.88, 2.24), Vector3(0, 0.88, 0.0), paint)
    _car_box(car, Vector3(2.8, 0.48, 2.08), Vector3(0, 1.10, -0.58), paint)
    _car_sphere(car, Vector3(2.35, 0.62, 2.18), Vector3(0, 1.15, -1.48), paint)
    _car_sphere(car, Vector3(2.15, 0.58, 2.14), Vector3(0, 1.12, 1.53), paint)

    # Two-door crew-style cab, windshield and rear cab window.
    _car_box(car, Vector3(1.96, 0.16, 1.88), Vector3(0, 2.12, -0.13), paint_dark)
    _car_sphere(car, Vector3(1.96, 0.43, 1.78), Vector3(0, 2.02, -0.12), paint)
    _car_box(car, Vector3(2.05, 0.16, 1.96), Vector3(0, 2.34, -0.12), paint)
    var windshield := _car_box(car, Vector3(1.72, 0.72, 0.07), Vector3(0, 1.98, -0.91), glass)
    windshield.rotation.x = -0.34
    var back_window := _car_box(car, Vector3(1.62, 0.53, 0.07), Vector3(0, 1.99, 0.78), glass)
    back_window.rotation.x = 0.12
    for side in [-1.0, 1.0]:
        _car_box(car, Vector3(0.06, 0.62, 0.78), Vector3(side * 1.01, 1.99, -0.36), glass)
        _car_box(car, Vector3(0.06, 0.62, 0.78), Vector3(side * 1.01, 1.99, 0.48), glass)
        for z in [-0.91, 0.80]:
            var pillar := _car_box(car, Vector3(0.12, 0.86, 0.13), Vector3(side * 1.02, 1.98, z), paint_dark)
            pillar.rotation.x = -0.10
        _car_box(car, Vector3(0.07, 0.64, 0.10), Vector3(side * 1.02, 1.98, 0.02), paint_dark)
        _car_box(car, Vector3(0.035, 0.58, 1.12), Vector3(side * 1.13, 1.12, -0.08), paint_dark)
        _car_box(car, Vector3(0.12, 0.09, 0.24), Vector3(side * 1.17, 1.42, -0.48), chrome)
        _car_box(car, Vector3(0.23, 0.14, 0.42), Vector3(side * 1.28, 1.91, -0.82), paint_dark)
        _car_box(car, Vector3(0.18, 0.09, 0.24), Vector3(side * 1.31, 1.96, -0.82), glass)
        _car_box(car, Vector3(0.18, 0.14, 1.40), Vector3(side * 1.18, 0.56, -0.05), chrome)

    # Open cargo bed: floor, inner liner, raised sidewalls and tailgate.
    _car_box(car, Vector3(1.88, 0.12, 1.70), Vector3(0, 1.24, 1.30), bed_mat)
    _car_box(car, Vector3(1.90, 0.10, 1.76), Vector3(0, 1.31, 1.30), paint_dark)
    _car_box(car, Vector3(0.13, 0.52, 1.82), Vector3(-0.96, 1.52, 1.28), paint)
    _car_box(car, Vector3(0.13, 0.52, 1.82), Vector3(0.96, 1.52, 1.28), paint)
    _car_box(car, Vector3(1.90, 0.52, 0.14), Vector3(0, 1.52, 2.12), paint)
    _car_box(car, Vector3(1.90, 0.12, 0.12), Vector3(0, 1.80, 1.28), chrome)
    # Bed ribs and tie-down hooks make the cargo area readable from above.
    for z in [0.62, 0.88, 1.14, 1.40, 1.66, 1.92]:
        _car_box(car, Vector3(1.62, 0.025, 0.045), Vector3(0, 1.39, z), chrome)
    for x in [-0.82, 0.82]:
        _car_box(car, Vector3(0.12, 0.08, 0.12), Vector3(x, 1.82, 0.55), chrome)
        _car_box(car, Vector3(0.12, 0.08, 0.12), Vector3(x, 1.82, 1.95), chrome)

    # Off-road tyres, dark arch surrounds and metallic hubs.
    for x in [-1.58, 1.58]:
        for z in [-1.34, 1.34]:
            var arch := MeshInstance3D.new()
            var arch_mesh := TorusMesh.new()
            arch_mesh.inner_radius = 0.54
            arch_mesh.outer_radius = 0.66
            arch.mesh = arch_mesh
            arch.rotation.x = PI * 0.5
            arch.position = Vector3(x, 0.66, z)
            arch.scale = Vector3(1.0, 0.78, 0.72)
            arch.material_override = paint_dark
            car.add_child(arch)
            var wheel := MeshInstance3D.new()
            wheel.name = "Wheel_%s_%s" % [str(x), str(z)]
            var wm := CylinderMesh.new()
            wm.top_radius = 0.57
            wm.bottom_radius = 0.57
            wm.height = 0.38
            wm.radial_segments = 24
            wheel.mesh = wm
            wheel.rotation.z = PI * 0.5
            wheel.position = Vector3(x, 0.64, z)
            wheel.material_override = rubber
            car.add_child(wheel)
            for tread_i in range(12):
                var a := TAU * float(tread_i) / 12.0
                var tread := _car_box(car, Vector3(0.38, 0.13, 0.12), Vector3(x + signf(x) * 0.20, 0.64 + sin(a) * 0.51, z + cos(a) * 0.51), rubber)
                tread.rotation.x = a
            var hub := MeshInstance3D.new()
            var hm := CylinderMesh.new()
            hm.top_radius = 0.28
            hm.bottom_radius = 0.28
            hm.height = 0.41
            hub.mesh = hm
            hub.rotation.z = PI * 0.5
            hub.position = Vector3(x + signf(x) * 0.22, 0.64, z)
            hub.material_override = chrome
            car.add_child(hub)

    # Front grille, headlights, heavy bumper and rear lights.
    _car_box(car, Vector3(1.32, 0.48, 0.12), Vector3(0, 1.06, -2.18), black)
    for y in [0.90, 1.02, 1.14, 1.26]:
        _car_box(car, Vector3(1.16, 0.035, 0.04), Vector3(0, y, -2.24), chrome)
    for x in [-1.52, 1.52]:
        _car_box(car, Vector3(0.48, 0.31, 0.12), Vector3(x, 1.47, -1.98), headlamp)
        _car_box(car, Vector3(0.34, 0.22, 0.12), Vector3(x, 1.28, 2.02), taillamp)
    _car_box(car, Vector3(2.28, 0.20, 0.20), Vector3(0, 0.67, -2.22), paint_dark)
    _car_box(car, Vector3(2.38, 0.12, 0.22), Vector3(0, 0.59, -2.29), chrome)
    _car_box(car, Vector3(2.22, 0.18, 0.18), Vector3(0, 0.66, 2.20), paint_dark)
    _car_box(car, Vector3(0.10, 0.18, 0.10), Vector3(-0.82, 0.55, -2.30), chrome)
    _car_box(car, Vector3(0.10, 0.18, 0.10), Vector3(0.82, 0.55, -2.30), chrome)

    # Interior: two seats, dashboard, centre console and steering wheel.
    _car_box(car, Vector3(1.78, 0.24, 0.46), Vector3(0, 1.56, -0.78), black)
    _car_box(car, Vector3(0.46, 0.18, 0.06), Vector3(-0.48, 1.72, -1.02), glass)
    for x in [-0.48, 0.48]:
        _car_box(car, Vector3(0.66, 0.16, 0.64), Vector3(x, 1.16, 0.22), leather)
        _car_box(car, Vector3(0.66, 0.72, 0.16), Vector3(x, 1.56, 0.52), leather)
        _car_box(car, Vector3(0.38, 0.28, 0.14), Vector3(x, 1.98, 0.56), leather)
    _car_box(car, Vector3(0.30, 0.26, 0.62), Vector3(0, 1.30, 0.10), paint_dark)
    var steering := MeshInstance3D.new()
    var steering_mesh := TorusMesh.new()
    steering_mesh.inner_radius = 0.22
    steering_mesh.outer_radius = 0.28
    steering.mesh = steering_mesh
    steering.position = Vector3(-0.52, 1.53, -0.40)
    steering.material_override = chrome
    car.add_child(steering)
    _car_box(car, Vector3(0.10, 0.10, 0.10), Vector3(-0.52, 1.53, -0.40), paint_dark)

    # Roof rails, antenna, mirrors and a few practical cargo props.
    for x in [-0.78, 0.78]:
        _car_box(car, Vector3(0.07, 0.10, 1.42), Vector3(x, 2.45, -0.12), chrome)
    _car_box(car, Vector3(0.08, 0.08, 1.56), Vector3(0, 2.48, -0.12), paint_dark)
    var antenna := _car_box(car, Vector3(0.035, 0.52, 0.035), Vector3(0.78, 2.64, 0.58), paint_dark)
    antenna.rotation.z = -0.16
    _car_box(car, Vector3(0.62, 0.48, 0.55), Vector3(-0.38, 1.64, 1.12), _mat(Color(0.34, 0.22, 0.12), 0.92))
    _car_box(car, Vector3(0.52, 0.36, 0.48), Vector3(0.40, 1.58, 1.64), _mat(Color(0.18, 0.22, 0.20), 0.9))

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
    capsule.radius = 0.48
    capsule.height = 2.15
    collision.shape = capsule
    player.add_child(collision)
    # Visible first-person body silhouette and arms are kept below the camera.
    var torso := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.43
    torso_mesh.height = 1.45
    torso.mesh = torso_mesh
    torso.position = Vector3(0, -0.15, 0)
    torso.material_override = _mat(Color(0.16, 0.19, 0.18))
    player.add_child(torso)
    var pivot := Node3D.new()
    pivot.name = "CameraPivot"
    pivot.position = Vector3(0, 0.78, 0)
    player.add_child(pivot)
    var camera := Camera3D.new()
    camera.name = "Camera3D"
    camera.current = true
    camera.fov = 78.0
    pivot.add_child(camera)
    add_child(player)
