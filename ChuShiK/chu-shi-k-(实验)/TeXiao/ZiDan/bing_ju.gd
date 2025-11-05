extends BaseBullet  # 继承修改后的BaseBullet
@onready var animation_player: AnimationPlayer = $AnimationPlayer
#攻击的抽象
@onready var collision_shape_2d: CollisionShape2D = $Hitbox/CollisionShape2D

var JiaSu=false

#目标大小
var target_scale: Vector2 = Vector2(1.0, 1.0) 
#
var scaling_speed: float = 0.8

# 定义碰撞体启用状态的变量，初始为false（禁用状态）
var collision_enabled: bool = false
# 定义计时器变量，用于记录时间累积，初始为0.0
var collision_timer: float = 0.0


func _ready():
	# 设置特有属性
	self.visible=false
	self.scale = Vector2(0.1, 0.1)
	await get_tree().create_timer(0.01).timeout
	ATK=20
	speed = 50.0
	animation_player.play("A")
	self.visible=true
	super._ready()
# 可以添加火球特有逻辑



func _physics_process(delta):
	super._physics_process(delta)
	# 缩放动画：使用线性插值平滑过渡到目标大小
	# self.scale - 当前节点的缩放值
	# target_scale - 目标缩放值
	# scaling_speed * delta - 根据帧间隔时间计算的过渡速度
	self.scale = self.scale.lerp(target_scale, scaling_speed * delta)
	# 碰撞体闪烁逻辑开始
	# 累积时间：将上一帧到这一帧的时间间隔加到计时器上
	collision_timer += delta
	# 检查计时器是否达到0.2秒（200毫秒）
	if collision_timer >= 0.15:
		# 重置计时器为0，重新开始计时
		collision_timer = 0.0
		# 切换碰撞使能状态：true变false，false变true
		collision_enabled = !collision_enabled
		collision_shape_2d.disabled = !collision_enabled
	
	#print(collision_shape_2d.disabled)
	
	
func _on_hitbox_hit(hurtbox: Variant,hit_position, hurt_shape_position) -> void:
	speed=0
