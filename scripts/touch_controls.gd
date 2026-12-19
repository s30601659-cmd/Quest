extends Control
const BUTTON_RADIUS:=43.0
const HIT_RADIUS:=54.0
const ACTIONS:=["move_left","move_right","jump","attack"]
var active_touches:Dictionary={}
var pressed_actions:Dictionary={}

func _ready()->void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter=Control.MOUSE_FILTER_IGNORE

func _process(_delta:float)->void:
    queue_redraw()

func _button_positions()->Dictionary:
    var s:=get_viewport_rect().size
    return {"move_left":Vector2(82.0,s.y-105.0),"move_right":Vector2(190.0,s.y-105.0),"jump":Vector2(s.x-190.0,s.y-105.0),"attack":Vector2(s.x-82.0,s.y-105.0)}

func _draw()->void:
    var p:=_button_positions()
    _button(p["move_left"],"‹","move_left")
    _button(p["move_right"],"›","move_right")
    _button(p["jump"],"↑","jump")
    _button(p["attack"],"✦","attack")

func _button(pos:Vector2,label:String,action:String)->void:
    var active:=active_touches.values().has(action)
    draw_circle(pos,BUTTON_RADIUS+5.0,Color(0.08,0.12,0.24,0.16))
    draw_circle(pos,BUTTON_RADIUS,Color("#527b91",0.82) if active else Color("#273b5b",0.68))
    draw_arc(pos,BUTTON_RADIUS-1.0,0.0,TAU,48,Color("#c7d9d7",0.78),2.0)
    draw_arc(pos,BUTTON_RADIUS-7.0,3.5,5.7,28,Color("#9bb9b5",0.42),1.0)
    draw_string(ThemeDB.fallback_font,pos+Vector2(-18,10),label,HORIZONTAL_ALIGNMENT_CENTER,36,27,Color("#f5f0e6"))

func _action_at(position:Vector2)->String:
    var positions:=_button_positions()
    for action in ACTIONS:
        if position.distance_to(positions[action])<=HIT_RADIUS: return action
    return ""

func _input(event:InputEvent)->void:
    if event is InputEventScreenTouch:
        var key:="touch_%d" % event.index
        if event.pressed:
            var action:=_action_at(event.position)
            if action!="":
                active_touches[key]=action
                _sync_actions()
        elif active_touches.has(key):
            active_touches.erase(key)
            _sync_actions()
    elif event is InputEventScreenDrag:
        var drag_key:="touch_%d" % event.index
        if active_touches.has(drag_key):
            var next_action:=_action_at(event.position)
            if next_action!="":
                active_touches[drag_key]=next_action
                _sync_actions()
    elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        if event.pressed:
            var action:=_action_at(event.position)
            if action!="":
                active_touches["mouse"]=action
                _sync_actions()
        elif active_touches.has("mouse"):
            active_touches.erase("mouse")
            _sync_actions()

func _sync_actions()->void:
    for action in ACTIONS:
        var pressed:bool=active_touches.values().has(action)
        var was_pressed:bool=pressed_actions.get(action,false)
        if pressed and not was_pressed:
            Input.action_press(action)
            pressed_actions[action]=true
        elif not pressed and was_pressed:
            Input.action_release(action)
            pressed_actions[action]=false
    queue_redraw()
