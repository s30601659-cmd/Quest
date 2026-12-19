extends Control

const BUTTON_RADIUS := 43.0
const HIT_RADIUS := 54.0
const ACTIONS := ["move_left", "move_right", "jump", "attack"]

# Touch index -> action. Each finger is tracked independently.
var active_touches: Dictionary = {}
var pressed_actions: Dictionary = {}

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
    queue_redraw()

func _button_positions() -> Dictionary:
    var s := get_viewport_rect().size
    return {
        "move_left": Vector2(82.0, s.y - 105.0),
        "move_right": Vector2(190.0, s.y - 105.0),
        "jump": Vector2(s.x - 190.0, s.y - 105.0),
        "attack": Vector2(s.x - 82.0, s.y - 105.0)
    }

func _draw() -> void:
    var positions := _button_positions()
    _button(positions["move_left"], "◀")
    _button(positions["move_right"], "▶")
    _button(positions["jump"], "跳")
    _button(positions["attack"], "斬")

func _button(p: Vector2, label: String) -> void:
    draw_circle(p, BUTTON_RADIUS, Color(0.15, 0.22, 0.48, 0.58))
    draw_arc(p, BUTTON_RADIUS - 1.0, 0.0, TAU, 48, Color(0.72, 0.85, 1.0, 0.85), 3.0)
    draw_string(ThemeDB.fallback_font, p + Vector2(-18, 9), label, HORIZONTAL_ALIGNMENT_CENTER, 36, 25, Color.WHITE)

func _action_at(position: Vector2) -> String:
    var positions := _button_positions()
    # Match each hit area to the center of the button actually drawn.
    for action in ACTIONS:
        if position.distance_to(positions[action]) <= HIT_RADIUS:
            return action
    return ""

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch_key := "touch_%d" % event.index
        if event.pressed:
            var action := _action_at(event.position)
            if action != "":
                active_touches[touch_key] = action
                _sync_actions()
        else:
            if active_touches.has(touch_key):
                active_touches.erase(touch_key)
                _sync_actions()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            var action := _action_at(event.position)
            if action != "":
                active_touches["mouse"] = action
                _sync_actions()
        elif active_touches.has("mouse"):
            active_touches.erase("mouse")
            _sync_actions()

func _sync_actions() -> void:
    for action in ACTIONS:
        var should_be_pressed := active_touches.values().has(action)
        var was_pressed: bool = pressed_actions.get(action, false)
        if should_be_pressed and not was_pressed:
            Input.action_press(action)
            pressed_actions[action] = true
        elif not should_be_pressed and was_pressed:
            Input.action_release(action)
            pressed_actions[action] = false
