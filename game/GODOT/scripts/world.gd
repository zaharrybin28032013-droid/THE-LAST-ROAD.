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
    _box(self, Vector3(13, 0.18, 1250), Vector3(0, -0.02, -445), road_mat, true)
    _box(self, Vector3(0.22, 0.03, 1250), Vector3(-6.0, 0.09, -135), _mat(Color(0.78, 0.68, 0.43)))
    _box(self, Vector3(0.22, 0.03, 620), Vector3(6.0, 0.09, -135), _mat(Color(0.78, 0.68, 0.43)))
    for z in range(-1070, 180, 18):
        _box(self, Vector3(0.18, 0.025, 7.0), Vector3(0, 0.09, float(z)), _mat(Color(0.82, 0.78, 0.63)))

func _build_gate() -> void:
    # Monumental desert checkpoint with a walk-through arch and two enterable towers.
    var stone := _mat(Color(0.61, 0.53, 0.39), 0.94)
    var stone_light := _mat(Color(0.76, 0.66, 0.48), 0.88)
    var dark_stone := _mat(Color(0.31, 0.27, 0.21), 0.96)
    var trim := _mat(Color(0.42, 0.34, 0.24), 0.8)
    var warm_light := _mat(Color(1.0, 0.67, 0.31), 0.45, 0.1)

    # Central triumphal arch; the roadway stays fully open.
    for side in [-1.0, 1.0]:
        var x: float = side * 4.9
        _box(self, Vector3(2.0, 8.8, 2.2), Vector3(x, 4.4, -42.0), stone, true)
        _box(self, Vector3(2.45, 0.42, 2.65), Vector3(x, 1.15, -42.0), trim, true)
        _box(self, Vector3(2.35, 0.38, 2.55), Vector3(x, 7.95, -42.0), stone_light)
        _box(self, Vector3(0.95, 4.7, 0.12), Vector3(x, 4.25, -40.86), dark_stone)
        _box(self, Vector3(0.68, 4.35, 0.1), Vector3(x, 4.25, -40.77), stone_light)
        _box(self, Vector3(2.3, 0.22, 2.55), Vector3(x, 8.55, -42.0), trim)
    _box(self, Vector3(12.4, 1.65, 2.8), Vector3(0, 9.15, -42.0), stone, true)
    _box(self, Vector3(13.2, 0.42, 3.2), Vector3(0, 10.18, -42.0), stone_light)
    _box(self, Vector3(12.0, 0.28, 2.95), Vector3(0, 10.53, -42.0), trim)
    _box(self, Vector3(3.2, 0.55, 0.22), Vector3(0, 9.28, -40.48), dark_stone)
    var arch_title := Label3D.new()
    arch_title.text = "THE LAST ROAD"
    arch_title.font_size = 100
    arch_title.outline_size = 14
    arch_title.modulate = Color(0.96, 0.78, 0.49)
    arch_title.position = Vector3(0, 9.2, -40.32)
    arch_title.pixel_size = 0.006
    add_child(arch_title)

    # Side wings connect the arch visually to the towers.
    for side in [-1.0, 1.0]:
        _box(self, Vector3(2.8, 5.4, 1.0), Vector3(side * 8.25, 2.7, -42.0), stone, true)
        _box(self, Vector3(3.0, 0.35, 1.2), Vector3(side * 8.25, 5.5, -42.0), stone_light)
    _build_guard_tower(-11.8, stone, stone_light, dark_stone, trim, warm_light)
    _build_guard_tower(11.8, stone, stone_light, dark_stone, trim, warm_light)

