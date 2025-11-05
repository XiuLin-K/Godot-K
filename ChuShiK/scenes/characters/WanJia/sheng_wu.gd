class_name ShengWu
extends CharacterBody2D

enum Direction {
	LEFT = -1,
	RIGHT = +1,
}

#属性
#攻击力
@export var ATK: int =2
#防御力
@export var DEF: int =2



#如果 direction 被设置为 Direction.LEFT（值为 -1），则 graphics.scale.x 被设置为 1（因为 -(-1) 等于 1），这会导致 graphics 节点的图像水平翻转，表示敌人朝向左边。
@export var direction := Direction.LEFT:
	set(v):
		direction = v
		if not is_node_ready():
			await ready
		graphics.scale.x = direction

#@export var max_speed:float = 180
##加速数值
#@export var acceleration: float = 2000

#拿到重力值
#var defalut_gravity :=ProjectSettings.get("physics/2d/default_gravity") as float

@onready var graphics: Node2D = $Graphics
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var zhuang_tai_ji: ZhuangTaiJi = $ZhuangTaiJi
@onready var stats: Stats = $Stats

#移动  速度，加速度，帧数
func move(gravity:float,speed:float,acceleration:float,delta:float) -> void:
	var movement :=Input.get_axis("move_zuo","move_you")
	velocity.x = move_toward(velocity.x,movement * speed, acceleration * delta)
	velocity.y += gravity * delta
	if not is_zero_approx(movement):
		direction=Direction.LEFT if movement<0 else Direction.RIGHT
	move_and_slide()

func move25(speed: float, acceleration: float, delta: float) -> void:
	# 获取水平和垂直输入
	var horizontal_input := Input.get_axis("move_zuo", "move_you")
	var vertical_input := Input.get_axis("move_shang", "move_xia")
	# 创建输入向量
	var input_vector := Vector2(horizontal_input, vertical_input)
	# 应用水平移动
	velocity.x = move_toward(velocity.x, input_vector.x * speed, acceleration * delta)
	# 应用垂直移动（不包括重力）
	velocity.y = move_toward(velocity.y, input_vector.y * speed, acceleration * delta)    
	
	if not is_zero_approx(input_vector.x):
		direction = Direction.LEFT if input_vector.x < 0 else Direction.RIGHT
	
	move_and_slide()

func stand(gravity:float,acceleration:float,delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
	velocity.y += gravity * delta
	move_and_slide()
