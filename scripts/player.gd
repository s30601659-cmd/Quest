extends CharacterBody2D
signal attack_requested
const MOVE_SPEED:=330.0
const JUMP_VELOCITY:=-560.0
const GRAVITY:=1450.0
const ATTACK_COOLDOWN:=0.34
const INK:=Color("#17213d")
const DEEP:=Color("#202d54")
const NAVY:=Color("#344777")
const BLUE:=Color("#5877ad")
const LIGHT_BLUE:=Color("#91b7d7")
const CYAN:=Color("#83e8ed")
const GOLD:=Color("#e8c783")
const CREAM:=Color("#f5f0e6")
const SKIN:=Color("#f4cdbb")
var facing:=1
var attack_cooldown:=0.0
var hurt_cooldown:=0.0
var health:=100
var attacking:=false
var attack_time:=0.0
var combo_stage:=0
var combo_window:=0.0
var anim_time:=0.0

func _physics_process(delta:float)->void:
    anim_time+=delta
    attack_cooldown=maxf(0.0,attack_cooldown-delta)
    hurt_cooldown=maxf(0.0,hurt_cooldown-delta)
    combo_window=maxf(0.0,combo_window-delta)
    if not is_on_floor(): velocity.y+=GRAVITY*delta
    var axis:=Input.get_axis("move_left","move_right")
    if absf(axis)>0.05: facing=1 if axis>0.0 else -1
    if not attacking: velocity.x=axis*MOVE_SPEED
    else: velocity.x=move_toward(velocity.x,0.0,900.0*delta)
    if Input.is_action_just_pressed("jump") and is_on_floor(): velocity.y=JUMP_VELOCITY
    if Input.is_action_just_pressed("attack"): attack()
    if attacking:
        attack_time+=delta
        if attack_time>=0.19:
            attacking=false
            combo_window=0.55
    move_and_slide()
    queue_redraw()

func attack()->void:
    if attack_cooldown>0.0: return
    combo_stage=(combo_stage%3)+1 if combo_window>0.0 else 1
    attack_cooldown=ATTACK_COOLDOWN
    attack_time=0.0
    attacking=true
    attack_requested.emit()

func get_attack_damage()->int:
    return [22,28,38][clampi(combo_stage-1,0,2)]

func get_attack_reach()->float:
    return [104.0,118.0,138.0][clampi(combo_stage-1,0,2)]

func take_damage(amount:int)->void:
    if hurt_cooldown>0.0: return
    health=maxi(0,health-amount)
    hurt_cooldown=0.72
    attacking=false
    velocity.x=-facing*245.0
    velocity.y=-245.0
    queue_redraw()

