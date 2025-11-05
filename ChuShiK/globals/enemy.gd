class_name  Enemy
extends CharacterBody2D

enum Direction {
	LEFT = -1,
	RIGHT = +1,
}

@onready var graphics: Node2D = $Graphics
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var zhuang_tai_ji: ZhuangTaiJi = $ZhuangTaiJi
@onready var stats: Stats = $Stats
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

#属性
@export_category("属性")
##攻击力
@export var ATK: int =15
##防御力
@export var DEF: int =0
##移动速度
@export var max_speed:float = 180
##线性加速度
@export var acceleration: float = 2000
##追杀速度
@export var ZhuiShaSPEED: float = 180  # 移动速度
const JUMP_VELOCITY: float = -400.0 # 大跳跃力度
const SMALL_JUMP_VELOCITY: float = -340.0  # 中跳跃力度
const TINY_JUMP_VELOCITY: float = -190.0 # 小跳跃力度
const JUMP_DISTANCE_HEIGHT_THRESHOLD: float = 120.0  # 跳跃距离高度阈值

#如果 direction 被设置为 Direction.LEFT（值为 -1），则 graphics.scale.x 被设置为 1（因为 -(-1) 等于 1），这会导致 graphics 节点的图像水平翻转，表示敌人朝向左边。
@export var direction := Direction.RIGHT:
	set(v):
		direction = v
		if not is_node_ready():
			await ready
		graphics.scale.x = direction


const TILE_MAP_GROUP_NAME: String = "tile_map_layer_pathfind"  # 瓦片地图路径查找组的名称

# 从项目设置中获取重力值，与RigidBody2D节点同步
#var gravity :=ProjectSettings.get("physics/2d/default_gravity") as float
var defalut_gravity :=ProjectSettings.get("physics/2d/default_gravity") as float

# 变量声明
var _path_find_2d: TileMapLayerPathFind						 # 路径查找系统引用
var _path: Array[TileMapLayerPathFind.PointInfo] = [] 	 	 # 存储路径点的数组
var _target: TileMapLayerPathFind.PointInfo = null	 		 # 当前目标点	
var _prev_target:TileMapLayerPathFind.PointInfo = null		 # 前一个目标点
var _start_timer: Timer		 # 路径查找定时器
var _player: K		 # 玩家引用

 # 获取路径查找系统和玩家节点
func _ready() -> void:
	 # 获取根节点并连接信号
	#var root_node = get_tree().root.get_child(0)  # 获取场景根节点
	#if root_node.has_signal("scene_fully_loaded"):
		#root_node.scene_fully_loaded.connect(_on_scene_fully_loaded)
	#else:
		#push_error("根节点没有 scene_fully_loaded 信号")
	_path_find_2d = get_tree().get_first_node_in_group(TILE_MAP_GROUP_NAME) as TileMapLayerPathFind
	# 从父节点获取玩家节点
	_player = get_parent().get_node("K") as K
	# 获取路径查找定时器节点
	_start_timer = get_node("PathFindTimer")

##场景完全加载完成，现在可以安全初始化
#func _on_scene_fully_loaded():
		## 通过组名获取第一个路径查找系统实例
#

func move(speed:float,delta:float) -> void:
	velocity.x = move_toward(velocity.x,speed * direction, acceleration * delta)
	velocity.y += defalut_gravity * delta
	move_and_slide()

# 移动到路径中的下一个点
func go_to_next_point_in_path() -> void:
	# 如果路径为空，清空目标点
	if _path.size() <= 0:
		_prev_target = null
		_target = null
		return

	# 将当前目标设为前一个目标，从路径末尾取出新目标
	_prev_target = _target
	_target = _path.pop_back()

# 执行路径查找
func do_path_finding() -> void:
	
	var collision_global_position = collision_shape_2d.global_position
	
	# 将玩家位置转换为瓦片坐标
	var player_tile_position = _path_find_2d.local_to_map(_player.position)
	# 获取从当前位置到玩家位置的平台2D路径
	_path = _path_find_2d.get_platform_2d_path(collision_global_position, _path_find_2d.map_to_local(player_tile_position))
	# 开始移动到路径中的第一个点
	go_to_next_point_in_path()

 #物理处理函数，每帧调用
