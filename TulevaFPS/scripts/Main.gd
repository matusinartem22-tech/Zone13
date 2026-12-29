extends Node3D

const MapScript = preload("res://scripts/Map.gd")
const PlayerScript = preload("res://scripts/Player.gd")
const CarScript = preload("res://scripts/Car.gd")
const NetworkScript = preload("res://scripts/NetworkManager.gd")
const LobbyScript = preload("res://scripts/LobbyUI.gd")
const HUDScript = preload("res://scripts/HUD.gd")

var player: Player
var car: Car

func _ready() -> void:
    _setup_environment()
    add_child(MapScript.new())
    var network := NetworkScript.new()
    network.name = "NetworkManager"
    add_child(network)
    car = CarScript.new()
    car.position = Vector3(4, 0.8, 3)
    add_child(car)
    player = PlayerScript.new()
    player.position = Vector3(0, 1.2, 8)
    player.car = car
    add_child(player)
    var hud := HUDScript.new()
    add_child(hud)
    hud.bind_player(player)
    hud.bind_network(network)
    var lobby := LobbyScript.new()
    add_child(lobby)
    lobby.setup(network, player)

func _setup_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color("355b83")
    sky_material.sky_horizon_color = Color("c2cbd0")
    sky_material.ground_bottom_color = Color("30382f")
    sky_material.ground_horizon_color = Color("92988e")
    sky_material.sun_angle_max = 14.0
    sky_material.sun_curve = 0.18
    sky.sky_material = sky_material
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    e.ambient_light_energy = 0.85
    e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.tonemap_exposure = 1.08
    e.tonemap_white = 5.5
    e.adjustment_enabled = true
    e.adjustment_brightness = 1.03
    e.adjustment_contrast = 1.16
    e.adjustment_saturation = 1.12
    e.fog_enabled = true
    e.fog_light_color = Color("aabac4")
    e.fog_density = 0.0014
    e.fog_sky_affect = 0.45
    e.glow_enabled = true
    e.glow_intensity = 0.28
    e.glow_strength = 0.65
    e.glow_bloom = 0.08
    env.environment = e
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_color = Color("fff0d9")
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    sun.directional_shadow_max_distance = 125.0
    sun.directional_shadow_split_1 = 0.2
    sun.directional_shadow_blend_splits = true
    sun.shadow_bias = 0.035
    sun.shadow_normal_bias = 1.4
    sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
    add_child(sun)
