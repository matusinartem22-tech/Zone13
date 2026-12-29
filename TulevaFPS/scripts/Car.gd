extends CharacterBody3D
class_name Car
var hp := 300
var speed := 0.0
var driver: Player
var camera: Camera3D

func _ready() -> void:
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.2,1.1,4.2)
    var collision := CollisionShape3D.new()
    collision.shape = shape
    add_child(collision)
    _part(Vector3(0,0.35,0),Vector3(2.1,0.65,4.0),Color("b94a3f"))
    _part(Vector3(0,1.0,-0.25),Vector3(1.75,0.75,2.1),Color("4c7784"))
    camera = Camera3D.new()
    camera.position = Vector3(0,3,6)
    camera.current = false
    add_child(camera)

func _physics_process(delta: float) -> void:
    if driver == null:
        velocity = Vector3.ZERO
        return
    var throttle := Input.get_axis("move_backward","move_forward")
    var steer := Input.get_axis("move_left","move_right")
    speed = move_toward(speed,throttle*17.0,12.0*delta)
    if Input.is_action_pressed("handbrake"):
        speed = move_toward(speed,0.0,20.0*delta)
    rotate_y(-steer*speed*0.025*delta)
    velocity = -global_transform.basis.z*speed
    velocity.y -= 18.0*delta
    move_and_slide()

func set_driver(p: Player) -> void:
    driver = p
    camera.current = true

func clear_driver() -> void:
    driver = null
    camera.current = false

func damage(amount: int) -> void:
    hp = maxi(0,hp-amount)
    if hp == 0:
        hp = 300
        global_position = Vector3(4,0.8,3)
        speed = 0

func _part(pos: Vector3,size: Vector3,color: Color) -> void:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh.material_override = material
    mesh.position = pos
    add_child(mesh)
