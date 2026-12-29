extends Node
signal status_changed(message: String)
const DEFAULT_PORT := 27015
const MAX_CLIENTS := 9
var is_host := false
var friendly_fire := false

func host(port: int = DEFAULT_PORT) -> Error:
    var peer := ENetMultiplayerPeer.new()
    var err := peer.create_server(port, MAX_CLIENTS)
    if err != OK:
        return err
    multiplayer.multiplayer_peer = peer
    is_host = true
    status_changed.emit("Сервер запущен: UDP " + str(port))
    return OK

func join(ip: String, port: int = DEFAULT_PORT) -> Error:
    var peer := ENetMultiplayerPeer.new()
    var err := peer.create_client(ip.strip_edges(), port)
    if err != OK:
        return err
    multiplayer.multiplayer_peer = peer
    is_host = false
    status_changed.emit("Подключение к " + ip)
    multiplayer.connected_to_server.connect(func(): status_changed.emit("Подключено"), CONNECT_ONE_SHOT)
    multiplayer.connection_failed.connect(func(): status_changed.emit("Не удалось подключиться"), CONNECT_ONE_SHOT)
    return OK

func set_friendly_fire(enabled: bool) -> void:
    if is_host:
        friendly_fire = enabled
        friendly_fire_sync.rpc(enabled)

@rpc("authority", "call_local", "reliable")
func friendly_fire_sync(enabled: bool) -> void:
    friendly_fire = enabled
