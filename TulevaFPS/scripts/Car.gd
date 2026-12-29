extends CharacterBody3D
class_name Car

var hp := 300
var speed := 0.0
var driver: Player
var camera: Camera3D

func _ready() -> void:
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.35, 1.35, 4.5)
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.65
    add_child(collision)

    var paint := _mat(Color("b94a3f"), 0.38, 0.05)
    var dark_paint := _mat(Color("762e29"), 0.48)
    var glass := _mat(Color("263f4a"), 0.18, 0.0)
    var rubber := _mat(Color("17191b"), 0.92)
    var alloy := _mat(Color("aeb5b7"), 0.32, 0.65)
    var black := _mat(Color("202426"), 0.75)
    var chrome := _mat(Color("c4c7c2"), 0.25, 0.7)
    var headlamp := _mat(Color("fff0bd"), 0.22, 0.0, true)
    var tail_lamp := _mat(Color("a51e20"), 0.28, 0.0, true)

    # Main body, hood, trunk and bumpers.
    _part(Vector3(0, 0.48, 0), Vector3(2.2, 0.72, 4.25), paint)
    _part(Vector3(0, 0.82, -1.35), Vector3(2.12, 0.16, 1.25), paint)
    _part(Vector3(0, 0.82, 1.48), Vector3(2.12, 0.16, 0.85), paint)
    _part(Vector3(0, 0.30, -2.17), Vector3(2.18, 0.24, 0.18), black)
    _part(Vector3(0, 0.30, 2.17), Vector3(2.18, 0.24, 0.18), black)
    _part(Vector3(0, 0.42, -2.27), Vector3(1.75, 0.10, 0.08), chrome)
    _part(Vector3(0, 0.48, -2.285), Vector3(0.75, 0.22, 0.035), black)

    # Cabin and glass panels.
    _part(Vector3(0, 1.12, 0.02), Vector3(1.82, 0.78, 2.18), dark_paint)
    _part(Vector3(0, 1.16, -1.105), Vector3(1.52, 0.55, 0.035), glass)
    _part(Vector3(0, 1.16, 1.125), Vector3(1.52, 0.55, 0.035), glass)
    for side in [-1.0, 1.0]:
        _part(Vector3(side * 0.925, 1.16, -0.48), Vector3(0.035, 0.52, 0.82), glass)
        _part(Vector3(side * 0.925, 1.16, 0.52), Vector3(0.035, 0.52, 0.82), glass)
        _part(Vector3(side * 0.94, 1.12, 0.02), Vector3(0.07, 0.72, 0.09), paint)
        _part(Vector3(side * 0.96, 0.73, -0.05), Vector3(0.07, 0.06, 0.34), chrome)
        _part(Vector3(side * 1.04, 1.27, -0.82), Vector3(0.25, 0.16, 0.20), black)
        _part(Vector3(side * 1.17, 1.30, -0.82), Vector3(0.035, 0.11, 0.13), glass)
        _part(Vector3(side * 1.105, 0.64, 0.18), Vector3(0.035, 0.06, 0.38), dark_paint)
        _part(Vector3(side * 1.115, 0.78, 0.68), Vector3(0.035, 0.07, 0.28), chrome)

    # Four detailed wheels with alloy hubs and brake discs.
    for side in [-1.0, 1.0]:
        for axle in [-1.0, 1.0]:
            _wheel(Vector3(side * 1.08, 0.40, axle * 1.38), rubber, alloy, black)

    # Headlights, indicators, rear lights and exhaust.
    for side in [-1.0, 1.0]:
        _part(Vector3(side * 0.76, 0.68, -2.19), Vector3(0.42, 0.24, 0.08), chrome)
        _part(Vector3(side * 0.76, 0.68, -2.24), Vector3(0.34, 0.16, 0.035), headlamp)
        _part(Vector3(side * 0.91, 0.54, -2.245), Vector3(0.12, 0.08, 0.035), _mat(Color("e8a44c"), 0.3, 0.0, true))
        _part(Vector3(side * 0.78, 0.68, 2.19), Vector3(0.36, 0.25, 0.07), tail_lamp)
        _part(Vector3(side * 0.78, 0.53, 2.20), Vector3(0.30, 0.07, 0.06), _mat(Color("fff0dc"), 0.3, 0.0, true))
    _part(Vector3(0.72, 0.20, 2.20), Vector3(0.18, 0.10, 0.12), chrome)
    _part(Vector3(-0.72, 0.20, 2.20), Vector3(0.18, 0.10, 0.12), chrome)

    # Door seams, handles, wipers and number plates.
    for side in [-1.0, 1.0]:
        _part(Vector3(side * 1.112, 0.76, -0.30), Vector3(0.025, 0.025, 0.22), chrome)
        _part(Vector3(side * 1.112, 0.76, 0.86), Vector3(0.025, 0.025, 0.22), chrome)
        _part(Vector3(side * 0.43, 0.91, -1.96), Vector3(0.36, 0.025, 0.045), black)
    _part(Vector3(0, 0.49, -2.30), Vector3(0.62, 0.16, 0.035), chrome)
    _part(Vector3(0, 0.50, 2.24), Vector3(0.62, 0.16, 0.035), chrome)

    camera = Camera3D.new()
    camera.position = Vector3(0, 3.0, 6.2)
    camera.current = false
    add_child(camera)

