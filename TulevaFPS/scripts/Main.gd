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
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.65, 0.7, 0.78)
    e.ambient_light_energy = 0.8
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -30, 0)
    add_child(sun)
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
