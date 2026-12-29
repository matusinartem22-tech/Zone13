extends CanvasLayer
var player: Player
var info: Label

func _ready() -> void:
    info = Label.new()
    info.position = Vector2(20,650)
    info.add_theme_font_size_override("font_size",20)
    add_child(info)
    var crosshair := Label.new()
    crosshair.text = "+"
    crosshair.add_theme_font_size_override("font_size",32)
    crosshair.anchor_left = 0.5
    crosshair.anchor_top = 0.5
    crosshair.position = Vector2(-10,-20)
    add_child(crosshair)

func bind_player(p: Player) -> void:
    player = p

func _process(_delta: float) -> void:
    if player:
        info.text = "HP: %d   %s   %d / %d   Команда: %s" % [player.health,player.weapon,player.ammo,player.reserve,"Красные" if player.team == 1 else "Синие"]
