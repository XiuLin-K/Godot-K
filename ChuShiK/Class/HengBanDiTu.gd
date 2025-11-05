class_name DiTuLuoJi
extends Node2D
#@onready var tile_map: TileMap = $TileMap
@onready var camera_2d: Camera2D = $ZhenTan/Camera2D
@onready var geometry: TileMapLayer = $DiBan
#侦探
@onready var k: K = $k

func _ready() -> void:
	
	#先拿到我们在tile_map上占用了多大的范围
	var used :=geometry.get_used_rect().grow(-1)
	#然后在拿到一个图块的大小
	var title_size :=geometry.tile_set.tile_size
	
	#顶部的极限距离
	#position指的是矩形左上角的位置,end指的是矩形右下角的位置
	camera_2d.limit_top =used.position.y * title_size.y
	camera_2d.limit_right =used.end.x * title_size.x
	camera_2d.limit_bottom =used.end.y * title_size.y
	camera_2d.limit_left =used.position.x * title_size.x
	
	camera_2d.reset_smoothing()

func update_player(pos: Vector2,direction:K.Direction) -> void:
	#更新玩家的位置
	K.global_position = pos
	#更新玩家的朝向
	k.direction = direction
	#屏蔽摄像机跟过去的过程
	#将相机的位置立即设置为其当前平滑的目标位置。
	camera_2d.reset_smoothing()
	#强制相机立即更新滚动
	camera_2d.force_update_scroll()
