extends HBoxContainer

@export var stats:Stats

#血条
@onready var health_bar: TextureProgressBar = $HealthBar
@onready var eased_health_bar: TextureProgressBar = $HealthBar/EasedHealthBar
@onready var bei_jing: TextureProgressBar = $HealthBar/BeiJing

# 记录上一次的血量（用于判断是掉血还是回血）
var previous_health: float = 0.0

func _ready() -> void:
	#如果没有在场景里引用stats ， 那就引用game里的
	if not stats:
		stats = Game.k_stats
	#连接信号
	stats.health_BianDong.connect(update_health)
	previous_health = stats.health  # 初始化上一次的血量
	update_health(true)
	
	tree_exited.connect(func():
		stats.health_BianDong.disconnect(update_health)
	)

func update_health(skip_anim := false)-> void:

		#当前血量 因为stats里的血量是整数， 整数除以成熟只会是成熟，又因为血条设置了浮点数所以要强制转换
	var DangQianXieLiang := stats.health / float(stats.max_health)
	health_bar.value = DangQianXieLiang
	
	# 判断血量是否减少（掉血时才闪白）
	if stats.health < previous_health:
		flash_health_bar()
	
	if skip_anim:
		eased_health_bar.value=DangQianXieLiang
	else:
		# 平滑过渡血条
		create_tween().tween_property(eased_health_bar,"value",DangQianXieLiang,1)
	
	# 触发闪白效果

# 闪白效果函数
func flash_health_bar():
	# 1. 获取 health_bar 的材质（必须是 ShaderMaterial）
	var mat = health_bar.material as ShaderMaterial
	if not mat:
		return  # 如果没有材质，直接返回
	
	# 2. 设置 whiten_amount 并创建动画
	var tween = create_tween()
	tween.tween_property(mat, "shader_parameter/whiten_amount", 1, 0.1)  # 快速变白
	tween.tween_property(mat, "shader_parameter/whiten_amount", 0.0, 0.1)  # 缓慢恢复
	tween.tween_property(mat, "shader_parameter/whiten_amount", 1, 0.1)  # 快速变白
	tween.tween_property(mat, "shader_parameter/whiten_amount", 0.0, 0.1)  # 缓慢恢复
