extends CharacterBody2D

const GRAVITY := 1400.0
var health := 60
var direction := -1
var patrol_origin := 0.0
var patrol_range := 115.0
var player: Node2D
var hit_flash := 0.0

func _ready() -> void:
    patrol_origin = global_position.x

func _physics_process(delta: float) -> void:
    hit_flash = maxf(0.0, hit_flash - delta)
    if not is_on_floor():
        velocity.y += GRAVITY * delta

    if is_instance_valid(player) and absf(player.global_position.x - global_position.x) < 300.0:
        direction = 1 if player.global_position.x > global_position.x else -1
    elif global_position.x < patrol_origin - patrol_range:
        direction = 1
    elif global_position.x > patrol_origin + patrol_range:
        direction = -1

    velocity.x = direction * 75.0
    move_and_slide()
    queue_redraw()

func take_damage(amount: int) -> void:
    health -= amount
    hit_flash = 0.15
    velocity.x = direction * 180.0
    velocity.y = -120.0
    if health <= 0:
        queue_free()

func _draw() -> void:
    var c := Color(0.85, 0.35, 0.95) if hit_flash <= 0.0 else Color.WHITE
    draw_colored_polygon(PackedVector2Array([Vector2(-27, 15), Vector2(-24, -4), Vector2(-12, -19), Vector2(12, -19), Vector2(24, -4), Vector2(27, 15)]), c)
    draw_circle(Vector2(-9, -5), 3.5, Color(0.12, 0.08, 0.25))
    draw_circle(Vector2(9, -5), 3.5, Color(0.12, 0.08, 0.25))
