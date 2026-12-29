extends Node3D

func _ready() -> void:
    var grass := _mat(Color("526b43"), 1.0)
    var asphalt := _mat(Color("292f34"), 0.96)
    var road_line := _mat(Color("d8d5c6"), 0.8)
    var wall_a := _mat(Color("a99b83"), 0.92)
    var wall_b := _mat(Color("7f8b86"), 0.9)
    var wall_c := _mat(Color("887c70"), 0.95)
    var roof := _mat(Color("353b40"), 0.86)
    var glass := _mat(Color("294957"), 0.22)
    var glass_lit := _mat(Color("9aab9a"), 0.28)
    var trim := _mat(Color("d0c4aa"), 0.8)
    var trunk := _mat(Color("49372c"))
    var leaves := _mat(Color("294c32"), 1.0)
    var bush_mat := _mat(Color("3d6038"), 1.0)
    var rock := _mat(Color("696b66"), 1.0)
    var metal := _mat(Color("343b3e"), 0.7)

    _box(Vector3(0,-0.65,0), Vector3(220,1.3,220), grass, true)
    # Main roads, shoulders and lane markings.
    _box(Vector3(0,-0.02,0), Vector3(18,0.16,220), _mat(Color("77766b")), false)
    _box(Vector3(0,0.02,0), Vector3(13,0.18,220), asphalt, false)
    _box(Vector3(0,-0.02,0), Vector3(220,0.16,18), _mat(Color("77766b")), false)
    _box(Vector3(0,0.02,0), Vector3(220,0.18,13), asphalt, false)
    for z in range(-102,103,13):
        _box(Vector3(0,0.125,z), Vector3(0.18,0.025,5.5), road_line, false)
    for x in range(-102,103,13):
        _box(Vector3(x,0.125,0), Vector3(5.5,0.025,0.18), road_line, false)
    for side in [-1.0,1.0]:
        _box(Vector3(side*6.35,0.13,0), Vector3(0.12,0.035,220), road_line, false)
        _box(Vector3(0,0.13,side*6.35), Vector3(220,0.035,0.12), road_line, false)

    # Distant rolling terrain gives the skyline depth without heavy geometry.
    for i in range(24):
        var angle := float(i) * TAU / 24.0
        var distance := 83.0 + float(i % 4) * 7.0
        var hill := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 1.0
        sphere.height = 2.0
        sphere.radial_segments = 12
        sphere.rings = 6
        hill.mesh = sphere
        hill.scale = Vector3(22.0, 8.0 + float(i % 5) * 2.0, 28.0)
        hill.position = Vector3(cos(angle)*distance, 2.0, sin(angle)*distance)
        hill.material_override = _mat(Color("586d48") if i % 2 == 0 else Color("75674f"))
        add_child(hill)

    # Urban street grid: secondary streets, sidewalks, crossings and parking.
    var sidewalk := _mat(Color("aaa69a"), 0.95)
    var curb := _mat(Color("d0c9b8"), 0.9)
    var parking := _mat(Color("b9b5a8"), 0.9)
    for street in [-76.0,-38.0,38.0,76.0]:
        _box(Vector3(street,0.01,0),Vector3(9.0,0.18,220),asphalt,false)
        _box(Vector3(0,0.01,street),Vector3(220,0.18,9.0),asphalt,false)
        for z in range(-102,103,18):
            _box(Vector3(street,0.12,float(z)),Vector3(0.13,0.025,7.0),road_line,false)
        for x in range(-102,103,18):
            _box(Vector3(float(x),0.12,street),Vector3(7.0,0.025,0.13),road_line,false)
        for side in [-1.0,1.0]:
            _box(Vector3(street+side*5.4,0.12,0),Vector3(1.5,0.22,220),sidewalk,false)
            _box(Vector3(0,0.12,street+side*5.4),Vector3(220,0.22,1.5),sidewalk,false)
            _box(Vector3(street+side*4.65,0.20,0),Vector3(0.16,0.28,220),curb,false)
            _box(Vector3(0,0.20,street+side*4.65),Vector3(220,0.28,0.16),curb,false)

    # Zebra crossings at the main intersections.
    for crossing in [-76.0,-38.0,0.0,38.0,76.0]:
        for stripe in range(7):
            var offset := -3.6+float(stripe)*1.2
            _box(Vector3(offset,0.15,crossing),Vector3(0.65,0.035,5.0),road_line,false)
            _box(Vector3(crossing,0.15,offset),Vector3(5.0,0.035,0.65),road_line,false)

    # Blocks of mixed-use city buildings. Shops face the nearest street.
    var shop_wall := _mat(Color("c5b69a"))
    var apartment_wall := _mat(Color("8c9695"))
    var sign_red := _mat(Color("8b332c"))
    var sign_blue := _mat(Color("315b70"))
    var sign_green := _mat(Color("3d6544"))
    var shop_index := 0
    for bx in [-57.0,-19.0,19.0,57.0]:
        for bz in [-57.0,-19.0,19.0,57.0]:
            var shop_pos := Vector3(bx-7.0,0,bz-7.0)
            _shop(shop_pos,shop_wall,roof,glass,trim,sign_red if shop_index%3==0 else (sign_blue if shop_index%3==1 else sign_green),shop_index)
            var apartment_pos := Vector3(bx+7.0,0,bz+7.0)
            _apartment(apartment_pos,apartment_wall,roof,glass,glass_lit,trim,shop_index%2==0)
            shop_index += 1

    # Small parking lots, parking bays, bins and street furniture.
    for lot_x in [-57.0,-19.0,19.0,57.0]:
        for lot_z in [-57.0,-19.0,19.0,57.0]:
            _box(Vector3(lot_x,0.10,lot_z+13.0),Vector3(13.0,0.12,5.5),parking,false)
            for bay in range(3):
                _box(Vector3(lot_x-4.0+float(bay)*4.0,0.18,lot_z+13.0),Vector3(0.10,0.025,5.0),road_line,false)
            _box(Vector3(lot_x+8.0,0.65,lot_z+12.0),Vector3(0.8,1.2,0.8),metal,false)

    # Street lamps, utility poles and roadside vegetation.
    for z in range(-84,85,28):
        _street_lamp(Vector3(-9.0,0,float(z)), metal, glass_lit)
        _street_lamp(Vector3(9.0,0,float(z+12)), metal, glass_lit)
    for i in range(62):
        var x := float(((i*43)%190)-95)
        var z := float(((i*67)%190)-95)
        if absf(x) < 12.0 or absf(z) < 12.0:
            continue
        if i % 3 == 0:
            _tree(Vector3(x,0,z), trunk, leaves, 0.75+float(i%5)*0.10)
        else:
            _bush(Vector3(x,0,z), bush_mat, 0.7+float(i%4)*0.15)
    for i in range(28):
        var x := float(((i*23)%160)-80)
        var z := float(((i*37)%160)-80)
        if absf(x)<10.0 or absf(z)<10.0:
            continue
        _box(Vector3(x,0.28,z),Vector3(1.0+float(i%3)*0.3,0.55,0.8),rock,false)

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

