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
var model: Node3D
var camera_pivot: Node3D
var weapon_sway := Vector2.ZERO
var weapon_recoil := 0.0
var walk_phase := 0.0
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
    model = Node3D.new()
    model.name = "CharacterModel"
    add_child(model)
    _build_character()
    model.visible = false
    camera_pivot = Node3D.new()
    camera_pivot.position.y = 1.55
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.current = true
    camera.fov = normal_fov
    camera_pivot.add_child(camera)
    _build_weapon()
    audio_player = AudioStreamPlayer.new()
    add_child(audio_player)
    # Capture the external mouse for FPS relative-look on desktop and Android.
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    get_viewport().gui_release_focus()
    get_window().focus_entered.connect(_recapture_mouse)

func _recapture_mouse() -> void:
    if not get_tree().paused:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
    # Handle relative mouse motion before UI controls can consume it.
    if event is InputEventMouseMotion and not in_car and not get_tree().paused:
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        _turn_camera(event.relative)
    elif event is InputEventMouseButton and event.pressed and not get_tree().paused:
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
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
    # Keep a locked relative mouse for PC-style aiming on Android with an external mouse.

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
    var sprinting := Input.is_action_pressed("sprint") and input_dir.length() > 0.1
    var speed := 10.0 if sprinting else SPEED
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
        _update_team_color()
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

func _process(delta: float) -> void:
    if not is_instance_valid(weapon_root) or in_car:
        return
    var planar_speed := Vector2(velocity.x, velocity.z).length()
    var moving := is_on_floor() and planar_speed > 0.4
    if moving:
        walk_phase += delta * (10.5 if planar_speed > SPEED + 0.5 else 7.0)
    else:
        walk_phase = lerpf(walk_phase, 0.0, minf(1.0, delta * 5.0))
    var move_amount := clampf(planar_speed / 10.0, 0.0, 1.0)
    var bob_y := sin(walk_phase * 2.0) * 0.022 * move_amount
    var bob_x := cos(walk_phase) * 0.014 * move_amount
    var sprinting_now := planar_speed > SPEED + 0.5
    var target_fov := (91.0 if sprinting_now else normal_fov) if not aiming else aim_fov
    camera.fov = lerpf(camera.fov, target_fov, minf(1.0, delta * 5.0))
    camera_pivot.position.y = lerpf(camera_pivot.position.y, 1.55 + bob_y * 0.7, minf(1.0, delta * 9.0))
    weapon_recoil = move_toward(weapon_recoil, 0.0, delta * 0.55)
    var target_pos := Vector3(0.18, -0.19, -0.48) if aiming else Vector3(0.34, -0.28, -0.58)
    target_pos += Vector3(bob_x, bob_y + weapon_recoil * 0.45, weapon_recoil)
    weapon_root.position = weapon_root.position.lerp(target_pos, minf(1.0, delta * 12.0))
    var target_rot := Vector3(-weapon_recoil * 0.7, -bob_x * 0.45, -bob_x * 0.8)
    weapon_root.rotation = weapon_root.rotation.lerp(target_rot, minf(1.0, delta * 10.0))

func _shoot() -> void:
    if ammo <= 0:
        if training_mode:
            ammo = 30
        else:
            return
    ammo -= 1
    cooldown = 0.105
    weapon_recoil = minf(weapon_recoil + (0.075 if aiming else 0.11), 0.22)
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


func switch_weapon(name: String) -> void:
    weapon = name
    ammo = 30 if name == "AK-47" else 25 if name == "MP5" else 30
    reserve = 120
    for child in weapon_root.get_children():
        child.queue_free()
    _build_weapon()

func _update_team_color() -> void:
    var shirt := Color("397bd1") if team == 2 else Color("d34a4a")
    for child in model.get_children():
        if child is MeshInstance3D and child.name.begins_with("Team"):
            var mat := StandardMaterial3D.new()
            mat.albedo_color = shirt
            child.material_override = mat

func _build_character() -> void:
    var uniform := StandardMaterial3D.new()
    uniform.albedo_color = Color("34443d")
    var pants := StandardMaterial3D.new()
    pants.albedo_color = Color("252d32")
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color("b98568")
    var boots := StandardMaterial3D.new()
    boots.albedo_color = Color("171b1c")
    _character_box("TeamTorso", Vector3(0,1.12,0), Vector3(0.58,0.72,0.30), uniform)
    _character_box("Head", Vector3(0,1.68,0), Vector3(0.30,0.34,0.30), skin)
    _character_box("Helmet", Vector3(0,1.88,0), Vector3(0.36,0.16,0.36), uniform)
    _character_box("LeftArm", Vector3(-0.39,1.12,-0.01), Vector3(0.20,0.65,0.22), uniform, Vector3(0,0,-0.12))
    _character_box("RightArm", Vector3(0.39,1.12,-0.01), Vector3(0.20,0.65,0.22), uniform, Vector3(0,0,0.12))
    _character_box("LeftLeg", Vector3(-0.16,0.48,0), Vector3(0.24,0.72,0.28), pants)
    _character_box("RightLeg", Vector3(0.16,0.48,0), Vector3(0.24,0.72,0.28), pants)
    _character_box("LeftBoot", Vector3(-0.16,0.10,-0.06), Vector3(0.27,0.18,0.40), boots)
    _character_box("RightBoot", Vector3(0.16,0.10,-0.06), Vector3(0.27,0.18,0.40), boots)