func AiXunLuWuLi(delta:float) -> void:
	var direction2: Vector2 = Vector2.ZERO	# 移动方向向量
	
		#启动
			#_start_timer.start()  # 路径查找定时器

		#停止寻路
			#_start_timer.stop()
			#_path.clear()
			#_prev_target = null
			#_target = null # 启动路径查找定时器
	
	## 如果不在地面上，应用重力
	if not is_on_floor():
		velocity.y += defalut_gravity * delta # 根据重力加速度更新Y轴速度

	# 如果有当前目标点
	if _target != null:
		## 使用碰撞形状的位置进行检测
		#var effective_position = collision_shape_2d.global_position
		# 如果目标点在当前位置右侧（留5像素容差）
		if _target.graph_position.x - 5 > collision_shape_2d.global_position.x:
			direction2.x = 1.0
		# 如果目标点在当前位置左侧（留5像素容差）
		elif _target.graph_position.x + 5 < collision_shape_2d.global_position.x:
			direction2.x = -1.0
		# 如果已经到达目标点附近
		else:
			# 如果在地面上，移动到下一个点并跳跃
			if is_on_floor():
				go_to_next_point_in_path() # 获取下一个目标点
				jump() # 执行跳跃逻辑

	# 应用水平移动
	if direction2 != Vector2.ZERO:
		#velocity.x = direction2.x * ZhuiShaSPEED # 根据方向和速度设置水平速度
		velocity.x = move_toward(velocity.x,ZhuiShaSPEED * direction2.x,acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, ZhuiShaSPEED) # 如果没有移动方向，逐渐减速到0
	
	if velocity.x > 0:
		direction = Direction.RIGHT
	elif velocity.x < 0 :
		direction = Direction.LEFT
	# 应用移动并处理碰撞
	move_and_slide()



# 检查是否是从右边缘跳到左边缘
func jump_right_edge_to_left_edge() -> bool:
	# 条件：前一个点是右边缘，当前点是左边缘，
	# 且前一个点Y坐标小于等于当前点（向下或平级移动），
	# 且前一个点X坐标小于当前点（向右移动）
	if _prev_target.is_right_edge and _target.is_left_edge \
	and _prev_target.graph_position.y <= _target.graph_position.y \
	and _prev_target.graph_position.x < _target.graph_position.x:
		return true # 需要执行边缘到边缘跳跃
	return false # 不需要特殊跳跃
# 检查是否是从左边缘跳到右边缘
func jump_left_edge_to_right_edge() -> bool:
	# 条件：前一个点是左边缘，当前点是右边缘，
	# 且前一个点Y坐标小于等于当前点（向下或平级移动），
	# 且前一个点X坐标大于当前点（向左移动）
	if _prev_target.is_left_edge and _target.is_right_edge \
	and _prev_target.graph_position.y <= _target.graph_position.y \
	and _prev_target.graph_position.x > _target.graph_position.x:
		return true  # 需要执行边缘到边缘跳跃
	return false # 不需要特殊跳跃

# 执行跳跃逻辑
func jump() -> void:
	# 如果缺少必要的信息，直接返回
	if _prev_target == null or _target == null or _target.is_position_point:
		return

	# 跳过跳跃的情况1：前一个目标在上方且距离低于阈值
	if _prev_target.graph_position.y < _target.graph_position.y \
	and _prev_target.graph_position.distance_to(_target.graph_position) < JUMP_DISTANCE_HEIGHT_THRESHOLD:

		return

	# 跳过跳跃的情况2：目标是下方的下落点
	if _prev_target.graph_position.y < _target.graph_position.y and _target.is_fall_tile:
		return

	# 新增：检查是否真的需要向上跳跃（添加容差）
	var needs_upward_jump = false
	if _prev_target.graph_position.y > _target.graph_position.y:
		var height_diff = _prev_target.graph_position.y - _target.graph_position.y
		# 只有高度差大于一个阈值才认为是真正的向上跳跃
		if height_diff > 15:  # 15像素容差，避免微小高度差误判
			needs_upward_jump = true
			#print("需要向上跳跃，高度差: ", height_diff)

	# 确定是否需要跳跃：向上移动或边缘到边缘跳跃
	if needs_upward_jump or jump_right_edge_to_left_edge() or jump_left_edge_to_right_edge():
		# 计算高度差（以瓦片为单位）
		var height_distance: int = \
			_path_find_2d.local_to_map(_target.graph_position).y - _path_find_2d.local_to_map(_prev_target.graph_position).y
		
		# 根据高度差选择跳跃力度
		if abs(height_distance) <= 1:
			velocity.y = TINY_JUMP_VELOCITY
			print("小跳")
		elif abs(height_distance) >= 2 and  abs(height_distance) <=3:
			velocity.y = SMALL_JUMP_VELOCITY
			print("中跳")
		else:
			velocity.y = JUMP_VELOCITY
			print("大跳")
			
# 路径查找定时器超时回调
func _on_path_find_timer_timeout() -> void:
	# 如果在地面上，执行路径查找
	if is_on_floor():
		do_path_finding()

#角色死亡
func die() -> void:
	#died.emit()
	queue_free()
