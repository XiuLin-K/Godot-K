class_name Teleporter
extends Interactable

#@export_file 用作指向文件的路径  
#要传送的场景
@export_file("*.tscn") var path : String
#要传送的位置
@export var entry_opint:String 

func _ready() -> void:
	Name="ShiBei"

#和父类同名的函数
func interact() -> void:
	#使用父类的同名函数生效
	super()
	var data :=Game.HuDongHuoQu_game()
	Game.change_scene(path,{entry_opint=entry_opint,data=data})
	print("去到哪个场景：",path,"；去到哪个坐标：",entry_opint)
