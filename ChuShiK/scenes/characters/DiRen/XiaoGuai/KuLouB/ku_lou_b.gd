extends Enemy

@onready var shang_hai_wei_zhi_top: Marker2D = $ShangHaiWeiZhi_Top
# 受击特效属性
@export var HurtTeXiao_scenes: Dictionary = {
	"A": preload("res://TeXiao/Hurt/hurt_te_xiao_a.tscn")
}
@onready var player_checker: RayCast2D = $Graphics/PlayerChecker
@onready var floor_checker: RayCast2D = $Graphics/FloorChecker
@onready var wall_checker: RayCast2D = $Graphics/WallChecker
@onready var chou_hen_timer: Timer = $ChouHenTimer
@onready var attack_cast_2d: RayCast2D = $Graphics/AttackCast2D



enum State{
	Idle,
	Walk,
	Hurt,
	Attack1,
	Attack2,
	Die,
	ZhuiSha, #追杀玩家
	XiuXi, #攻击后休息间隙
}

#常量 被击退的速度
const KNOCKBACK_AMOUNT := 20

#待处理的伤害
var pending_damage: Damage
# 当前选择的受击特效类型
var HurtTeXiao_type: String

#特效冷却
var can_shoot: bool = true
@export var shoot_cooldown: float = 0.3
var is_reloading: bool = false

#是否看见了玩家，如果没有看见任何东西则返回false
func can_see_player() -> bool:
	if not player_checker.is_colliding():
		return false
#	如果碰到了东西，则通过get_collider()来判断碰到的是什么
	return player_checker.get_collider() is K

func Attack_can_player() -> bool:
	if not attack_cast_2d.is_colliding():
		return false
	return attack_cast_2d.get_collider() is K

func tick_physics(state:State,delta:float)-> void:
	match state:
		State.Idle,State.Hurt,State.Die,State.Attack1,State.Attack2,State.XiuXi:
			move(0.0,delta)
		State.Walk:
			move(100,delta)
		State.ZhuiSha:
			AiXunLuWuLi(delta)
			#当玩家出现时则一直保持启动计时，直到玩家离开
			if can_see_player():
				chou_hen_timer.start()

func get_next_state(state: State) -> int:
	#死亡
	if stats.health <=0:
		return ZhuangTaiJi.KEEP_CURRENT if state == State.Die else State.Die
	
	#如果有任何待处理的伤害 进入受伤逻辑里处理
	if pending_damage:
		return State.Hurt
	#行为逻辑
		#如果视野检测不倒玩家就开启仇恨计时器的倒计时,如果倒计时归0那么返回闲置相反检测到就停止倒计时
	match state:
		State.Idle:
			if zhuang_tai_ji.state_time>randi_range(1,3) :
				return State.Walk	
			if can_see_player():
				return State.ZhuiSha
			if  Attack_can_player():
				return State.Attack1
		#当野猪遇到墙壁，或者脚下是悬崖的场合，进入站立状态
		State.Walk:
			if can_see_player():
				return State.ZhuiSha
			if wall_checker.is_colliding() or not floor_checker.is_colliding():
				return State.Idle
			if Attack_can_player():
				return State.Attack1
		State.Hurt:
			if not animation_player.is_playing():
				return State.ZhuiSha
		State.ZhuiSha:
			if not can_see_player() and chou_hen_timer.is_stopped():
				_start_timer.stop()
				_path.clear()
				_prev_target = null
				_target = null # 启动路径查找定时器
				return State.Idle
			if Attack_can_player():
				return State.Attack1
		State.Attack1:
			if not animation_player.is_playing():
				return State.XiuXi
		State.XiuXi:
			if zhuang_tai_ji.state_time>randi_range(1,2):
				return State.ZhuiSha
				
	return ZhuangTaiJi.KEEP_CURRENT

func transition_state(from:State, to :State) -> void:
	match to:
		State.Idle:
			animation_player.play("Idle")
			if wall_checker.is_colliding() and not can_see_player():
				direction *= -1
		State.XiuXi:
			animation_player.play("Idle")
				
		State.Walk:
			animation_player.play("Walk")
			#如果前面是悬崖则转身
			if not floor_checker.is_colliding():
				direction *= -1
#				强制更新缓存内的值
				floor_checker.force_raycast_update()
				
		State.Attack1:
			animation_player.play("Attack1")
		State.Attack2:
			animation_player.play("Attack2")
			
		State.Hurt:
			#伤害数字
			shang_hai_wei_zhi_top.popup(pending_damage.amoubt)
			animation_player.play("Hurt")
			#扣血
			stats.health -= pending_damage.amoubt
			var dir := pending_damage.source.global_position.direction_to(global_position)
			if dir.x > 0:
				direction = Direction.LEFT
			else:
				direction = Direction.RIGHT
			pending_damage=null
			chou_hen_timer.start()
			
		State.ZhuiSha:
			animation_player.play("Walk")
			_start_timer.start()
		State.Die:
			animation_player.play("Die")

#获取命中点 / 用来获取这个角色的攻击力等属性
func get_hit_potin(hurtbox)-> int:
	#print(hurtbox)
	# 初始化攻击力减去防御力的结果
	var damage = ATK - hurtbox.DEF
	
	return damage


func _on_hurtbox_hurt(hitbox: Variant, hurtbox: Variant, hit_position: Variant, hurt_shape_position: Variant) -> void:
	#判断攻击的方式
	if hitbox.owner.HitZhuangTai:
		if hitbox.owner.HitZhuangTai=="PuGong":
			HurtTeXiao_type="A"
	pending_damage =Damage.new()
	#获取要扣的伤害
	pending_damage.amoubt=hitbox.owner.get_hit_potin(hurtbox.owner)
	#获取伤害的来源
	pending_damage.source=hitbox.owner
	HurtTeXiao_bullet(hit_position)
	#print("伤害来源",hitbox.owner)

# 发射受击特效方法
func HurtTeXiao_bullet(WeiZhi:Vector2):
 # 使用当前选择的子弹类型
	#如果不匹配就返回
	if not HurtTeXiao_scenes.has(HurtTeXiao_type):
		return
	
	# 实例化子弹
	var bullet_instance = HurtTeXiao_scenes[HurtTeXiao_type].instantiate()
	# 设置子弹属性
	bullet_instance.position = WeiZhi
	bullet_instance.scale.x = graphics.scale.x
	bullet_instance.visible=true
	# 进入冷却
	can_shoot = false
	if HurtTeXiao_type:
		bullet_instance.DongHua(HurtTeXiao_type)
	HurtTeXiao_type=""
	get_parent().add_child(bullet_instance)
	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true
