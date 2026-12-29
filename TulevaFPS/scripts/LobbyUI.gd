extends CanvasLayer
var network: Node
var player: Player
var panel: PanelContainer
var status: Label
var address: LineEdit
var port: SpinBox
var nickname: LineEdit

func setup(net: Node, p: Player) -> void:
    network = net
    player = p
    _build()

func _build() -> void:
    panel = PanelContainer.new()
    panel.position = Vector2(24, 24)
    panel.custom_minimum_size = Vector2(380, 440)
    add_child(panel)
    var v := VBoxContainer.new()
    panel.add_child(v)
    var title := Label.new()
    title.text = "TULEVA FPS — ГЛАВНОЕ МЕНЮ"
    v.add_child(title)
    nickname = LineEdit.new()
    nickname.text = "Player"
    nickname.placeholder_text = "Ваш ник"
    nickname.max_length = 20
    nickname.text_changed.connect(func(value: String): network.set_player_name(value))
    v.add_child(nickname)
    network.set_player_name(nickname.text)
    address = LineEdit.new()
    address.placeholder_text = "IP сервера / Playit.gg"
    v.add_child(address)
    port = SpinBox.new()
    port.min_value = 1
    port.max_value = 65535
    port.value = 27015
    v.add_child(port)
    var host := Button.new()
    host.text = "Создать сервер"
    host.pressed.connect(_host)
    v.add_child(host)
    var join := Button.new()
    join.text = "Подключиться"
    join.pressed.connect(_join)
    v.add_child(join)
    var weapons_title := Label.new()
    weapons_title.text = "ОРУЖИЕ"
    v.add_child(weapons_title)
    var weapon_row := HBoxContainer.new()
    v.add_child(weapon_row)
    for weapon_name in ["AK-47", "MP5", "M4A1"]:
        var weapon_button := Button.new()
        weapon_button.text = weapon_name
        weapon_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        weapon_button.pressed.connect(func(): player.switch_weapon(weapon_name); status.text = "Выбрано оружие: " + weapon_name)
        weapon_row.add_child(weapon_button)
    var team := Button.new()
    team.text = "Сменить команду (M)"
    team.pressed.connect(func():
        player.team = 2 if player.team == 1 else 1
        player._update_team_color()
    )
    v.add_child(team)
    var chat_button := Button.new()
    chat_button.text = "Открыть / скрыть чат"
    chat_button.pressed.connect(_toggle_chat)
    v.add_child(chat_button)
    var training := Button.new()
    training.text = "Тренировка — стрельбище"
    training.pressed.connect(_start_training)
    v.add_child(training)
    var play := Button.new()
    play.text = "Играть / скрыть меню"
    play.pressed.connect(_play_game)
    v.add_child(play)
    status = Label.new()
    status.text = "Одиночная тренировка или сетевой сервер. Управление: WASD, мышь, ЛКМ — огонь, ПКМ — прицел."
    status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(status)
    network.status_changed.connect(func(message): status.text = message)

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("pause"):
        panel.visible = not panel.visible
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if panel.visible else Input.MOUSE_MODE_CAPTURED
        get_viewport().set_input_as_handled()

func _play_game() -> void:
    panel.hide()
    get_viewport().gui_release_focus()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    player.set_process_input(true)
    player.set_physics_process(true)

func _toggle_chat() -> void:
    var hud := get_tree().get_first_node_in_group("game_hud")
    if hud and hud.has_method("toggle_chat"):
        hud.toggle_chat()

func _host() -> void:
    var err: Error = network.host(int(port.value))
    status.text = "Сервер запущен" if err == OK else "Ошибка: " + error_string(err)

func _join() -> void:
    var err: Error = network.join(address.text, int(port.value))
    if err != OK:
        status.text = "Ошибка: " + error_string(err)

func _start_training() -> void:
    player.start_training()
    status.text = "Режим тренировки: стреляйте по красным мишеням. Бесконечные патроны."
    panel.hide()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
