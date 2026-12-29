extends CharacterBody3D
class_name Player
const SPEED := 7.0
const JUMP := 5.5
var health := 100
var team := 1
var nickname := "Player"
var car: Car
var in_car := false
var yaw := 0.0
var pitch := 0.0
var ammo := 30
var reserve := 120
var cooldown := 0.0
var camera: Camera3D
var model: MeshInstance3D
var weapon := "AK-47"
var training_mode := false
var android_device := false
var weapon_root: Node3D
var audio_player: AudioStreamPlayer
var aiming := false
var normal_fov := 78.0
var aim_fov := 48.0

func _ready() -> void:
    android_device = OS.has_feature("android")
    add_to_group("players")
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    var collision := CollisionShape3D.new()
    collision.shape = shape
    add_child(collision)
    model = MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    model.mesh = capsule
    model.position.y = 0.9
    add_child(model)
    var pivot := Node3D.new()
    pivot.position.y = 1.55
    add_child(pivot)
    camera = Camera3D.new()
    camera.current = true
    camera.fov = normal_fov
    pivot.add_child(camera)
    _build_weapon()
    audio_player = AudioStreamPlayer.new()
    add_child(audio_player)
    # Android keeps the pointer visible until an external mouse is clicked.
    # Desktop captures it immediately for conventional FPS controls.
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if android_device else Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and not in_car:
        if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            _turn_camera(event.relative)
    elif event is InputEventScreenDrag and not in_car:
        # Touch-drag on the right half of the screen looks around on phones/tablets.
        if event.position.x > get_viewport().get_visible_rect().size.x * 0.35:
            _turn_camera(event.relative)
    if event.is_action_pressed("aim"):
        _set_aim(true)
    elif event.is_action_released("aim"):
        _set_aim(false)
    if event.is_action_pressed("pause"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    # First click captures the external mouse on Android.
    if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        get_viewport().set_input_as_handled()

func _turn_camera(relative: Vector2) -> void:
    yaw -= relative.x * 0.003
    pitch = clampf(pitch - relative.y * 0.003, -1.4, 1.4)
    rotation.y = yaw
    camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
    cooldown = maxf(0.0, cooldown - delta)
    if Input.is_action_just_pressed("aim"):
        _set_aim(true)
    if Input.is_action_just_released("aim"):
        _set_aim(false)
    if in_car:
        if Input.is_action_just_pressed("interact"):
            exit_car()
        return
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = JUMP
    var input_dir := Input.get_vector("move_left","move_right","move_forward","move_backward")
    var direction := (transform.basis * Vector3(input_dir.x,0,input_dir.y)).normalized()
    var speed := 10.0 if Input.is_action_pressed("sprint") else SPEED
    velocity.x = move_toward(velocity.x,direction.x*speed,18.0*delta)
    velocity.z = move_toward(velocity.z,direction.z*speed,18.0*delta)
    move_and_slide()
    if Input.is_action_just_pressed("interact") and car and global_position.distance_to(car.global_position) < 4.0:
        in_car = true
        visible = false
        camera.current = false
        car.set_driver(self)
    if Input.is_action_just_pressed("change_team"):
        team = 2 if team == 1 else 1
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color("397bd1") if team == 2 else Color("d34a4a")
        model.material_override = mat
    if Input.is_action_just_pressed("reload"):
        if reserve > 0 and ammo < 30:
            var needed := 30 - ammo
            var loaded := mini(needed, reserve)
            ammo += loaded
            reserve -= loaded
            _play_tone(125, 0.16, 0.20, 0.08)
            await get_tree().create_timer(0.12).timeout
            _play_tone(210, 0.10, 0.16, 0.05)
    if Input.is_action_pressed("fire") and cooldown <= 0.0:
        _shoot()

func _shoot() -> void:
    if ammo <= 0:
        if training_mode:
            ammo = 30
        else:
            return
    ammo -= 1
    cooldown = 0.105
    _play_tone(68 if not aiming else 74, 0.13, 0.32, 0.20)
    var origin := camera.global_position
    var direction := -camera.global_transform.basis.z
    var query := PhysicsRayQueryParameters3D.create(origin,origin+direction*100.0)
    query.exclude = [self]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit and hit.collider.has_method("take_damage"):
        hit.collider.take_damage(25,self)

func take_damage(amount: int, attacker: Node) -> void:
    if attacker is Player and attacker != self and attacker.team == team:
        return
    health = maxi(0,health-amount)
    if health == 0:
        health = 100
        global_position = Vector3(0,1.2,8 if team == 1 else -8)

func exit_car() -> void:
    in_car = false
    visible = true
    camera.current = true
    global_position = car.global_position + car.global_transform.basis.x*2.0 + Vector3.UP
    car.clear_driver()

func start_training() -> void:
    training_mode = true
    ammo = 30
    reserve = 999
    health = 100
    global_position = Vector3(0, 1.2, 8)
    var range_node := get_tree().current_scene.get_node_or_null("TrainingRange")
    if range_node == null:
        range_node = preload("res://scripts/TrainingRange.gd").new()
        range_node.name = "TrainingRange"
        get_tree().current_scene.add_child(range_node)

func _set_aim(value: bool) -> void:
    if aiming == value:
        return
    aiming = value
    if camera:
        camera.fov = aim_fov if aiming else normal_fov
    if weapon_root:
        weapon_root.position = Vector3(0.18, -0.19, -0.48) if aiming else Vector3(0.34, -0.28, -0.58)
    _play_tone(520 if aiming else 360, 0.07, 0.10, 0.035)

func _build_weapon() -> void:
    weapon_root = Node3D.new()
    weapon_root.name = "FirstPersonWeapon"
    weapon_root.position = Vector3(0.34, -0.28, -0.58)
    camera.add_child(weapon_root)
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color("20262b")
    var metal := StandardMaterial3D.new()
    metal.albedo_color = Color("59636a")
    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(0.16, 0.17, 0.62)
    body.mesh = body_mesh
    body.material_override = dark
    weapon_root.add_child(body)
    var barrel := MeshInstance3D.new()
    var barrel_mesh := CylinderMesh.new()
    barrel_mesh.top_radius = 0.025
    barrel_mesh.bottom_radius = 0.03
    barrel_mesh.height = 0.34
    barrel.mesh = barrel_mesh
    barrel.rotation.x = PI / 2.0
    barrel.position.z = -0.43
    barrel.material_override = metal
    weapon_root.add_child(barrel)
    var grip := MeshInstance3D.new()
    var grip_mesh := BoxMesh.new()
    grip_mesh.size = Vector3(0.10, 0.24, 0.13)
    grip.mesh = grip_mesh
    grip.position = Vector3(0, -0.18, 0.10)
    grip.rotation.x = -0.22
    grip.material_override = dark
    weapon_root.add_child(grip)
    var sight := MeshInstance3D.new()
    var sight_mesh := BoxMesh.new()
    sight_mesh.size = Vector3(0.075, 0.055, 0.10)
    sight.mesh = sight_mesh
    sight.position = Vector3(0, 0.12, -0.10)
    sight.material_override = metal
    weapon_root.add_child(sight)

func _play_tone(frequency: float, duration: float, volume: float, noise: float = 0.0) -> void:
    var rate := 22050
    var count := int(rate * duration)
    var bytes := PackedByteArray()
    bytes.resize(count * 2)
    for i in range(count):
        var t := float(i) / rate
        var envelope := (1.0 - float(i) / count) * minf(1.0, float(i) / 30.0)
        var wave := sin(TAU * frequency * t) * 0.65 + sin(TAU * frequency * 1.51 * t) * 0.2
        wave += sin(TAU * (frequency * 4.0 + 90.0) * t) * noise
        var sample := int(clampf(wave * envelope * volume, -1.0, 1.0) * 32767.0)
        bytes.encode_s16(i * 2, sample)
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = rate
    stream.stereo = false
    stream.data = bytes
    audio_player.stream = stream
    audio_player.play()
