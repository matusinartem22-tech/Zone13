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
    pivot.add_child(camera)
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
        ammo = 30
        reserve = maxi(0,reserve-30)
    if Input.is_action_pressed("fire") and cooldown <= 0.0:
        _shoot()

func _shoot() -> void:
    if ammo <= 0:
        if training_mode:
            ammo = 30
        else:
            return
    ammo -= 1
    cooldown = 0.1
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
