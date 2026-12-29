extends Node3D
var score := 0
var score_label: Label

func _ready() -> void:
    var floor_body := StaticBody3D.new()
    floor_body.position = Vector3(0, -0.12, -18)
    var floor_mesh := MeshInstance3D.new()
    var floor_box := BoxMesh.new()
    floor_box.size = Vector3(24, 0.2, 36)
    floor_mesh.mesh = floor_box
    var floor_mat := StandardMaterial3D.new()
    floor_mat.albedo_color = Color("626b55")
    floor_mesh.material_override = floor_mat
    floor_body.add_child(floor_mesh)
    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = floor_box.size
    floor_collision.shape = floor_shape
    floor_body.add_child(floor_collision)
    add_child(floor_body)
    for i in range(6):
        var target = preload("res://scripts/TrainingTarget.gd").new()
        target.position = Vector3(-9.0 + float(i) * 3.6, 0, -28.0 - float(i % 2) * 2.0)
        add_child(target)
    var hud := CanvasLayer.new()
    add_child(hud)
    score_label = Label.new()
    score_label.position = Vector2(20, 90)
    score_label.add_theme_font_size_override("font_size", 22)
    score_label.text = "ТРЕНИРОВКА | Попадания: 0 | Цели: 6"
    hud.add_child(score_label)

func register_hit() -> void:
    score += 1
    score_label.text = "ТРЕНИРОВКА | Попадания: %d | Цели: 6" % score