func _house(pos: Vector3, walls: Material, roof: Material, glass: Material, glass_lit: Material, trim: Material, scale_factor: float) -> void:
    var w := 9.0*scale_factor
    var d := 8.0*scale_factor
    var h := 3.8*scale_factor
    _box(pos+Vector3(0,h*0.5,0),Vector3(w,h,d),walls,true)
    _box(pos+Vector3(0,h+0.12,0),Vector3(w+0.7,0.28,d+0.7),roof,false)
    _box(pos+Vector3(0,h+0.29,0),Vector3(w+0.25,0.08,d+0.25),trim,false)
    for side in [-1.0,1.0]:
        for level in range(2):
            var wy := (1.25+float(level)*1.55)*scale_factor
            var wx := side*2.35*scale_factor
            _box(pos+Vector3(wx,wy,d*0.5+0.035),Vector3(1.45,1.05,0.07)*scale_factor,trim,false)
            _box(pos+Vector3(wx,wy,d*0.5+0.08),Vector3(1.2,0.82,0.035)*scale_factor,glass if level == 0 else glass_lit,false)
            _box(pos+Vector3(wx,wy,-d*0.5-0.035),Vector3(1.45,1.05,0.07)*scale_factor,trim,false)
            _box(pos+Vector3(wx,wy,-d*0.5-0.08),Vector3(1.2,0.82,0.035)*scale_factor,glass,false)
    _box(pos+Vector3(0,1.0*scale_factor,d*0.5+0.05),Vector3(1.25,2.0,0.12)*scale_factor,_mat(Color("514638")),false)

func _tree(pos: Vector3, trunk: Material, leaves: Material, s: float) -> void:
    _box(pos+Vector3(0,1.25*s,0),Vector3(0.45,2.5,0.45)*s,trunk,false)
    for layer in range(3):
        var crown := MeshInstance3D.new()
        var cone := CylinderMesh.new()
        cone.top_radius = 0.05*s
        cone.bottom_radius = (1.65-float(layer)*0.35)*s
        cone.height = 2.0*s
        cone.radial_segments = 7
        crown.mesh = cone
        crown.position = pos+Vector3(0,(2.0+float(layer)*0.85)*s,0)
        crown.material_override = leaves
        add_child(crown)

