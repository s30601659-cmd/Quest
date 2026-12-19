extends CharacterBody2D

signal attack_requested

const MOVE_SPEED := 330.0
const JUMP_VELOCITY := -560.0
const GRAVITY := 1450.0
const ATTACK_COOLDOWN := 0.38

const INK := Color("#151b3d")
const NAVY := Color("#202b59")
const CAPE := Color("#283d79")
const BLUE := Color("#4266a8")
const CYAN := Color("#6cecff")
const GOLD := Color("#e9bd69")
const CREAM := Color("#f4eee0")
const SKIN := Color("#ffd9c5")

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
    var flash := hurt_cooldown > 0.0
    var tint := Color("#ff9eae") if flash else Color.WHITE

    # Draw the character facing right, then mirror it when moving left.
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(facing), 1.0))

    # Starry scarf and short celestial cape.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-10, -20), Vector2(-29, -12), Vector2(-39, 8),
        Vector2(-33, 29), Vector2(-12, 20), Vector2(3, 4)
    ]), CAPE * tint)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-27, -8), Vector2(-37, 8), Vector2(-30, 24),
        Vector2(-20, 18), Vector2(-13, 0)
    ]), BLUE if not flash else tint)
    draw_line(Vector2(-30, 8), Vector2(-22, 17), GOLD, 2.0)
    draw_circle(Vector2(-29, 2), 2.0, CYAN)

    # Boots and articulated legs.
    draw_line(Vector2(-9, 17), Vector2(-13, 34), INK, 9.0)
    draw_line(Vector2(10, 17), Vector2(15, 33), INK, 9.0)
    draw_line(Vector2(-9, 19), Vector2(-13, 32), BLUE, 5.0)
    draw_line(Vector2(10, 19), Vector2(15, 31), BLUE, 5.0)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-22, 32), Vector2(-8, 30), Vector2(-5, 38),
        Vector2(-9, 42), Vector2(-27, 42), Vector2(-29, 38)
    ]), INK)
    draw_colored_polygon(PackedVector2Array([
        Vector2(7, 31), Vector2(20, 29), Vector2(27, 37),
        Vector2(24, 42), Vector2(7, 42), Vector2(3, 38)
    ]), INK)
    draw_line(Vector2(-25, 38), Vector2(-10, 38), CYAN, 2.0)
    draw_line(Vector2(8, 38), Vector2(23, 38), CYAN, 2.0)
    draw_line(Vector2(-15, 27), Vector2(-7, 27), GOLD, 2.0)
    draw_line(Vector2(12, 26), Vector2(20, 26), GOLD, 2.0)

    # Coat silhouette, split tails, and pale front panel.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-15, -20), Vector2(12, -21), Vector2(20, -4),
        Vector2(15, 20), Vector2(3, 27), Vector2(-18, 20),
        Vector2(-22, -3)
    ]), (Color("#ff9eae") if flash else NAVY))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-3, -17), Vector2(9, -15), Vector2(14, 8),
        Vector2(7, 23), Vector2(-4, 17), Vector2(-8, -1)
    ]), CREAM if not flash else tint)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-17, 12), Vector2(-5, 18), Vector2(-8, 31),
        Vector2(-20, 25)
    ]), CAPE)
    draw_colored_polygon(PackedVector2Array([
        Vector2(5, 18), Vector2(16, 12), Vector2(19, 25),
        Vector2(7, 31)
    ]), BLUE)
    draw_line(Vector2(-17, 2), Vector2(14, 2), GOLD, 2.0)
    draw_line(Vector2(-14, 8), Vector2(12, 8), INK, 2.0)
    draw_circle(Vector2(8, 2), 2.6, CYAN)
    draw_circle(Vector2(8, 2), 1.1, Color.WHITE)

    # Shoulder guard, glove, and sleeve.
    draw_colored_polygon(PackedVector2Array([
        Vector2(-18, -17), Vector2(-7, -23), Vector2(1, -15),
        Vector2(-4, -6), Vector2(-17, -7)
    ]), BLUE)
    draw_line(Vector2(-13, -17), Vector2(-4, -12), GOLD, 2.0)
    draw_line(Vector2(12, -13), Vector2(23, -3), INK, 7.0)
    draw_line(Vector2(12, -13), Vector2(22, -3), CREAM, 4.0)
    draw_circle(Vector2(23, -2), 5.0, NAVY)
    draw_circle(Vector2(24, -3), 2.0, CYAN)

    # Head, face, ear and layered indigo hair.
    draw_circle(Vector2(2, -34), 17.0, SKIN)
    draw_circle(Vector2(17, -32), 4.0, SKIN)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-16, -39), Vector2(-13, -52), Vector2(-3, -60),
        Vector2(10, -57), Vector2(20, -48), Vector2(20, -35),
        Vector2(13, -41), Vector2(7, -46), Vector2(2, -37),
        Vector2(-4, -43), Vector2(-9, -33), Vector2(-17, -31)
    ]), INK)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-13, -47), Vector2(-4, -57), Vector2(8, -54),
        Vector2(16, -46), Vector2(9, -48), Vector2(3, -42),
        Vector2(-2, -48), Vector2(-9, -40)
    ]), Color("#394b91"))
    draw_line(Vector2(-7, -51), Vector2(2, -56), Color("#7189d0"), 2.0)
    draw_line(Vector2(2, -48), Vector2(9, -53), Color("#7189d0"), 2.0)
    draw_colored_polygon(PackedVector2Array([
        Vector2(3, -40), Vector2(12, -43), Vector2(18, -37),
        Vector2(13, -31), Vector2(6, -34)
    ]), Color("#20294f"))
    draw_ellipse_eye()
    draw_line(Vector2(17, -27), Vector2(20, -26), Color("#c77f83"), 1.2)

    # Signature cyan star hairpin.
    draw_line(Vector2(-12, -46), Vector2(-18, -53), GOLD, 2.0)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-18, -59), Vector2(-15, -53), Vector2(-9, -51),
        Vector2(-15, -48), Vector2(-18, -42), Vector2(-21, -49),
        Vector2(-27, -51), Vector2(-21, -54)
    ]), CYAN)
    draw_circle(Vector2(-18, -51), 2.0, Color.WHITE)

    # A small floating star familiar; during an attack it releases a
    # stylized, non-weapon magical pulse.
    draw_circle(Vector2(30, -8), 7.0, Color(0.25, 0.82, 1.0, 0.20))
    draw_colored_polygon(PackedVector2Array([
        Vector2(30, -17), Vector2(33, -10), Vector2(40, -8),
        Vector2(33, -5), Vector2(30, 2), Vector2(27, -5),
        Vector2(20, -8), Vector2(27, -11)
    ]), CYAN)
    draw_circle(Vector2(30, -8), 2.0, Color.WHITE)
    if attacking:
        draw_arc(Vector2(31, -8), 58, -0.85, 0.75, 28, CYAN, 4.0)
        draw_circle(Vector2(76, -28), 4.0, Color(0.55, 0.94, 1.0, 0.9))
        draw_circle(Vector2(91, -4), 2.5, Color.WHITE)
        draw_circle(Vector2(62, 5), 3.0, CYAN)

    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_ellipse_eye() -> void:
    draw_colored_polygon(PackedVector2Array([
        Vector2(7, -36), Vector2(14, -36), Vector2(15, -31),
        Vector2(10, -29), Vector2(6, -32)
    ]), Color("#f7ffff"))
    draw_circle(Vector2(12, -33), 2.2, Color("#24b8d5"))
    draw_circle(Vector2(12.5, -33.5), 1.0, INK)
    draw_circle(Vector2(13, -34), 0.7, Color.WHITE)
