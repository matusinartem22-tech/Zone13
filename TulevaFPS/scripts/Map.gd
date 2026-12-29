extends Node3D

func _ready() -> void:
    var grass := _mat(Color("718b60"))
    var asphalt := _mat(Color("343a40"))
    var walls := _mat(Color("c7b99b"))
    var roof := _mat(Color("765047"))
    _box(Vector3(0,-0.3,0), Vector3(100,0.6,100), grass, true)
    _box(Vector3(0,0.02,0), Vector3(13,0.08,100), asphalt, false)
    _box(Vector3(0,0.03,0), Vector3(100,0.08,13), asphalt, false)
    for i in range(-2,3):
        if i == 0:
            continue
        _house(Vector3(-25 if i % 2 == 0 else 25,0,i*15), walls, roof)
        _house(Vector3(i*15,0,-25 if i % 2 == 0 else 25), walls, roof)
    for z in [-39.0,39.0]:
        _box(Vector3(0,0.2,z),Vector3(22,0.4,10),_mat(Color("5a626b")),true)

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    return m

func _box(pos: Vector3, size: Vector3, material: Material, solid: bool) -> void:
    var body: Node3D = StaticBody3D.new() if solid else Node3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material
    body.add_child(mesh)
    if solid:
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        body.add_child(collision)
    add_child(body)

func _house(pos: Vector3, walls: Material, roof: Material) -> void:
    _box(pos + Vector3(0,2.2,0), Vector3(10,4.4,9), walls, true)
    _box(pos + Vector3(0,4.65,0), Vector3(10.5,0.5,9.5), roof, false)
