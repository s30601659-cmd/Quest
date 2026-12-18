extends CharacterBody2D

signal attack_requested

const MOVE_SPEED := 330.0
const JUMP_VELOCITY := -560.0
const GRAVITY := 1450.0
const ATTACK_COOLDOWN := 0.38

var facing := 1
var attack_cooldown := 0.0
var hurt_cooldown := 0.0
var health := 100
var attacking := false

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    hurt_cooldown = maxf(0.0, hurt_cooldown - delta)

    if not is_on_floor():
        velocity.y += GRAVITY * delta

    var axis := Input.get_axis("move_left", "move_right")
    if absf(axis) > 0.05:
        facing = 1 if axis > 0.0 else -1
    velocity.x = axis * MOVE_SPEED

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY

    if Input.is_action_just_pressed("attack"):
        attack()

    move_and_slide()
    queue_redraw()

func attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = ATTACK_COOLDOWN
    attacking = true
    attack_requested.emit()
    await get_tree().create_timer(0.16).timeout
    attacking = false
    queue_redraw()

func take_damage(amount: int) -> void:
    if hurt_cooldown > 0.0:
        return
    health = maxi(0, health - amount)
    hurt_cooldown = 0.65
    velocity.x = -facing * 220.0
    velocity.y = -220.0
    queue_redraw()

func _draw() -> void:
    var body_color := Color(0.78, 0.76, 1.0) if hurt_cooldown <= 0.0 else Color(1.0, 0.45, 0.55)
    draw_circle(Vector2(0, -31), 18, Color(0.92, 0.88, 1.0))
    draw_colored_polygon(PackedVector2Array([Vector2(-15, -15), Vector2(15, -15), Vector2(21, 24), Vector2(-21, 24)]), body_color)
    draw_line(Vector2(-12, 22), Vector2(-17, 39), Color(0.22, 0.18, 0.42), 7.0)
    draw_line(Vector2(12, 22), Vector2(17, 39), Color(0.22, 0.18, 0.42), 7.0)
    draw_circle(Vector2(-6, -33), 2.5, Color(0.25, 0.16, 0.5))
    draw_circle(Vector2(6, -33), 2.5, Color(0.25, 0.16, 0.5))
    if attacking:
        var start := Vector2(18 * facing, -12)
        var finish := Vector2(92 * facing, -35)
        draw_line(start, finish, Color(0.55, 0.9, 1.0, 0.95), 9.0)
        draw_arc(Vector2(36 * facing, -12), 58, -0.9 if facing > 0 else PI - 0.9, 0.9 if facing > 0 else PI + 0.9, 24, Color(0.72, 0.88, 1.0), 5.0)
