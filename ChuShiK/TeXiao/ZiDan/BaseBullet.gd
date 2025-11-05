class_name BaseBullet #子弹的父节点 通用父亲
extends Node2D  # 使用您的Hitbox系统

# 子弹属性
var speed: float = 500.0
var direction: Vector2 = Vector2.RIGHT
var ATK=10

@export var HitZhuangTai : String

@export var ShengMingtimer: float = 1.0  # 子弹存活时间

func _ready():
	
	# 设置子弹方向
	
	## 设置生命周期
	#timer.start(lifetime)
	await get_tree().create_timer(ShengMingtimer).timeout
	queue_free()

func get_hit_potin(hurtbox)-> int:
	#print(hurtbox)
	# 初始化攻击力减去防御力的结果
	var damage = ATK - hurtbox.DEF
	return damage
	
# 物理处理
func _physics_process(delta):
	position += direction * speed * delta
	