func _build_guard_tower(x: float, stone: Material, stone_light: Material, dark_stone: Material, trim: Material, warm_light: Material) -> void:
    var tower := Node3D.new()
    tower.name = "EnterableGuardTower"
    tower.position = Vector3(x, 0.0, -42.0)
    add_child(tower)

    # Solid floor and three solid walls. Front wall has a clear 2.2m doorway.
    _box(tower, Vector3(6.2, 0.45, 6.2), Vector3(0, 0.22, 0), dark_stone, true)
    _box(tower, Vector3(6.2, 0.35, 6.2), Vector3(0, 0.58, 0), stone_light, true)
    _box(tower, Vector3(6.2, 10.8, 0.55), Vector3(0, 5.95, -2.82), stone, true)
    _box(tower, Vector3(0.55, 10.8, 6.2), Vector3(-2.82, 5.95, 0), stone, true)
    _box(tower, Vector3(0.55, 10.8, 6.2), Vector3(2.82, 5.95, 0), stone, true)
    _box(tower, Vector3(2.0, 10.8, 0.55), Vector3(-2.1, 5.95, 2.82), stone, true)
    _box(tower, Vector3(2.0, 10.8, 0.55), Vector3(2.1, 5.95, 2.82), stone, true)
    _box(tower, Vector3(2.25, 1.8, 0.55), Vector3(0, 10.45, 2.82), stone, true)

    # Cornice, battlements and narrow defensive slits.
    _box(tower, Vector3(6.7, 0.5, 6.7), Vector3(0, 11.35, 0), trim, true)
    _box(tower, Vector3(6.4, 0.3, 6.4), Vector3(0, 11.75, 0), stone_light)
    for bx in [-2.4, -0.8, 0.8, 2.4]:
        _box(tower, Vector3(0.65, 0.8, 0.65), Vector3(bx, 12.15, -2.5), stone, true)
        _box(tower, Vector3(0.65, 0.8, 0.65), Vector3(bx, 12.15, 2.5), stone, true)
    for wz in [-1.4, 0.0, 1.4]:
        _box(tower, Vector3(0.12, 1.5, 0.42), Vector3(-3.12, 7.2, wz), dark_stone)
        _box(tower, Vector3(0.12, 1.5, 0.42), Vector3(3.12, 7.2, wz), dark_stone)

    # Internal steps and a small upper landing.
    for step in range(7):
        _box(tower, Vector3(1.55, 0.28, 0.82), Vector3(-1.35, 0.78 + float(step) * 0.42, 1.65 - float(step) * 0.43), stone_light, true)
    _box(tower, Vector3(2.0, 0.35, 2.0), Vector3(-1.45, 3.75, -1.35), trim, true)

    var sconce := OmniLight3D.new()
    sconce.position = Vector3(0, 3.1, 2.45)
    sconce.light_color = Color(1.0, 0.65, 0.32)
    sconce.light_energy = 1.1
    sconce.omni_range = 8.0
    tower.add_child(sconce)
    _box(tower, Vector3(0.35, 0.8, 0.12), Vector3(0, 8.0, 3.13), warm_light)
    # Warning sign placed beside the tower entrance at eye level.
    _box(tower, Vector3(3.15, 1.15, 0.2), Vector3(0, 3.05, 3.13), dark_stone)
    var tower_label := Label3D.new()
    tower_label.text = "KEEP OUT"
    tower_label.font_size = 62
    tower_label.outline_size = 10
    tower_label.modulate = Color(1.0, 0.82, 0.56)
    tower_label.position = Vector3(0, 2.83, 3.245)
    tower_label.pixel_size = 0.0048
    tower.add_child(tower_label)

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
    # Distinctive roadside "DUST FUEL" identity and a more finished forecourt.
    _box(site, Vector3(12.8, 0.22, 0.24), Vector3(0, 8.55, 21.35), metal_mat)
    var station_name := Label3D.new()
    station_name.text = "DUST  FUEL"
    station_name.font_size = 112
    station_name.outline_size = 12
    station_name.modulate = Color(1.0, 0.78, 0.43)
    station_name.position = Vector3(0, 8.72, 21.52)
    station_name.rotation.y = PI
    station_name.pixel_size = 0.006
    site.add_child(station_name)
    # Warm floodlights under the canopy and at the shop entrance.
    for x in [-12.0, 12.0]:
        var flood := OmniLight3D.new()
        flood.position = Vector3(x, 5.85, 14.0)
        flood.light_color = Color(1.0, 0.72, 0.42)
        flood.light_energy = 1.6
        flood.omni_range = 13.0
        site.add_child(flood)
    # Concrete wheel stops, safety bollards and roadside clutter.
    for x in [-10.0, -3.5, 3.5, 10.0]:
        _box(site, Vector3(0.28, 0.9, 0.28), Vector3(x, 0.62, 3.0), sign_mat, true)
        _box(site, Vector3(0.34, 0.12, 0.34), Vector3(x, 1.12, 3.0), metal_mat)
    for x in [-15.0, 15.0]:
        var barrel := MeshInstance3D.new()
        var barrel_mesh := CylinderMesh.new()
        barrel_mesh.top_radius = 0.42
        barrel_mesh.bottom_radius = 0.48
        barrel_mesh.height = 1.15
        barrel.mesh = barrel_mesh
        barrel.position = Vector3(x, 0.78, -8.0)
        barrel.material_override = rust_mat
        site.add_child(barrel)
        for band_y in [0.42, 1.12]:
            _box(site, Vector3(0.98, 0.07, 0.98), Vector3(x, band_y, -8.0), metal_mat)
    # Lit price board facing traffic.
    _box(site, Vector3(2.4, 4.2, 0.3), Vector3(17.5, 2.1, -8.0), metal_mat, true)
    _box(site, Vector3(2.1, 1.15, 0.12), Vector3(17.5, 3.0, -7.78), sign_mat)
    var price_text := Label3D.new()
    price_text.text = "FUEL\nOPEN"
    price_text.font_size = 72
    price_text.outline_size = 10
    price_text.modulate = Color(1.0, 0.85, 0.57)
    price_text.position = Vector3(17.5, 3.0, -7.68)
    price_text.pixel_size = 0.004
    site.add_child(price_text)
    # Broad access apron joins the raised concrete forecourt to the roadside.
    _box(site, Vector3(8.0, 0.22, 28.0), Vector3(-20.0, -0.24, 0.0), concrete_mat)
    _box(site, Vector3(8.0, 0.22, 28.0), Vector3(20.0, -0.24, 0.0), concrete_mat)