func _draw()->void:
    var moving:=is_on_floor() and absf(velocity.x)>25.0 and not attacking
    var bob:=sin(anim_time*10.0)*2.0 if moving else sin(anim_time*2.4)*1.2
    var stride:=sin(anim_time*13.0)*5.0 if moving else 0.0
    var hurt:=hurt_cooldown>0.0
    var tint:=Color("#ffd5dc") if hurt and int(anim_time*18.0)%2==0 else Color.WHITE
    draw_set_transform(Vector2(0,bob),0.0,Vector2(float(facing),1.0))
    _draw_ellipse(Vector2(0,7),Vector2(25,6),Color(0.035,0.055,0.12,0.22))
    draw_colored_polygon(PackedVector2Array([Vector2(-9,-19),Vector2(-24,-12),Vector2(-39,8),Vector2(-34,27),Vector2(-21,21),Vector2(-8,8),Vector2(3,-3)]),Color("#273d70")*tint)
    draw_colored_polygon(PackedVector2Array([Vector2(-24,-9),Vector2(-35,9),Vector2(-29,23),Vector2(-20,17),Vector2(-14,2)]),Color("#5879ae")*tint)
    draw_line(Vector2(-32,9),Vector2(-23,18),GOLD,2.0)
    draw_circle(Vector2(-30,4),2.4,CYAN)
    draw_line(Vector2(-8,16),Vector2(-12+stride,32),INK,9.0)
    draw_line(Vector2(9,16),Vector2(13-stride,32),INK,9.0)
    draw_line(Vector2(-8,17),Vector2(-12+stride,30),BLUE,5.0)
    draw_line(Vector2(9,17),Vector2(13-stride,30),BLUE,5.0)
    draw_colored_polygon(PackedVector2Array([Vector2(-22+stride,30),Vector2(-7+stride,29),Vector2(-4+stride,38),Vector2(-9+stride,42),Vector2(-27+stride,42),Vector2(-29+stride,37)]),INK)
    draw_colored_polygon(PackedVector2Array([Vector2(7-stride,30),Vector2(21-stride,29),Vector2(27-stride,37),Vector2(24-stride,42),Vector2(7-stride,42),Vector2(3-stride,37)]),INK)
    draw_line(Vector2(-25+stride,38),Vector2(-10+stride,38),CYAN,2.0)
    draw_line(Vector2(8-stride,38),Vector2(23-stride,38),CYAN,2.0)
    draw_colored_polygon(PackedVector2Array([Vector2(-15,-21),Vector2(12,-22),Vector2(20,-5),Vector2(16,19),Vector2(4,27),Vector2(-18,20),Vector2(-22,-4)]),Color("#f0a8b5") if hurt else DEEP)
    draw_colored_polygon(PackedVector2Array([Vector2(-3,-18),Vector2(9,-16),Vector2(14,8),Vector2(7,23),Vector2(-4,17),Vector2(-8,-1)]),CREAM)
    draw_colored_polygon(PackedVector2Array([Vector2(-17,11),Vector2(-5,18),Vector2(-9,31),Vector2(-21,25)]),NAVY)
    draw_colored_polygon(PackedVector2Array([Vector2(5,18),Vector2(16,12),Vector2(20,25),Vector2(7,31)]),BLUE)
    draw_line(Vector2(-16,2),Vector2(14,2),GOLD,2.0)
    draw_line(Vector2(-13,8),Vector2(12,8),INK,2.0)
    draw_circle(Vector2(8,2),3.0,CYAN)
    draw_circle(Vector2(8,2),1.2,Color.WHITE)
    draw_colored_polygon(PackedVector2Array([Vector2(-18,-17),Vector2(-7,-24),Vector2(2,-15),Vector2(-4,-6),Vector2(-17,-7)]),Color("#7896c2"))
    draw_line(Vector2(-13,-17),Vector2(-4,-12),GOLD,2.0)
    draw_circle(Vector2(2,-34),17.0,SKIN)
    draw_circle(Vector2(17,-32),4.0,SKIN)
    draw_colored_polygon(PackedVector2Array([Vector2(-16,-39),Vector2(-13,-52),Vector2(-3,-60),Vector2(10,-57),Vector2(20,-48),Vector2(20,-35),Vector2(13,-41),Vector2(7,-46),Vector2(2,-37),Vector2(-4,-43),Vector2(-9,-33),Vector2(-17,-31)]),INK)
    draw_colored_polygon(PackedVector2Array([Vector2(-13,-47),Vector2(-4,-57),Vector2(8,-54),Vector2(16,-46),Vector2(9,-48),Vector2(3,-42),Vector2(-2,-48),Vector2(-9,-40)]),Color("#435b96"))
    draw_line(Vector2(-7,-51),Vector2(2,-56),LIGHT_BLUE,2.0)
    draw_line(Vector2(2,-48),Vector2(9,-53),LIGHT_BLUE,2.0)
    draw_colored_polygon(PackedVector2Array([Vector2(3,-40),Vector2(12,-43),Vector2(18,-37),Vector2(13,-31),Vector2(6,-34)]),Color("#20294f"))
    draw_colored_polygon(PackedVector2Array([Vector2(7,-36),Vector2(14,-36),Vector2(15,-31),Vector2(10,-29),Vector2(6,-32)]),Color("#f7ffff"))
    draw_circle(Vector2(12,-33),2.2,Color("#24b8d5"))
    draw_circle(Vector2(12.5,-33.5),1.0,INK)
    draw_line(Vector2(17,-27),Vector2(20,-26),Color("#c77f83"),1.2)
    draw_line(Vector2(-12,-46),Vector2(-18,-53),GOLD,2.0)
    draw_colored_polygon(PackedVector2Array([Vector2(-18,-59),Vector2(-15,-53),Vector2(-9,-51),Vector2(-15,-48),Vector2(-18,-42),Vector2(-21,-49),Vector2(-27,-51),Vector2(-21,-54)]),CYAN)
    draw_circle(Vector2(-18,-51),2.0,Color.WHITE)
    var familiar:=Vector2(31+sin(anim_time*2.5)*2.0,-9+cos(anim_time*3.0)*3.0)
    draw_circle(familiar,9.0,Color(0.25,0.82,1.0,0.13))
    draw_colored_polygon(PackedVector2Array([familiar+Vector2(0,-9),familiar+Vector2(3,-2),familiar+Vector2(10,0),familiar+Vector2(3,3),familiar+Vector2(0,10),familiar+Vector2(-3,3),familiar+Vector2(-10,0),familiar+Vector2(-3,-3)]),CYAN)
    draw_circle(familiar,2.0,Color.WHITE)
    if attacking:
        var alpha:=clampf(1.0-attack_time/0.19,0.0,1.0)
        var radius:=58.0+float(combo_stage)*8.0
        draw_arc(Vector2(30,-8),radius,-0.82,0.72,32,Color(0.48,0.91,1.0,alpha),4.0+combo_stage)
        draw_arc(Vector2(30,-8),radius-8.0,-0.65,0.55,28,Color(1.0,0.97,0.83,alpha*0.85),2.0)
        draw_circle(Vector2(72,-29),3.0,Color(0.75,0.98,1.0,alpha))
        draw_circle(Vector2(91,-4),2.0,Color(1.0,0.98,0.88,alpha))
    draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

func _draw_ellipse(center:Vector2,radii:Vector2,color:Color)->void:
    var points:=PackedVector2Array()
    for i in range(24):
        var angle:=TAU*float(i)/24.0
        points.append(center+Vector2(cos(angle)*radii.x,sin(angle)*radii.y))
    draw_colored_polygon(points,color)
