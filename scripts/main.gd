extends Node2D
const PlayerScript=preload("res://scripts/player.gd")
const SlimeScript=preload("res://scripts/slime.gd")
const TouchControlsScript=preload("res://scripts/touch_controls.gd")
const SKY_TOP:=Color("#17264c")
const LAND_DARK:=Color("#263653")
const MINT:=Color("#8fc7ae")
var player:CharacterBody2D
var enemies:Array[CharacterBody2D]=[]
var world_width:=2600.0
var world_floor:=610.0

func _ready()->void:
    _setup_input()
    _build_world()
    _spawn_player()
    _spawn_enemies()
    _setup_touch_controls()

func _setup_input()->void:
    _add_key("move_left",KEY_A)
    _add_key("move_left",KEY_LEFT)
    _add_key("move_right",KEY_D)
    _add_key("move_right",KEY_RIGHT)
    _add_key("jump",KEY_SPACE)
    _add_key("attack",KEY_J)

func _add_key(action:String,keycode:Key)->void:
    if not InputMap.has_action(action): InputMap.add_action(action)
    var event:=InputEventKey.new()
    event.physical_keycode=keycode
    InputMap.action_add_event(action,event)

func _build_world()->void:
    var ground:=StaticBody2D.new()
    ground.position=Vector2(world_width*0.5,world_floor+45)
    var shape:=CollisionShape2D.new()
    var rect:=RectangleShape2D.new()
    rect.size=Vector2(world_width,90)
    shape.shape=rect
    ground.add_child(shape)
    add_child(ground)
    _add_platform(Vector2(520,475),Vector2(250,28))
    _add_platform(Vector2(930,390),Vector2(230,28))
    _add_platform(Vector2(1330,490),Vector2(260,28))
    _add_platform(Vector2(1760,405),Vector2(250,28))
    _add_platform(Vector2(2180,500),Vector2(260,28))

func _add_platform(pos:Vector2,size:Vector2)->void:
    var body:=StaticBody2D.new()
    body.position=pos
    var collision:=CollisionShape2D.new()
    var rect:=RectangleShape2D.new()
    rect.size=size
    collision.shape=rect
    body.add_child(collision)
    add_child(body)

func _spawn_player()->void:
    player=PlayerScript.new()
    player.position=Vector2(130,500)
    var collision:=CollisionShape2D.new()
    var capsule:=CapsuleShape2D.new()
    capsule.radius=15.0
    capsule.height=76.0
    collision.shape=capsule
    player.add_child(collision)
    player.attack_requested.connect(_on_player_attack)
    add_child(player)
    var camera:=Camera2D.new()
    camera.position_smoothing_enabled=true
    camera.position_smoothing_speed=5.0
    camera.limit_left=0
    camera.limit_right=int(world_width)
    camera.limit_top=0
    camera.limit_bottom=720
    player.add_child(camera)
    camera.make_current()

func _spawn_enemies()->void:
    for x in [620.0,1080.0,1510.0,1980.0,2390.0]:
        var enemy:=SlimeScript.new()
        enemy.position=Vector2(x,world_floor-45)
        var collision:=CollisionShape2D.new()
        var circle:=CircleShape2D.new()
        circle.radius=25.0
        collision.shape=circle
        enemy.add_child(collision)
        enemy.player=player
        add_child(enemy)
        enemies.append(enemy)

func _setup_touch_controls()->void:
    var layer:=CanvasLayer.new()
    var controls:=Control.new()
    controls.set_script(TouchControlsScript)
    layer.add_child(controls)
    add_child(layer)

func _on_player_attack()->void:
    if not is_instance_valid(player): return
    var reach:float=player.get_attack_reach()
    var damage:int=player.get_attack_damage()
    for enemy in enemies:
        if not is_instance_valid(enemy): continue
        var offset:Vector2=enemy.global_position-player.global_position
        var in_front:=offset.x*float(player.facing)>0.0
        if in_front and absf(offset.x)<reach and absf(offset.y)<76.0:
            enemy.take_damage(damage)

func _process(_delta:float)->void:
    enemies=enemies.filter(func(e): return is_instance_valid(e))
    queue_redraw()

