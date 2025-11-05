extends Node

#存档
const SAVE_PATH := "user://data.sav"
#游戏配置 ini 是一种非常常见的配置格式
const CONFIG_PATH :="user://config.ini"

#字典
#场景的名称 =》{
# enemies_alive =>{敌人的路径}
# enemies_HP => {敌人的血量}
#}
var world_states :={}

#定义摄像头震动信号
signal camera_should_shake(amount:float)

@onready var k_stats: Stats = $K_Stats

@onready var color_rect: ColorRect = $ColorRect

#玩家默认的Stats
@onready var MoRen_K_stats := k_stats.to_dict()

func _ready() -> void:
	color_rect.color.a=0
	#加载配置
	load_config()

#场景切换的函数 参数 目标的地图路径 ， 传送置
#func change_scene(path:String,params:={}) -> void:
	##获取到游戏的场景树
	#var tree := get_tree()
	#
	##在转场开始之前，把游戏暂停下来
	#tree.paused=true
	#
	##创建一个twin 补帧动画 取名为 tween
	#var tween :=create_tween()
	##设置 tween 不收暂停影响
	#tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	##设置颜色通道a在0.2秒内变成1 慢慢的变成黑色不透明
	#tween.tween_property(color_rect,"color:a",1,1)
	##该 Tween(tween) 完成所有补间时发出，也就是播放完动画场景之后再切换场景
	#await tween.finished
	#
	##在切换场景之前拿到旧场景的名称
	## tree= 返回包含该节点的 SceneTree , current_scene= 当前加载的主场景的根节点  ,scene_file_path= 原始场景的文件路径 
	## get_file= 如果该字符串是有效的文件路径，则返回文件名，包括扩展名 , get_basename = 除去扩展名
	##如果说当前场景类名是DiTuLouJi2D
	#if tree.current_scene is DiTuLouJi2D:
		#var old_name := tree.current_scene.scene_file_path.get_file().get_basename()
		#world_states[old_name] = tree.current_scene.to_dict()
	#
	#
	##切换场景
	##tree.change_scene_to_file(path)
	#print(path)
	#ResourceLoader.load_threaded_request(path)
	#ResourceLoader.load_threaded_get(path)
#
	##等待 tree_changed 信号
	##tree_changed : 每当该树的层次结构发生变化（节点被移动、重命名等）时发出。
	#await tree.tree_changed
	#
	#if "init" in params:
		#params.init.call()
		#
	##切换场景之后
	#if tree.current_scene is DiTuLouJi2D:
		##拿到场景名字
		#var new_name := tree.current_scene.scene_file_path.get_file().get_basename()
		#if new_name in world_states:
			#tree.current_scene.from_dict(world_states[new_name])
		#
		##调试信息，查看当前组内有哪些位置
		##print(tree.get_nodes_in_group("entry_opints"))
		##print(params)
		##遍历
		##获取到新的场景里面所有位于entry_opints这个分组里面的节点
		#if "entry_opint" in params:
			#for node in tree.get_nodes_in_group("entry_opints"):
				##如果说当前这个节点的名称是我们想要的
				#if node.name ==params.entry_opint:
					##current_scene当前加载的主场景的根节点 update_player 
					##注意点: 在互动里切换场景的时候，要单独用HuDongHuoQu_game函数,否则update_player数据会不同报错,
					#tree.current_scene.update_player(node.global_position,node.direction,params.data.player.XingTai)
					#break
		#if "position" in params and "direction" in params:
			#tree.current_scene.update_player(params.position,params.direction,params.XingTai)
	#
	#tree.paused=false	
	#
	#tween =create_tween()
	#tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	#tween.tween_property(color_rect,"color:a",0,1)
