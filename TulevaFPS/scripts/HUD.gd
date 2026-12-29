extends CanvasLayer
var player: Player
var network: Node
var info: Label
var chat_log: RichTextLabel
var chat_input: LineEdit
var chat_panel: PanelContainer

func _ready() -> void:
    add_to_group("game_hud")
    info = Label.new()
    info.position = Vector2(20, 650)
    info.add_theme_font_size_override("font_size", 20)
    add_child(info)
    var crosshair := Label.new()
    crosshair.text = "+"
    crosshair.add_theme_font_size_override("font_size", 32)
    crosshair.anchor_left = 0.5
    crosshair.anchor_top = 0.5
    crosshair.position = Vector2(-10, -20)
    add_child(crosshair)
    _build_chat()
    chat_panel.hide()
    # Android version is designed for an external keyboard and mouse.
    # Do not overlay touch controls on the game screen.

func _build_chat() -> void:
    chat_panel = PanelContainer.new()
    chat_panel.position = Vector2(20, 350)
    chat_panel.custom_minimum_size = Vector2(370, 245)
    add_child(chat_panel)
    var layout := VBoxContainer.new()
    chat_panel.add_child(layout)
    var heading := Label.new()
    heading.text = "ЧАТ ИГРОКОВ"
    layout.add_child(heading)
    chat_log = RichTextLabel.new()
    chat_log.custom_minimum_size = Vector2(350, 175)
    chat_log.bbcode_enabled = true
    chat_log.scroll_following = true
    chat_log.fit_content = false
    layout.add_child(chat_log)
    var row := HBoxContainer.new()
    layout.add_child(row)
    chat_input = LineEdit.new()
    chat_input.placeholder_text = "Сообщение... (Enter — отправить)"
    chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    chat_input.max_length = 180
    chat_input.text_submitted.connect(_send_chat)
    row.add_child(chat_input)
    var send := Button.new()
    send.text = "Отправить"
    send.pressed.connect(func(): _send_chat(chat_input.text))
    row.add_child(send)
    var hint := Label.new()
    hint.text = "Общий чат сервера"
    layout.add_child(hint)


func _build_touch_controls() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)
    _touch_button(root, "W", Vector2(92, -190), "move_forward")
    _touch_button(root, "S", Vector2(92, -82), "move_backward")
    _touch_button(root, "A", Vector2(28, -126), "move_left")
    _touch_button(root, "D", Vector2(156, -126), "move_right")
    _touch_button(root, "ОГОНЬ", Vector2(-190, -170), "fire", true)
    _touch_button(root, "ПРЫЖОК", Vector2(-190, -92), "jump", true)
    _touch_button(root, "R", Vector2(-92, -92), "reload", true)
    _touch_button(root, "ПРИЦЕЛ", Vector2(-190, -248), "aim", true)
    # Anchor action controls to the bottom-right and movement pad to bottom-left.
    for child in root.get_children():
        if child.position.x >= 0:
            child.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
        else:
            child.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)

func _touch_button(parent: Control, caption: String, offset: Vector2, action: String, right_side: bool = false) -> void:
    var b := Button.new()
    b.text = caption
    b.position = offset
    b.custom_minimum_size = Vector2(62, 62) if not right_side else Vector2(82, 62)
    b.add_theme_font_size_override("font_size", 17)
    b.modulate = Color(1, 1, 1, 0.82)
    b.button_down.connect(func(): Input.action_press(action))
    b.button_up.connect(func(): Input.action_release(action))
    parent.add_child(b)

func toggle_chat() -> void:
    chat_panel.visible = not chat_panel.visible

func bind_player(p: Player) -> void:
    player = p

func bind_network(net: Node) -> void:
    network = net
    network.chat_received.connect(_on_chat_received)

func _send_chat(message: String) -> void:
    if network == null:
        return
    network.send_chat(message)
    chat_input.clear()
    chat_input.grab_focus()

func _on_chat_received(nickname: String, message: String) -> void:
    chat_log.append_text("[color=#8fd3ff]%s:[/color] %s\n" % [nickname, message])
    while chat_log.get_line_count() > 80:
        chat_log.remove_paragraph(0)

func _process(_delta: float) -> void:
    if player:
        info.text = "HP: %d   %s   %d / %d   Команда: %s" % [player.health, player.weapon, player.ammo, player.reserve, "Красные" if player.team == 1 else "Синие"]
