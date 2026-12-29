extends Node3D

func _ready() -> void:
    var grass := _mat(Color("526f45"))
    var asphalt := _mat(Color("30363c"))
    var road_line := _mat(Color("e5e1cb"))
    var wall_a := _mat(Color("b7a88a"))
    var wall_b := _mat(Color("8e9a91"))
    var roof := _mat(Color("45494d"))
    var glass := _mat(Color("527482"), 0.55)
    var trunk := _mat(Color("514033"))
    var leaves := _mat(Color("315b3b"))
    var rock := _mat(Color("77776d"))
    _box(Vector3(0,-0.5,0),Vector3(180,1,180),grass,true)
    # Main asphalt roads and painted center/edge lines.
    _box(Vector3(0,0.04,0),Vector3(14,0.12,180),asphalt,false)
    _box(Vector3(0,0.05,0),Vector3(180,0.12,14),asphalt,false)
    for z in range(-82,83,12):
        _box(Vector3(0,0.115,z),Vector3(0.22,0.025,6),road_line,false)
    for x in range(-82,83,12):
        _box(Vector3(x,0.115,0),Vector3(6,0.025,0.22),road_line,false)
    # Low-poly rolling hills around the town.
    for i in range(18):
        var angle := float(i) * TAU / 18.0
        var distance := 72.0 + float(i % 3) * 7.0
        var hill := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 1.0
        sphere.height = 2.0
        hill.mesh = sphere
        hill.scale = Vector3(18.0, 7.0 + float(i % 4) * 2.0, 23.0)
        hill.position = Vector3(cos(angle)*distance, 3.0, sin(angle)*distance)
        hill.material_override = _mat(Color("657b4d") if i % 2 == 0 else Color("806f53"))
        add_child(hill)
    for i in range(-3,4):
        if i == 0:
            continue
        _house(Vector3(-27 if i % 2 == 0 else 27,0,i*17),wall_a if i%2==0 else wall_b,roof,glass)
        _house(Vector3(i*17,0,-27 if i % 2 == 0 else 27),wall_b if i%2==0 else wall_a,roof,glass)
    # Tree clusters and roadside rocks.
    for i in range(46):
        var x := float(((i*37)%150)-75)
        var z := float(((i*61)%150)-75)
        if absf(x) < 11.0 or absf(z) < 11.0:
            continue
        _tree(Vector3(x,0,z),trunk,leaves,0.8+float(i%4)*0.12)
    for i in range(24):
        var x := float(((i*19)%120)-60)
        var z := float(((i*31)%120)-60)
        if absf(x)<10.0 or absf(z)<10.0:
            continue
        _box(Vector3(x,0.4,z),Vector3(1.2,0.8,1.0),rock,false)

func _mat(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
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

func _house(pos: Vector3, walls: Material, roof: Material, glass: Material) -> void:
    _box(pos + Vector3(0,2.0,0),Vector3(10,4.0,9),walls,true)
    _box(pos + Vector3(0,4.2,0),Vector3(10.8,0.45,9.8),roof,false)
    for side in [-1.0,1.0]:
        _box(pos+Vector3(side*2.6,2.4,4.56),Vector3(1.8,1.35,0.08),glass,false)
        _box(pos+Vector3(side*2.6,2.4,-4.56),Vector3(1.8,1.35,0.08),glass,false)
    _box(pos+Vector3(0,1.0,4.56),Vector3(1.3,2.0,0.08),_mat(Color("594b3d")),false)

func _tree(pos: Vector3, trunk: Material, leaves: Material, scale_factor: float) -> void:
    _box(pos+Vector3(0,1.4*scale_factor,0),Vector3(0.55,2.8,0.55)*scale_factor,trunk,false)
    var crown := MeshInstance3D.new()
    var cone := PrismMesh.new()
    cone.size = Vector3(4.0,4.2,4.0)*scale_factor
    crown.mesh = cone
    crown.position = pos+Vector3(0,4.0*scale_factor,0)
    crown.material_override = leaves
    add_child(crown)