func _physics_process(delta: float) -> void:
    if driver == null:
        velocity = Vector3.ZERO
        return
    var throttle := Input.get_axis("move_backward", "move_forward")
    var steer := Input.get_axis("move_left", "move_right")
    speed = move_toward(speed, throttle * 17.0, 12.0 * delta)
    if Input.is_action_pressed("handbrake"):
        speed = move_toward(speed, 0.0, 20.0 * delta)
    rotate_y(-steer * speed * 0.025 * delta)
    velocity = -global_transform.basis.z * speed
    velocity.y -= 18.0 * delta
    move_and_slide()

func set_driver(p: Player) -> void:
    driver = p
    camera.current = true

func clear_driver() -> void:
    driver = null
    camera.current = false

func damage(amount: int) -> void:
    hp = maxi(0, hp - amount)
    if hp == 0:
        hp = 300
        global_position = Vector3(4, 0.8, 3)
        speed = 0

func _mat(color: Color, roughness: float = 0.8, metallic: float = 0.0, emission: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    if emission:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 0.35
    return material

func _part(pos: Vector3, size: Vector3, material: Material) -> void:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material
    mesh.position = pos
    add_child(mesh)

func _wheel(pos: Vector3, tire: Material, alloy: Material, dark: Material) -> void:
    var wheel := MeshInstance3D.new()
    var tire_mesh := CylinderMesh.new()
    tire_mesh.top_radius = 0.40
    tire_mesh.bottom_radius = 0.40
    tire_mesh.height = 0.25
    tire_mesh.radial_segments = 20
    wheel.mesh = tire_mesh
    wheel.material_override = tire
    wheel.position = pos
    wheel.rotation.z = PI * 0.5
    add_child(wheel)

    var hub := MeshInstance3D.new()
    var hub_mesh := CylinderMesh.new()
    hub_mesh.top_radius = 0.235
    hub_mesh.bottom_radius = 0.235
    hub_mesh.height = 0.27
    hub_mesh.radial_segments = 16
    hub.mesh = hub_mesh
    hub.material_override = alloy
    hub.position = pos
    hub.rotation.z = PI * 0.5
    add_child(hub)

    var center := MeshInstance3D.new()
    var center_mesh := CylinderMesh.new()
    center_mesh.top_radius = 0.075
    center_mesh.bottom_radius = 0.075
    center_mesh.height = 0.29
    center.mesh = center_mesh
    center.material_override = dark
    center.position = pos
    center.rotation.z = PI * 0.5
    add_child(center)
