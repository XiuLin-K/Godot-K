class_name PlayerShuXing
extends Node

#var player_position = Vector2()：声明一个 Vector2 类型的变量 player_position，并初始化为默认值 (0, 0)。这个变量用于存储玩家的全局位置。
var player_position = Vector2()

#这个函数接受一个 Vector2 类型的参数 position，并将其赋值给 player_position 变量。这样，你可以在游戏的任何地方更新玩家的位置。
func set_player_position(position):
	player_position = position

#这个函数返回 player_position 变量的当前值。这样，你可以在游戏的任何地方获取玩家的当前位置。
func get_player_position():
	return player_position

#保存玩家的互动位置
var HuDongWeiZhi : Node2D

#玩家 K 的属性
#属性
var ATK : int = 5
#防御力
var DEF : int =0
#基础速度
const RUN_SPEED := 70.0
