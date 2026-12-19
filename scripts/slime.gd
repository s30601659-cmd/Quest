extends CharacterBody2D
const GRAVITY:=1400.0
const INK:=Color("#292344")
const BODY:=Color("#9a78c6")
const LIGHT:=Color("#d9b9f0")
var health:=60
var max_health:=60
var direction:=-1
var patrol_origin:=0.0
var patrol_range:=115.0
var player:Node2D
var hit_flash:=0.0
var hit_stun:=0.0
var anim_time:=0.0
var bob:=0.0

func _ready()->void:
    patrol_origin=global_position.x

func _physics_process(delta:float)->void:
    anim_time+=delta
    hit_flash=maxf(0.0,hit_flash-delta)
    hit_stun=maxf(0.0,hit_stun-delta)
    if not is_on_floor(): velocity.y+=GRAVITY*delta
    if hit_stun<=0.0:
        if is_instance_valid(player) and absf(player.global_position.x-global_position.x)<300.0:
            direction=1 if player.global_position.x>global_position.x else -1
        elif global_position.x<patrol_origin-patrol_range: direction=1
        elif global_position.x>patrol_origin+patrol_range: direction=-1
        velocity.x=direction*75.0
    else:
        velocity.x=move_toward(velocity.x,0.0,420.0*delta)
    move_and_slide()
    bob=sin(anim_time*5.0)*2.0
    queue_redraw()

func take_damage(amount:int)->void:
    if health<=0: return
    health-=amount
    hit_flash=0.18
    hit_stun=0.22
    velocity.x=direction*210.0
    velocity.y=-155.0
    if health<=0: queue_free()

func _draw()->void:
    var flash:=hit_flash>0.0
    var body_color:=Color("#fff2fb") if flash else BODY
    var squash:=0.82 if hit_stun>0.0 else 1.0+sin(anim_time*5.0)*0.035
    draw_set_transform(Vector2(0,bob),0.0,Vector2(squash,2.0-squash))
    _draw_ellipse(Vector2(0,18),Vector2(32,7),Color(0.035,0.025,0.09,0.18))
    draw_colored_polygon(PackedVector2Array([Vector2(-30,15),Vector2(-29,3),Vector2(-23,-9),Vector2(-12,-20),Vector2(0,-24),Vector2(13,-20),Vector2(24,-8),Vector2(30,15),Vector2(20,21),Vector2(-19,21)]),INK)
    draw_colored_polygon(PackedVector2Array([Vector2(-27,13),Vector2(-25,2),Vector2(-19,-9),Vector2(-9,-17),Vector2(2,-20),Vector2(15,-15),Vector2(23,-5),Vector2(27,13),Vector2(17,17),Vector2(-18,17)]),body_color)
    draw_colored_polygon(PackedVector2Array([Vector2(-19,2),Vector2(-14,-10),Vector2(-5,-16),Vector2(5,-17),Vector2(13,-12),Vector2(18,-3),Vector2(8,-8),Vector2(-1,-6),Vector2(-10,-2)]),LIGHT if not flash else Color.WHITE)
    draw_arc(Vector2(-2,3),20,3.55,5.8,24,Color("#f4d9ff"),2.0)
    draw_circle(Vector2(-9,-3),4.2,Color("#fffaff"))
    draw_circle(Vector2(10,-3),4.2,Color("#fffaff"))
    draw_circle(Vector2(-8,-2),2.2,INK)
    draw_circle(Vector2(11,-2),2.2,INK)
    draw_circle(Vector2(-8.8,-2.8),0.9,Color.WHITE)
    draw_circle(Vector2(10.2,-2.8),0.9,Color.WHITE)
    draw_arc(Vector2(1,5),5,0.2,2.8,12,Color("#68456f"),1.6)
    draw_circle(Vector2(-18,-11),2.0,Color(0.96,0.84,1.0,0.8))
    draw_circle(Vector2(19,4),1.7,Color(0.96,0.84,1.0,0.75))
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
    if health<max_health:
        draw_rect(Rect2(-23,-34,46,5),Color("#292344",0.82))
        draw_rect(Rect2(-22,-33,44.0*float(health)/float(max_health),3),Color("#e8a7d6"))

func _draw_ellipse(center:Vector2,radii:Vector2,color:Color)->void:
    var points:=PackedVector2Array()
    for i in range(24):
        var angle:=TAU*float(i)/24.0
        points.append(center+Vector2(cos(angle)*radii.x,sin(angle)*radii.y))
    draw_colored_polygon(points,color)