func _draw()->void:
    var camera_x:=player.global_position.x if is_instance_valid(player) else 0.0
    draw_rect(Rect2(0,0,world_width,world_floor+120),SKY_TOP)
    draw_rect(Rect2(0,250,world_width,250),Color("#354a70"))
    draw_rect(Rect2(0,420,world_width,190),Color("#71809a",0.48))
    for i in range(7):
        var px:=float(i)*430.0+150.0
        var py:=135.0+float(i%3)*52.0
        draw_circle(Vector2(px,py),66,Color("#d8d8df").with_alpha(0.025))
        draw_circle(Vector2(px,py),43,Color("#e7e4df").with_alpha(0.035))
        draw_colored_polygon(PackedVector2Array([Vector2(px-145,py+120),Vector2(px-95,py+80),Vector2(px+92,py+80),Vector2(px+152,py+115),Vector2(px+74,py+139),Vector2(px-70,py+143)]),Color("#263956").with_alpha(0.65))
    for i in range(72):
        var x:=fposmod(float(i*173)-camera_x*0.12,world_width)
        var y:=36.0+float((i*47)%260)
        var radius:=1.0+float(i%3)*0.55
        var color:=Color("#e4e9f2").with_alpha(0.72) if i%5!=0 else Color("#f3d9a7").with_alpha(0.8)
        draw_circle(Vector2(x,y),radius,color)
    draw_circle(Vector2(1010,115),34,Color("#e7e4d9").with_alpha(0.13))
    draw_circle(Vector2(1010,115),27,Color("#e7e4d9").with_alpha(0.18))
    for i in range(32):
        var x:=float(i)*92.0-fposmod(camera_x*0.2,92.0)
        var y:=390.0+float((i*29)%38)
        draw_colored_polygon(PackedVector2Array([Vector2(x-48,y+70),Vector2(x-42,y+18),Vector2(x-15,y-25),Vector2(x+8,y-55),Vector2(x+34,y-12),Vector2(x+49,y+70)]),Color("#344b67").with_alpha(0.8))
        draw_line(Vector2(x+3,y+12),Vector2(x+3,y+74),Color("#293c56"),5.0)
    draw_rect(Rect2(0,world_floor,world_width,110),LAND_DARK)
    draw_rect(Rect2(0,world_floor-12,world_width,15),MINT)
    draw_rect(Rect2(0,world_floor+7,world_width,8),Color("#6e9b91"))
    for i in range(110):
        var x:=float(i)*25.0
        var y:=world_floor-11.0
        var h:=5.0+float((i*13)%10)
        draw_line(Vector2(x,y),Vector2(x-3,y-h),Color("#b3d4b5").with_alpha(0.75),1.5)
        draw_line(Vector2(x+3,y),Vector2(x+7,y-h*0.75),Color("#6eaa94").with_alpha(0.85),1.5)
    var platform_x:=[520.0,930.0,1330.0,1760.0,2180.0]
    var platform_w:=[250.0,230.0,260.0,250.0,260.0]
    var platform_y:=[475.0,390.0,490.0,405.0,500.0]
    for i in range(platform_x.size()):
        var px:float=platform_x[i]
        var w:float=platform_w[i]
        var py:float=platform_y[i]
        draw_rect(Rect2(px-w*0.5,py-5,w,7),Color("#a6c8b2"))
        draw_rect(Rect2(px-w*0.5,py+2,w,12),Color("#536a78"))
        draw_rect(Rect2(px-w*0.5,py+14,w,10),Color("#34475e"))
        for j in range(7):
            var sx:=px-w*0.5+float(j)*w/7.0+8.0
            draw_circle(Vector2(sx,py+5),2.0,Color("#d0c6a8").with_alpha(0.5))
    draw_string(ThemeDB.fallback_font,Vector2(30,42),"STARFALL GROVE",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#f1eadb"))
    draw_string(ThemeDB.fallback_font,Vector2(31,64),"THE FLOATING WOODS",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#a8c7d2"))
    draw_rect(Rect2(30,82,190,12),Color("#17213d").with_alpha(0.8))
    draw_rect(Rect2(31,83,188,10),Color("#38425f"))
    var hp:=float(player.health)/100.0 if is_instance_valid(player) else 0.0
    draw_rect(Rect2(31,83,188.0*hp,10),Color("#d58f9a"))
    draw_string(ThemeDB.fallback_font,Vector2(230,93),"HP %d / 100" % (player.health if is_instance_valid(player) else 0),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#f1eadb"))