func _bush(pos: Vector3, material: Material, s: float) -> void:
    var mesh := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 1.4
    sphere.radial_segments = 8
    sphere.rings = 4
    mesh.mesh = sphere
    mesh.scale = Vector3(1.2,0.65,0.9)*s
    mesh.position = pos+Vector3(0,0.5*s,0)
    mesh.material_override = material
    add_child(mesh)

func _street_lamp(pos: Vector3, metal: Material, lamp: Material) -> void:
    _box(pos+Vector3(0,3.0,0),Vector3(0.16,6.0,0.16),metal,false)
    _box(pos+Vector3(0.55,5.8,0),Vector3(1.25,0.14,0.14),metal,false)
    _box(pos+Vector3(1.05,5.65,0),Vector3(0.48,0.18,0.38),lamp,false)

func _shop(pos: Vector3, walls: Material, roof: Material, glass: Material, trim: Material, sign_mat: Material, index: int) -> void:
    var w := 12.0
    var d := 10.0
    var h := 5.2
    _box(pos+Vector3(0,h*0.5,0),Vector3(w,h,d),walls,true)
    _box(pos+Vector3(0,h+0.16,0),Vector3(w+0.8,0.32,d+0.8),roof,false)
    # Wide shopfront glazing, entrance and canopy on the street-facing side.
    _box(pos+Vector3(-3.0,2.0,-d*0.5-0.07),Vector3(4.0,2.7,0.12),trim,false)
    _box(pos+Vector3(-3.0,2.0,-d*0.5-0.14),Vector3(3.65,2.35,0.04),glass,false)
    _box(pos+Vector3(2.0,2.0,-d*0.5-0.07),Vector3(3.0,2.7,0.12),trim,false)
    _box(pos+Vector3(2.0,2.0,-d*0.5-0.14),Vector3(2.7,2.35,0.04),glass,false)
    _box(pos+Vector3(0.0,1.35,-d*0.5-0.16),Vector3(1.25,2.6,0.18),_mat(Color("4b4035")),false)
    _box(pos+Vector3(0,4.0,-d*0.5-0.30),Vector3(8.0,0.75,0.35),sign_mat,false)
    var sign := Label3D.new()
    sign.text = ["ПРОДУКТЫ","МАРКЕТ","АПТЕКА","КАФЕ","МАГАЗИН"][index%5]
    sign.font_size = 48
    sign.pixel_size = 0.012
    sign.position = pos+Vector3(0,4.0,-d*0.5-0.50)
    sign.modulate = Color("fff1cf")
    sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
    add_child(sign)
    _box(pos+Vector3(0,3.15,-d*0.5-0.42),Vector3(8.8,0.12,1.0),sign_mat,false)
    for side in [-1.0,1.0]:
        _box(pos+Vector3(side*5.1,2.6,-d*0.5-0.1),Vector3(0.12,3.5,0.12),trim,false)
    _box(pos+Vector3(0,5.3,0),Vector3(w+0.5,0.18,d+0.5),trim,false)

func _apartment(pos: Vector3, walls: Material, roof: Material, glass: Material, lit: Material, trim: Material, warm: bool) -> void:
    var w := 10.0
    var d := 9.0
    var h := 8.0
    _box(pos+Vector3(0,h*0.5,0),Vector3(w,h,d),walls,true)
    _box(pos+Vector3(0,h+0.15,0),Vector3(w+0.5,0.3,d+0.5),roof,false)
    for floor in range(3):
        for side in [-1.0,1.0]:
            var x := side*2.5
            var y := 1.5+float(floor)*2.25
            _box(pos+Vector3(x,y,-d*0.5-0.06),Vector3(1.55,1.25,0.12),trim,false)
            _box(pos+Vector3(x,y,-d*0.5-0.13),Vector3(1.3,1.0,0.04),lit if warm and floor==1 else glass,false)
            _box(pos+Vector3(x,y,d*0.5+0.06),Vector3(1.55,1.25,0.12),trim,false)
            _box(pos+Vector3(x,y,d*0.5+0.13),Vector3(1.3,1.0,0.04),glass,false)
    _box(pos+Vector3(0,1.1,-d*0.5-0.08),Vector3(1.5,2.2,0.15),_mat(Color("514638")),false)