func change_scene(path:String,params:={}) -> void:
	#获取到游戏的场景树
	var tree := get_tree()
	
	#在转场开始之前，把游戏暂停下来
	tree.paused=true
	
	#创建一个twin 补帧动画 取名为 tween
	var tween :=create_tween()
	#设置 tween 不收暂停影响
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	#设置颜色通道a在0.2秒内变成1 慢慢的变成黑色不透明
	tween.tween_property(color_rect,"color:a",1,1)
	#该 Tween(tween) 完成所有补间时发出，也就是播放完动画场景之后再切换场景
	await tween.finished
	
	#在切换场景之前拿到旧场景的名称
	# tree= 返回包含该节点的 SceneTree , current_scene= 当前加载的主场景的根节点  ,scene_file_path= 原始场景的文件路径 
	# get_file= 如果该字符串是有效的文件路径，则返回文件名，包括扩展名 , get_basename = 除去扩展名
	#如果说当前场景类名是DiTuLouJi2D
	if tree.current_scene is DiTuLouJi2D:
		var old_name := tree.current_scene.scene_file_path.get_file().get_basename()
		world_states[old_name] = tree.current_scene.to_dict()
	
	
	#切换场景 - 添加加载状态检查
	print("开始加载场景: ", path)
	ResourceLoader.load_threaded_request(path)
	
	# 等待资源加载完成
	var load_status = ResourceLoader.load_threaded_get_status(path)
	while load_status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		print("场景加载中...")
		await get_tree().create_timer(0.1).timeout  # 每0.1秒检查一次
		load_status = ResourceLoader.load_threaded_get_status(path)
	
	# 检查加载结果
	if load_status == ResourceLoader.THREAD_LOAD_LOADED:
		print("场景加载完成")
		var scene_resource = ResourceLoader.load_threaded_get(path)
		if scene_resource:
			tree.change_scene_to_packed(scene_resource)
		else:
			print("错误: 加载的场景资源为null")
			# 恢复游戏并退出函数
			tree.paused = false
			var recovery_tween = create_tween()
			recovery_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			recovery_tween.tween_property(color_rect, "color:a", 0, 1)
			return
	elif load_status == ResourceLoader.THREAD_LOAD_FAILED:
		print("错误: 场景加载失败 - ", path)
		# 恢复游戏并退出函数
		tree.paused = false
		var recovery_tween = create_tween()
		recovery_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		recovery_tween.tween_property(color_rect, "color:a", 0, 1)
		return
	else:
		print("错误: 未知的加载状态 - ", load_status)
		tree.paused = false
		var recovery_tween = create_tween()
		recovery_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		recovery_tween.tween_property(color_rect, "color:a", 0, 1)
		return

	#等待 tree_changed 信号
	#tree_changed : 每当该树的层次结构发生变化（节点被移动、重命名等）时发出。
	#await tree.tree_changed
	
	if "init" in params:
		params.init.call()
		
	#切换场景之后
	if tree.current_scene is DiTuLouJi2D:
		#拿到场景名字
		var new_name := tree.current_scene.scene_file_path.get_file().get_basename()
		if new_name in world_states:
			tree.current_scene.from_dict(world_states[new_name])
		
		#调试信息，查看当前组内有哪些位置
		#print(tree.get_nodes_in_group("entry_opints"))
		#print(params)
		#遍历
		#获取到新的场景里面所有位于entry_opints这个分组里面的节点
		if "entry_opint" in params:
			for node in tree.get_nodes_in_group("entry_opints"):
				#如果说当前这个节点的名称是我们想要的
				if node.name ==params.entry_opint:
					#current_scene当前加载的主场景的根节点 update_player 
					#注意点: 在互动里切换场景的时候，要单独用HuDongHuoQu_game函数,否则update_player数据会不同报错,
					tree.current_scene.update_player(node.global_position,node.direction,params.data.player.XingTai)
					break
		if "position" in params and "direction" in params:
			tree.current_scene.update_player(params.position,params.direction,params.XingTai)
	
	tree.paused=false	
	
	tween =create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(color_rect,"color:a",0,1)

#摄像头震动信号助发射函数
func shake_camera(amount:float) -> void:
	camera_should_shake.emit(amount)

#存档函数
func save_game() ->void:
	#手动获取先获取一次当前场景路径
	var scene := get_tree().current_scene #拿到当前场景
	var scene_name := scene.scene_file_path.get_file().get_basename() #拿到这个场景的名称
	world_states[scene_name] = scene.to_dict() #拿到这个名称对应的数据
	
	var data :={
		world_states=world_states, #场景数据
		stats=k_stats.to_dict(), #玩家血量数据
		scene=scene.scene_file_path, #当前场景的路径 /保存当前的场景
		player={ 	#玩家数据 /玩家相关数据 大写K
			direction=scene.k.direction, #朝向
			XingTai=scene.k.XingTai,
			position={		#全局位置 因为全局位置是Vector2数据类型，不是json支持的数据类型，所以要转换
				x=scene.k.global_position.x,
				y=scene.k.global_position.y,
			},
		},
	}
	var json :=JSON.stringify(data)
	var file :=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if not file:
		return
	file.store_string(json)

#读档函数
func load_game()->void:
	var file :=FileAccess.open(SAVE_PATH,FileAccess.READ)
	if not file:
		return
	
	var json := file.get_as_text()
	var data :=JSON.parse_string(json) as Dictionary

	
	change_scene(data.scene,{
		direction=data.player.direction,
		XingTai=data.player.XingTai,
		position=Vector2(
			data.player.position.x,
			data.player.position.y,
		),
		init=func ():
			world_states=data.world_states
			k_stats.from_dict(data.stats)
	})

#新建游戏
func new_game()-> void:
	change_scene("res://scenes/levels/ce_shi_chang_di.tscn",{
		init=func ():
			world_states={}
			k_stats.from_dict(MoRen_K_stats)
	})

#测试
#func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("ui_cancel"):
		#load_game()
#返回菜单
func back_to_title()-> void:
	change_scene("res://scenes/world/cai_dan_01.tscn")
	
#判断是否有存档
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

#互动函数临时获取函数
func HuDongHuoQu_game() ->Dictionary:
	#手动获取先获取一次当前场景路径
	var scene := get_tree().current_scene #拿到当前场景的根节点
	var scene_name := scene.scene_file_path.get_file().get_basename() #拿到这个场景的名称
	world_states[scene_name] = scene.to_dict() #拿到这个名称对应的数据
	
	var data :={
		player={ 	#玩家数据 /玩家相关数据 大写K
			XingTai=scene.k.XingTai,
		},
	}
	return data

#保存音频配置
func save_config() -> void:
	#用于处理 INI 样式文件的辅助类。
	var config := ConfigFile.new()
	
	config.set_value("audio","master",SoundManager.get_volume(SoundManager.Bus.Master))
	config.set_value("audio","sfx",SoundManager.get_volume(SoundManager.Bus.SFX))
	config.set_value("audio","bgm",SoundManager.get_volume(SoundManager.Bus.BGM))

	config.save(CONFIG_PATH)

func load_config() -> void:
	var config := ConfigFile.new()
	#加载配置
	config.load(CONFIG_PATH)
	
	SoundManager.set_volume(
		SoundManager.Bus.Master,
		config.get_value("audio","master",0.5)
	)
	SoundManager.set_volume(
		SoundManager.Bus.SFX,
		config.get_value("audio","sfx",1)
	)
	SoundManager.set_volume(
		SoundManager.Bus.BGM,
		config.get_value("audio","bgm",1)
	)
