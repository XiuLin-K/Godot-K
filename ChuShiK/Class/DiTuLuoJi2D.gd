class_name DiTuLouJi2D
extends Node2D

@export var bgm: AudioStream

#@onready var tile_map: TileMap = $TileMap
@onready var camera_2d: Camera2D = $K/Camera2D
@onready var di_ban: TileMapLayer = $DiBan
#侦探
@onready var k: K = $K

var XiFuHuDong = null
@warning_ignore("unused_signal")
signal Worl_Player_HuDong

signal scene_fully_loaded

func _ready() -> void:
	#先拿到我们在tile_map上占用了多大的范围
	var used :=di_ban.get_used_rect().grow(-1)
	#然后在拿到一个图块的大小
	var title_size :=di_ban.tile_set.tile_size
	
	#顶部的极限距离
	#position指的是矩形左上角的位置,end指的是矩形右下角的位置
	camera_2d.limit_top =used.position.y * title_size.y
	camera_2d.limit_right =used.end.x * title_size.x
	camera_2d.limit_bottom =used.end.y * title_size.y +10
	camera_2d.limit_left =used.position.x * title_size.x
	
	camera_2d.reset_smoothing()

	#如果设置了背景音乐就播放
	if bgm:
		SoundManager.play_bgm(bgm)

	#等待场景完全加载完毕
	await get_tree().process_frame
	scene_fully_loaded.emit()
#func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("ui_cancel"):
		#Game.back_to_title()
	
func update_player(pos: Vector2,direction:K.Direction,XingTai:String) -> void:
	#var tree := get_tree()
	#更新玩家的位置
	#print(K)
	#await k
	#等待场景加载完毕信号
	await scene_fully_loaded
	k.global_position = pos
	#屏蔽摄像机跟过去的过程
	#将相机的位置立即设置为其当前平滑的目标位置。
	#更新玩家的朝向
	k.direction = direction
	k.XingTai=XingTai
	camera_2d.reset_smoothing()
	##强制相机立即更新滚动
	camera_2d.force_update_scroll()
	print(k)

#获取到所有的Enemy节点
func to_dict() ->Dictionary:
	#敌人路径
	var enemies_alive :={}
	#敌人血量
	@warning_ignore("unused_variable")
	var enemies_HP :=[]
	for node in get_tree().get_nodes_in_group("Enemy"):
		#print(node.stats.health)
		#敌人的路径
		var  path := get_path_to(node) as String
		#敌人的血量
		var  HP = node.stats.health
		print(HP)
		#把敌人添加进enemies_alive字典里
		#enemies_alive{
			#"enemies_name":[path,HP]
		#}
		enemies_alive[path]=[path,HP]
	return{
		enemies_alive=enemies_alive,
	}

func from_dict(dict: Dictionary) -> void:
	for node in get_tree().get_nodes_in_group("Enemy"):
		#print(node)
		var path := get_path_to(node) as String
		if path not in dict.enemies_alive:
			node.queue_free()
		if path in dict.enemies_alive: 
			print(node)
			#var A=dict.enemies_alive[node.name]
			node.stats.health=dict.enemies_alive[path][1]
			#print()