func _character_box(part_name: String, pos: Vector3, size: Vector3, material: Material, angles: Vector3 = Vector3.ZERO) -> void:
    var part := MeshInstance3D.new()
    part.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = size
    part.mesh = mesh
    part.position = pos
    part.rotation = angles
    part.material_override = material
    model.add_child(part)

func _build_weapon() -> void:
    weapon_root = Node3D.new()
    weapon_root.name = "FirstPersonWeapon"
    weapon_root.position = Vector3(0.34, -0.28, -0.58)
    camera.add_child(weapon_root)
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color("171c20")
    dark.metallic = 0.35
    dark.roughness = 0.48
    var metal := StandardMaterial3D.new()
    metal.albedo_color = Color("56616a")
    metal.metallic = 0.72
    metal.roughness = 0.32
    var polymer := StandardMaterial3D.new()
    polymer.albedo_color = Color("343b36")
    polymer.roughness = 0.78
    var accent := StandardMaterial3D.new()
    accent.albedo_color = Color("101416")
    accent.metallic = 0.55
    accent.roughness = 0.4

    # Per-weapon silhouette and furniture; shared detailed sights, rails and metal parts.
    var is_mp5 := weapon == "MP5"
    var is_m4 := weapon == "M4A1"
    var receiver_size := Vector3(0.17,0.18,0.49) if is_mp5 else Vector3(0.18,0.20,0.64)
    _weapon_box(Vector3(0,0,0), receiver_size, dark)
    _weapon_box(Vector3(0,0.11,0.02), Vector3(0.19,0.035,0.30), metal)
    _weapon_box(Vector3(0.095,0.025,0.0), Vector3(0.025,0.07,0.34), metal)
    _weapon_box(Vector3(-0.095,0.025,0.0), Vector3(0.025,0.07,0.34), metal)
    _weapon_box(Vector3(0,-0.02,0.05), Vector3(0.035,0.06,0.15), accent)
    _weapon_box(Vector3(0,0.02,-0.12), Vector3(0.08,0.025,0.06), metal)
    _weapon_box(Vector3(0,0.02,0.15), Vector3(0.08,0.025,0.06), metal)
    _weapon_box(Vector3(0,0.12,-0.28), Vector3(0.10,0.025,0.10), accent)
    _weapon_box(Vector3(0,0.13,0.25), Vector3(0.10,0.025,0.10), accent)
    _weapon_box(Vector3(0,0.015,-0.36), Vector3(0.15,0.16,0.32), polymer)
    _weapon_box(Vector3(0,-0.015,0.36), Vector3(0.16,0.18,0.30), polymer)
    if is_mp5:
        _weapon_box(Vector3(0,-0.01,-0.36), Vector3(0.15,0.16,0.22), dark)
        _weapon_box(Vector3(0,-0.12,0.02), Vector3(0.11,0.22,0.15), dark)
    elif is_m4:
        _weapon_box(Vector3(0,-0.02,-0.36), Vector3(0.16,0.18,0.25), polymer)
        _weapon_box(Vector3(0,0.0,0.49), Vector3(0.13,0.14,0.22), dark)
    _weapon_box(Vector3(0,-0.17,0.18), Vector3(0.115,0.29,0.18), polymer, Vector3(-0.18,0,0))
    _weapon_box(Vector3(0,-0.19,-0.12), Vector3(0.13,0.28,0.18), dark, Vector3(-0.12,0,0))
    _weapon_cylinder(Vector3(0,0.0,-0.61), 0.032, 0.48, metal)
    _weapon_cylinder(Vector3(0,0.0,-0.88), 0.043, 0.09, accent)
    _weapon_cylinder(Vector3(0,0.0,-0.94), 0.034, 0.035, metal)
    # Top rail and compact iron sight.
    _weapon_box(Vector3(0,0.125,-0.12), Vector3(0.09,0.035,0.62), metal)
    _weapon_box(Vector3(0,0.18,0.12), Vector3(0.055,0.07,0.07), dark)
    _weapon_box(Vector3(0,0.16,-0.57), Vector3(0.045,0.06,0.07), dark)
    # Magazine, textured side ribs and charging handle.
    _weapon_box(Vector3(0,-0.30,0.02), Vector3(0.12,0.32,0.17), dark, Vector3(-0.20,0,0))
    for rib in range(4):
        _weapon_box(Vector3(0.067,-0.22-float(rib)*0.045,0.02), Vector3(0.012,0.018,0.12), metal)
    _weapon_box(Vector3(0.105,0.035,0.10), Vector3(0.08,0.035,0.08), metal)
    # Foregrip and side accessory rail.
    _weapon_box(Vector3(0,-0.19,-0.42), Vector3(0.09,0.20,0.12), polymer, Vector3(-0.15,0,0))
    _weapon_box(Vector3(0.095,-0.01,-0.36), Vector3(0.035,0.07,0.28), metal)
    _weapon_box(Vector3(-0.095,-0.01,-0.36), Vector3(0.035,0.07,0.28), metal)

func _weapon_box(pos: Vector3, size: Vector3, material: Material, angles: Vector3 = Vector3.ZERO) -> void:
    var part := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    part.mesh = mesh
    part.position = pos
    part.rotation = angles
    part.material_override = material
    weapon_root.add_child(part)

func _weapon_cylinder(pos: Vector3, radius: float, length: float, material: Material) -> void:
    var part := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = length
    mesh.radial_segments = 12
    part.mesh = mesh
    part.position = pos
    part.rotation.x = PI / 2.0
    part.material_override = material
    weapon_root.add_child(part)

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
