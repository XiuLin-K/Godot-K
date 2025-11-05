extends CharacterBody2D

var move_velocity = Vector2.ZERO
var speed = 200  # 角色移动速度
var gravity = 500  # 重力大小

func _physics_process(delta):
	# 获取输入方向
	var direction = Vector2.ZERO
	if Input.is_action_pressed("move_you"):
		direction.x += 1
	if Input.is_action_pressed("move_zuo"):
		direction.x -= 1
	if Input.is_action_pressed("move_shang"):
		direction.y -= 10
	if Input.is_action_pressed("move_xia"):
		direction.y += 1

	# 如果没有碰撞，更新速度并移动角色
	if direction.length() > 0:
		direction = direction.normalized()
		move_velocity = direction * speed
	else:
		move_velocity = Vector2.ZERO

	# 检测碰撞并移动
	var collision = move_and_collide(move_velocity * delta)
	if collision:
		# 如果发生碰撞，停止移动
		move_velocity = Vector2.ZERO

	# 设置重力
	if not Input.is_action_pressed("move_shang"):
		velocity.y += gravity * delta

	# 移动角色
	move_and_slide()

func _ready():
	# 设置重力强度
	gravity = 500  # 可以根据需要调整重力强度
