extends CharacterBody2D

# 角色属性
@export var speed: float = 200.0  # 移动速度
@export var jump_force: float = -400.0  # 跳跃力度
@export var gravity: float = 900.0  # 重力

func _physics_process(delta: float) -> void:
	# 初始化水平速度
	velocity.x = 0
	velocity.y = 0

	# 获取输入
	var move_direction: Vector2 = Vector2.ZERO
	move_direction.x = Input.get_action_strength("move_you") - Input.get_action_strength("move_zuo")
	move_direction.y = Input.get_action_strength("move_xia") - Input.get_action_strength("2P_S")

	# 归一化移动方向（避免斜向移动速度过快）
	if move_direction.length() > 0:
		move_direction = move_direction.normalized()

	# 应用水平移动
	velocity.x = move_direction.x * speed
	velocity.y = move_direction.y * speed

	# 处理跳跃
	if is_on_floor() and Input.is_action_just_pressed("Tiao"):
		velocity.y = jump_force

	# 应用重力（仅在未在地面时）
	if not is_on_floor():
		velocity.y += gravity * delta

	# 移动角色
	move_and_slide()
