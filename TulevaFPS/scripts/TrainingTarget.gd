extends StaticBody3D
var health := 100
var range_owner: Node

func _ready() -> void:
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.7
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.85
    add_child(collision)
    var body := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.38
    mesh.height = 1.7
    body.mesh = mesh
    body.position.y = 0.85
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("d84b43")
    body.material_override = material
    add_child(body)
    var head := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.25
    sphere.height = 0.5
    head.mesh = sphere
    head.position.y = 1.85
    head.material_override = material
    add_child(head)
    range_owner = get_parent()

func take_damage(amount: int, _attacker: Node) -> void:
    health -= amount
    if health <= 0:
        health = 100
        if range_owner and range_owner.has_method("register_hit"):
            range_owner.register_hit()
