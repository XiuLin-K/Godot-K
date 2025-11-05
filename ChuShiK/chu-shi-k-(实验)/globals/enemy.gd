class_name  Enemy
extends CharacterBody2D

enum Direction {
	LEFT = -1,
	RIGHT = +1,
}

#属性
@export_category("属性")
##攻击力
@export var ATK: int =15
##防御力
@export var DEF: int =0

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

@onready var graphics: Node2D = $Graphics
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var zhuang_tai_ji: ZhuangTaiJi = $ZhuangTaiJi
@onready var stats: Stats = $Stats


func move(speed:float,delta:float) -> void:
	velocity.x = move_toward(velocity.x,speed * direction, acceleration * delta)
	velocity.y += defalut_gravity * delta
	move_and_slide()
