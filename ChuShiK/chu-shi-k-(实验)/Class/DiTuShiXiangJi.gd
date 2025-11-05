class_name DiTuShiXiangJi
extends Node

#@onready var tile_map: TileMap = $TileMap
@onready var camera_2d: Camera2D = $CharacterBody2D2/Camera2D
@onready var geometry: TileMapLayer = $TileMap/geometry

func _ready() -> void:
	
	#先拿到我们在tile_map上占用了多大的范围
	var used :=geometry.get_used_rect().grow(-1)
	#然后在拿到一个图块的大小
	var title_size :=geometry.tile_set.tile_size
	
	#顶部的极限距离
	#position指的是矩形左上角的位置,end指的是矩形右下角的位置
	camera_2d.limit_top =used.position.y * title_size.y
	camera_2d.limit_right =used.end.x * title_size.x-48
	camera_2d.limit_bottom =used.end.y * title_size.y
	camera_2d.limit_left =used.position.x * title_size.x+48
	
	camera_2d.reset_smoothing()
	
