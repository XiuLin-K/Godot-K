extends Control

@export_group("UI")
##控制角色的名称
@export var character_name_text : Label
##应对对话内容文本
@export var text_box : Label
##修改左边角色头像图片
@export var left_avater : TextureRect
##修改右边角色头像图片
@export var right_avater : TextureRect

@export_group("选项按钮文本")
@export var XuanXiang_Text_1 : Button
@export var XuanXiang_Text_2 : Button
@export var XuanXiang_Text_3 : Button

@export_group("对话资源")
#对话组
@export var main_dialogue : DialogueGroup

#对话文本
@onready var text_JieDian: Label = $CanvasLayer/HBoxContainer/Panel/Panel2/MarginContainer/VBoxContainer/Text
@onready var xuan_xiang_zu: MarginContainer = $CanvasLayer/HBoxContainer/Panel/Panel2/MarginContainer/VBoxContainer/XuanXiangZu
@onready var canvas_layer: CanvasLayer = $CanvasLayer

signal DuiHuaXingHao

#计数器 代表当前是第几条对话
var dialogue_index := 0
#创建一个tween TWEEN 常用来让指令在延迟时间后执行
var typing_tween : Tween

#跳转对话
var TiaoZhuanBianHao : int

func display_next_dialogue():
	#判断是否有对话数据
	if not main_dialogue:
		print("没有对话数据")
		return
	#判断是否播放完毕对话组 
	if dialogue_index >= len(main_dialogue.dialogue_list):
		canvas_layer.visible = false
		main_dialogue=null
		return
	#根据计数器来显示对话
	var dialogue := main_dialogue.dialogue_list[dialogue_index]
	
	
	#检测tween是否已经在运行
	#-- 快速对话
	if typing_tween and typing_tween.is_running() and dialogue_index<len(main_dialogue.dialogue_list):
		typing_tween.kill()
		text_box.text = dialogue.content
		dialogue_index +=1
		if dialogue.TiaoZhuan:
			dialogue_index =dialogue.TiaoZhuan
		#如果是结束事件,则直接把索引设置成最大值,结束对话
		if dialogue.JieShu:
			dialogue_index=len(main_dialogue.dialogue_list)
		
	else:
			
		#更改名字
		character_name_text.text = dialogue.character_name
		
		#打字前清空文本
		text_box.text=""
		#打字机效果
		#创建一个tween
		#如果是选项事件
		if dialogue.XuanXiang_bool:
			#XuanXiang_Text_1.visible=false
			#XuanXiang_Text_2.visible=false
			#XuanXiang_Text_3.visible=false
			#选项组显示
			xuan_xiang_zu.visible=true
			text_JieDian.visible=false
			#print(dialogue.XuanXiang_content_1)
			if dialogue.XuanXiang_content_1:
				XuanXiang_Text_1.text=dialogue.XuanXiang_content_1
				XuanXiang_Text_1.visible=true
			if dialogue.XuanXiang_content_2:
				XuanXiang_Text_2.text=dialogue.XuanXiang_content_2
				XuanXiang_Text_2.visible=true
			if dialogue.XuanXiang_content_3:
				XuanXiang_Text_3.text=dialogue.XuanXiang_content_3
				XuanXiang_Text_3.visible=true
		
		#否则就是正常对话
		else:
			text_JieDian.visible=true
			xuan_xiang_zu.visible=false
			typing_tween = get_tree().create_tween()
			for character in dialogue.content:
				typing_tween.tween_callback(append_character.bind(character)).set_delay(0.05)
			#检查是否有默认跳转
			if dialogue.TiaoZhuan:
				typing_tween.tween_callback(func():dialogue_index =dialogue.TiaoZhuan)
			else:
				if dialogue.JieShu:
					typing_tween.tween_callback(func():dialogue_index=len(main_dialogue.dialogue_list))
				else:
					typing_tween.tween_callback(func():dialogue_index +=1)
		
		#判断头像位置
		if dialogue.show_on_left:
			left_avater.texture = dialogue.avatar
			right_avater.texture = dialogue.avatar_Jiu
			right_avater.modulate.r=0.6
			right_avater.modulate.g=0.6
			right_avater.modulate.b=0.6
			left_avater.modulate.r=1
			left_avater.modulate.g=1
			left_avater.modulate.b=1
		else:
			left_avater.texture = dialogue.avatar_Jiu
			right_avater.texture = dialogue.avatar
			left_avater.modulate.r=0.6
			left_avater.modulate.g=0.6
			left_avater.modulate.b=0.6
			right_avater.modulate.r=1
			right_avater.modulate.g=1
			right_avater.modulate.b=1
		#是否翻转
		if dialogue.FanZhuan:
			if dialogue.show_on_left:
				left_avater.flip_h=true
			else:
				right_avater.flip_h=true
		else:
			if dialogue.show_on_left:
				left_avater.flip_h=false
			else:
				right_avater.flip_h=false
				
		

func append_character(character: String):
	text_box.text += character

func _ready() -> void:
	#print(main_dialogue)
	#if main_dialogue:
		#display_next_dialogue()
		#xuan_xiang_zu.visible=false
	#else:
	canvas_layer.visible=false

#启动函数
func DuiHuaShiJian(ShuJu:DialogueGroup):
	main_dialogue=ShuJu
	if not main_dialogue:
		print("没有对话数据")
		return	
	dialogue_index = 0
	canvas_layer.visible=true
	#发出对话信号
	DuiHuaXingHao.emit()
	#调用对话系统函数
	display_next_dialogue()
	xuan_xiang_zu.visible=false


func _input(event: InputEvent) -> void:
	#点击任意按键
	if text_JieDian.visible:
		if event.is_action_pressed("move_Enter"):
			display_next_dialogue()
		
#当节点收到input的时候发出
func _on_margin_container_gui_input(event: InputEvent) -> void:
	#判断输入事情 是否是 鼠标按键被按下或松开事件 再判断 是不是鼠标左键 在判断是否是单击
	if text_box.text!="":
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			display_next_dialogue()

#三个选项
func _on_xuan_xiang_1_pressed() -> void:
	if not main_dialogue:
		print("没有对话数据")
		return
	var dialogue := main_dialogue.dialogue_list[dialogue_index]
	dialogue_index=dialogue.XuanXiang_1_TiaoZhuan
	display_next_dialogue()
	#print(dialogue.XuanXiang_1_TiaoZhuan)


func _on_xuan_xiang_2_pressed() -> void:
	if not main_dialogue:
		print("没有对话数据")
		return
	var dialogue := main_dialogue.dialogue_list[dialogue_index]
	dialogue_index=dialogue.XuanXiang_2_TiaoZhuan
	display_next_dialogue()


func _on_xuan_xiang_3_pressed() -> void:
	if not main_dialogue:
		print("没有对话数据")
		return
	var dialogue := main_dialogue.dialogue_list[dialogue_index]
	dialogue_index=dialogue.XuanXiang_3_TiaoZhuan
	display_next_dialogue()


#跳过按钮
func _on_button_pressed() -> void:
	canvas_layer.visible=false
	main_dialogue=null
