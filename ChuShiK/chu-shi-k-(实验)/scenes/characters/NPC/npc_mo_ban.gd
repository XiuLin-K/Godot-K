class_name NpcMoBan
extends CharacterBody2D

enum Direction {
	LEFT = -1,
	RIGHT = +1,
}
#属性
@export_category("行为逻辑")
##是否可以闲逛
@export var XinDong: bool
##闲逛方向
@export var XinDongFangXiang: bool
##是否可以互动
@export var HuDongBool: bool
##互动类型A 不能和B一起
@export var HuDongBoolA: bool
##互动类型B 不能和A一起
@export var HuDongBoolB: bool
#对话是否进行中
var DuiHuaShiJian: bool



#如果 direction 被设置为 Direction.LEFT（值为 -1），则 graphics.scale.x 被设置为 1（因为 -(-1) 等于 1），这会导致 graphics 节点的图像水平翻转，表示敌人朝向左边。
@export var direction := Direction.RIGHT:
	set(v):
		direction = v
		if not is_node_ready():
			await ready
		graphics.scale.x = direction

@export var max_speed:float = 180
@export var acceleration: float = 2000


#拿到重力值
var defalut_gravity :=ProjectSettings.get("physics/2d/default_gravity") as float
#拿到第一帧
var is_first_tick :=false

@onready var graphics: Node2D = $Graphics
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var zhuang_tai_ji: ZhuangTaiJi = $ZhuangTaiJi
@onready var timer: Timer = $Timer

func FangXiangSuijI()-> void:
	#randi() % 2 会随机返回 0 或 1。将其乘以 2 再减去 1，这样 0 就变成了 -1，1 就变成了 1
	var FangXiang = (randi() % 2) * 2 - 1
	direction=FangXiang


func move(speed:float,delta:float) -> void:
	velocity.x = move_toward(velocity.x,speed * direction, acceleration * delta)
	velocity.y += defalut_gravity * delta
	move_and_slide()
