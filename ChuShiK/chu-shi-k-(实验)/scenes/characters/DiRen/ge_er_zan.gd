extends Enemy

enum State{
	IDLE,
	QianJing,
	laChe,
	GongJi,
	QingJi_1,
	QingJi_2,
	ZhongJi_1,
	ZhuanSheng,
	ShouJi_Qing,
	Die,
}

#常量 被击退的速度
const KNOCKBACK_AMOUNT := 212.0

#待处理的伤害
var pending_damage: Damage


@onready var player_checker: RayCast2D = $Graphics/Sprite2D/PlayerChecker

func tick_physics(state:State,delta:float)-> void:
	match state:
		State.IDLE,State.GongJi,State.ZhuanSheng,State.ShouJi_Qing,State.Die:
			move(0.0,delta)
			
		State.QianJing:
			move(max_speed /3,delta)
		
		State.QingJi_1:
			move(0.0,delta)

func get_next_state(state: State) -> int:
	if stats.health <=0:
		return ZhuangTaiJi.KEEP_CURRENT if state == State.Die else State.Die
	
	#如果有任何待处理的伤害 进入受伤逻辑里处理
	if pending_damage:
		return State.ShouJi_Qing
	
	#拿到玩家的位置
	var player_position =QuanJuPlayer.get_player_position()

	#if player_checker.is_colliding():
		#return State.GongJi
	
	var ChaoXiang = -1 if player_position.x < self.global_position.x else 1
	
	match state:
		State.IDLE:
			if direction!=ChaoXiang:
				return State.ZhuanSheng
			#if zhuang_tai_ji.state_time > 2:
				#return State.QianJing
		
		State.QianJing:
			if direction!=ChaoXiang:
				return State.ZhuanSheng
			if player_checker.is_colliding():
				return State.GongJi

		State.GongJi:
			return State.QingJi_1
	
		State.QingJi_1:
			if not animation_player.is_playing():
				return State.IDLE if not player_checker.is_colliding() else State.GongJi
	
		State.ZhuanSheng:
			direction=ChaoXiang
			if  zhuang_tai_ji.state_time > 1:
				return State.IDLE
		
		State.ShouJi_Qing:
			if not animation_player.is_playing():
				return State.IDLE
		
	return ZhuangTaiJi.KEEP_CURRENT

func transition_state(from:State, to :State) -> void:
	#print("[%s] %s => %s" % [
		#Engine.get_physics_frames(),
		#State.keys()[from] if from != -1 else "<START>",
		#State.keys()[to],
	#])
	
	match to:
		State.IDLE:
			animation_player.play("IDLE")
			
		State.QianJing:
			animation_player.play("QianZou")
			
		State.QingJi_1:
			animation_player.play("QingJi_1")
			
		#--外网哥尔赞原作者没有画转身素材，我也懒得画了
		#State.ZhuanSheng:
			#direction=ChaoXiang
		
		State.ShouJi_Qing:
			animation_player.play("ShouJi_Qing")
			
			stats.health -= pending_damage.amoubt
			
			#被击退的逻辑
			#从伤害来源的位置指向自己的位置
			var dir := pending_damage.source.global_position.direction_to(global_position)
			#被击退的速度
			velocity = dir * KNOCKBACK_AMOUNT
			
			if dir.x >0:
				direction=Direction.LEFT
			else:
				direction=Direction.RIGHT
			
			pending_damage=null
			
		State.Die:
			animation_player.play("Die")
		
##朝向

#获取命中点 / 用来获取这个角色的攻击力等属性
func get_hit_potin(hurtbox)-> int:
	#print(hurtbox)
	# 初始化攻击力减去防御力的结果
	var damage = ATK - hurtbox.DEF
	
	return damage

func _on_hurtbox_hurt(hitbox: Hitbox,hurtbox:Hurtbox) -> void:
	#新建Damage对象
	pending_damage =Damage.new()
	#获取要扣的伤害
	pending_damage.amoubt=hitbox.owner.get_hit_potin(hurtbox.owner)
	#获取伤害的来源
	pending_damage.source=hitbox.owner
	#print("伤害来源",hitbox.owner)
	
	 # 实例化粒子效果
	#var hit_effect = load("res://TeXiao/DaJiTeXiao/di_jia_bei_te_xiao.tscn").instantiate()
	 # 将粒子效果添加到场景中
	#get_parent().add_child(hit_effect)
	 # 设置粒子效果的位置为命中位置
	#hit_effect.global_position = hurtbox.global_position
	 # 播放粒子效果
	#hit_effect.emitting = true	


func die()-> void:
	queue_free()