func _measure_model(node: Node, parent_transform: Transform3D = Transform3D.IDENTITY) -> AABB:
    var current_transform := parent_transform
    if node is Node3D:
        current_transform = parent_transform * (node as Node3D).transform
    var result := AABB()
    var has_bounds := false
    if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
        result = (node as MeshInstance3D).mesh.get_aabb() * current_transform
        has_bounds = true
    for child in node.get_children():
        var child_bounds := _measure_model(child, current_transform)
        if child_bounds.size.length() > 0.001:
            result = child_bounds if not has_bounds else result.merge(child_bounds)
            has_bounds = true
    return result

func _fit_model(instance: Node3D, target_footprint: float, ground_y: float) -> void:
    # Fit using the transformed mesh bounds, then align the actual lowest vertex
    # to the terrain height. This avoids relying on the GLB origin/pivot.
    var initial_bounds := _measure_model(instance)
    if initial_bounds.size.length() < 0.001:
        return
    var footprint := maxf(initial_bounds.size.x, initial_bounds.size.z)
    if footprint < 0.001:
        return
    var factor := target_footprint / footprint
    instance.scale = Vector3.ONE * factor
    var fitted_bounds := _measure_model(instance)
    instance.position += Vector3(
        -(fitted_bounds.position.x + fitted_bounds.size.x * 0.5),
        ground_y - fitted_bounds.position.y,
        -(fitted_bounds.position.z + fitted_bounds.size.z * 0.5)
    )

func _build_house(origin: Vector3, variant: int) -> void:
    var packed := load("res://models/DeadRailsHouse.glb") as PackedScene
    if packed == null:
        push_warning("Dead Rails house model could not be loaded.")
        return
    var house := Node3D.new()
    house.name = "DeadRailsHouse"
    house.position = Vector3(origin.x, -0.15, origin.z)
    add_child(house)
    var model := packed.instantiate() as Node3D
    if model == null:
        house.queue_free()
        return
    house.add_child(model)
    _fit_model(model, 16.0, 0.0)
    # Slightly embed the visual foundation into the terrain to remove the floating look.
    model.position.y -= 0.10
    # A walkable foundation; the GLB remains visual so its doorway stays accessible.
    var floor_body := StaticBody3D.new()
    floor_body.position.y = -0.12
    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = Vector3(16.0, 0.24, 16.0)
    floor_collision.shape = floor_shape
    floor_body.add_child(floor_collision)
    house.add_child(floor_body)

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
    # Road surface is collidable; place the chassis directly on its top.
    # The pickup model's forward axis is local +X, aligned with world -Z.
    car.position = Vector3(-11, 0.07, -25)
    car.rotation.y = PI * 0.5
    car.set_script(load("res://scripts/car.gd"))
    car.add_to_group("drivable_vehicle")
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(4.8, 1.6, 2.35)
    collision.shape = shape
    collision.position = Vector3(0, 0.8, 0)
    car.add_child(collision)
    add_child(car)

    var packed := load("res://models/DeadRailsPickup.glb") as PackedScene
    if packed != null:
        var model := packed.instantiate() as Node3D
        if model != null:
            model.name = "DeadRailsPickupModel"
            car.add_child(model)
            _fit_model(model, 4.8, 0.0)
            # Let the wheels sit into the road slightly instead of appearing suspended.
            model.position.y -= 0.10
    else:
        push_warning("Dead Rails pickup model could not be loaded; vehicle will be invisible.")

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
