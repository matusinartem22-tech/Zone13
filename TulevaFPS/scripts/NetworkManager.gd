extends Node
signal status_changed(message: String)
signal chat_received(nickname: String, message: String)

const DEFAULT_PORT := 27015
const MAX_CLIENTS := 9
const MAX_CHAT_LENGTH := 180

var is_host := false
var friendly_fire := false
var player_name := "Player"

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

func set_player_name(value: String) -> void:
    var cleaned := value.strip_edges()
    if cleaned.is_empty():
        cleaned = "Player"
    player_name = cleaned.substr(0, 20)

func send_chat(message: String) -> void:
    var cleaned := message.strip_edges()
    if cleaned.is_empty():
        return
    cleaned = cleaned.substr(0, MAX_CHAT_LENGTH)
    if multiplayer.multiplayer_peer == null:
        chat_received.emit(player_name, cleaned)
        return
    if multiplayer.is_server():
        receive_chat_message.rpc(player_name, cleaned)
    else:
        submit_chat_message.rpc_id(1, player_name, cleaned)

@rpc("any_peer", "call_remote", "reliable")
func submit_chat_message(nickname: String, message: String) -> void:
    if not multiplayer.is_server():
        return
    var clean_name := nickname.strip_edges().substr(0, 20)
    var clean_message := message.strip_edges().substr(0, MAX_CHAT_LENGTH)
    if clean_name.is_empty() or clean_message.is_empty():
        return
    receive_chat_message.rpc(clean_name, clean_message)

@rpc("authority", "call_local", "reliable")
func receive_chat_message(nickname: String, message: String) -> void:
    chat_received.emit(nickname, message)

func set_friendly_fire(enabled: bool) -> void:
    if is_host:
        friendly_fire = enabled
        friendly_fire_sync.rpc(enabled)

@rpc("authority", "call_local", "reliable")
func friendly_fire_sync(enabled: bool) -> void:
    friendly_fire = enabled
