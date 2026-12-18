extends Control

var active_touches: Dictionary = {}

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
    queue_redraw()

func _draw() -> void:
    var s := get_viewport_rect().size
    _button(Vector2(82, s.y - 105), "◀")
    _button(Vector2(190, s.y - 105), "▶")
    _button(Vector2(s.x - 190, s.y - 105), "跳")
    _button(Vector2(s.x - 82, s.y - 105), "斬")

func _button(p: Vector2, label: String) -> void:
    draw_circle(p, 43, Color(0.15, 0.22, 0.48, 0.58))
    draw_arc(p, 42, 0.0, TAU, 48, Color(0.72, 0.85, 1.0, 0.85), 3.0)
    draw_string(ThemeDB.fallback_font, p + Vector2(-18, 9), label, HORIZONTAL_ALIGNMENT_CENTER, 36, 25, Color.WHITE)

func _input(event: InputEvent) -> void:
    var s := get_viewport_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            var p: Vector2 = event.position
            var action := ""
            if p.x < s.x * 0.23:
                action = "move_left"
            elif p.x < s.x * 0.40:
                action = "move_right"
            elif p.x > s.x * 0.82:
                action = "attack"
            elif p.x > s.x * 0.62:
                action = "jump"
            if action != "":
                active_touches[event.index] = action
                Input.action_press(action)
        else:
            if active_touches.has(event.index):
                Input.action_release(active_touches[event.index])
                active_touches.erase(event.index)
