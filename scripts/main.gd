extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const SlimeScript = preload("res://scripts/slime.gd")
const TouchControlsScript = preload("res://scripts/touch_controls.gd")

var player: CharacterBody2D
var enemies: Array[CharacterBody2D] = []
var world_width := 2600.0
var world_floor := 610.0
var message := "探索浮島，擊敗史萊姆！"

func _ready() -> void:
    _setup_input()
    _build_world()
    _spawn_player()
    _spawn_enemies()
    _setup_touch_controls()

func _setup_input() -> void:
    _add_key("move_left", KEY_A)
    _add_key("move_left", KEY_LEFT)
    _add_key("move_right", KEY_D)
    _add_key("move_right", KEY_RIGHT)
    _add_key("jump", KEY_SPACE)
    _add_key("attack", KEY_J)

func _add_key(action: String, keycode: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = keycode
    InputMap.action_add_event(action, event)

func _build_world() -> void:
    var ground := StaticBody2D.new()
    ground.position = Vector2(world_width * 0.5, world_floor + 45)
    var shape := CollisionShape2D.new()
    var rect := RectangleShape2D.new()
    rect.size = Vector2(world_width, 90)
    shape.shape = rect
    ground.add_child(shape)
    add_child(ground)

    _add_platform(Vector2(520, 475), Vector2(250, 28))
    _add_platform(Vector2(930, 390), Vector2(230, 28))
    _add_platform(Vector2(1330, 490), Vector2(260, 28))
    _add_platform(Vector2(1760, 405), Vector2(250, 28))
    _add_platform(Vector2(2180, 500), Vector2(260, 28))

func _add_platform(pos: Vector2, size: Vector2) -> void:
    var body := StaticBody2D.new()
    body.position = pos
    var collision := CollisionShape2D.new()
    var rect := RectangleShape2D.new()
    rect.size = size
    collision.shape = rect
    body.add_child(collision)
    add_child(body)

func _spawn_player() -> void:
    player = PlayerScript.new()
    player.position = Vector2(130, 500)
    var collision := CollisionShape2D.new()
    var capsule := CapsuleShape2D.new()
    capsule.radius = 15.0
    capsule.height = 76.0
    collision.shape = capsule
    player.add_child(collision)
    player.attack_requested.connect(_on_player_attack)
    add_child(player)

    var camera := Camera2D.new()
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    camera.limit_left = 0
    camera.limit_right = int(world_width)
    camera.limit_top = 0
    camera.limit_bottom = 720
    player.add_child(camera)
    camera.make_current()

func _spawn_enemies() -> void:
    for x in [620.0, 1080.0, 1510.0, 1980.0, 2390.0]:
        var enemy := SlimeScript.new()
        enemy.position = Vector2(x, world_floor - 45)
        var collision := CollisionShape2D.new()
        var circle := CircleShape2D.new()
        circle.radius = 25.0
        collision.shape = circle
        enemy.add_child(collision)
        enemy.player = player
        add_child(enemy)
        enemies.append(enemy)

func _setup_touch_controls() -> void:
    var layer := CanvasLayer.new()
    var controls := Control.new()
    controls.set_script(TouchControlsScript)
    layer.add_child(controls)
    add_child(layer)

func _on_player_attack() -> void:
    for enemy in enemies:
        if is_instance_valid(enemy) and absf(enemy.global_position.x - player.global_position.x) < 115.0 and absf(enemy.global_position.y - player.global_position.y) < 90.0:
            enemy.take_damage(30)

func _process(_delta: float) -> void:
    enemies = enemies.filter(func(e): return is_instance_valid(e))
    queue_redraw()

func _draw() -> void:
    var camera_x := player.global_position.x if is_instance_valid(player) else 0.0
    for i in range(18):
        var x := fposmod(float(i * 190) - camera_x * 0.22, 3400.0) - 300.0
        draw_circle(Vector2(x, 125 + float(i % 4) * 65), 2.0 + float(i % 3), Color(0.7, 0.83, 1.0, 0.75))
    draw_rect(Rect2(Vector2(0, world_floor), Vector2(world_width, 110)), Color(0.13, 0.16, 0.34))
    draw_rect(Rect2(Vector2(0, world_floor - 12), Vector2(world_width, 14)), Color(0.24, 0.65, 0.58))
    for x in [520.0, 930.0, 1330.0, 1760.0, 2180.0]:
        var w: float = 250.0
        var platform_y: float = 500.0
        if x == 520.0:
            platform_y = 475.0
        elif x == 930.0:
            w = 230.0
            platform_y = 390.0
        elif x == 1330.0:
            platform_y = 490.0
        elif x == 1760.0:
            w = 230.0
            platform_y = 405.0
        draw_rect(Rect2(Vector2(x - w * 0.5, platform_y), Vector2(w, 12)), Color(0.26, 0.72, 0.65))
    draw_string(ThemeDB.fallback_font, Vector2(28, 48), "STARry REALM  |  HP %d" % (player.health if is_instance_valid(player) else 0), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
    draw_string(ThemeDB.fallback_font, Vector2(28, 82), message, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.75, 0.86, 1.0))
