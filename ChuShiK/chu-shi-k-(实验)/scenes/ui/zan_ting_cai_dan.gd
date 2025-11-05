extends Control

@onready var resume: Button = $PanelContainer/she_zhi_01/Actions/HBoxContainer/Resume

@onready var she_zhi_01: VBoxContainer = $PanelContainer/she_zhi_01
@onready var shu_xing_02: VBoxContainer = $PanelContainer/ShuXing_02


@onready var button_biao_qian_1: Button = $"Button-BiaoQian1"
@onready var button_biao_qian_2: Button = $"Button-BiaoQian2"

#玩家的属性
#攻击力
@export var ATK : Label
#防御力
@export var DEF : Label
#生命上限
@export var HP_MAX : Label
#生命值
@export var HP : Label
#速度
@export var SPEED : Label

func _ready() -> void:
	hide()
	SoundManager.setup_ui_sounds(self)

	#连接visible信号
	visibility_changed.connect(func ():
		#如果场景是显示的话就暂停   paused如果为 true，则该场景树被视为暂停
		get_tree().paused = visible	
	)

#显示函数
func show_pause(ID:int)-> void:
	show()
	JiaZaiShuXing()
	#默认聚焦
	resume.grab_focus()
	#设置面板
	if ID ==01:
		she_zhi_01.show()
		shu_xing_02.hide()
		button_biao_qian_1.z_index=1
		button_biao_qian_2.z_index=0
	#角色面板
	if ID ==02:
		she_zhi_01.hide()
		shu_xing_02.show()
		button_biao_qian_1.z_index=0
		button_biao_qian_2.z_index=1

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		hide()
		#让输入停止继续沿着 SceneTree 向下传播。 这是为了防止按下按键隐藏后，玩家代码里里面检测到按下相同按键显示，用来中断操作
		get_window().set_input_as_handled()

#角色当前属性面板
func JiaZaiShuXing() -> void:
	ATK.text=str(QuanJuPlayer.ATK)
	DEF.text=str(QuanJuPlayer.DEF)
	HP_MAX.text=str(Game.k_stats.max_health)
	HP.text=str(Game.k_stats.health)
	SPEED.text=str(QuanJuPlayer.RUN_SPEED)
	

#返回按钮
func _on_resume_pressed() -> void:
	hide()

#退出按钮
func _on_quit_pressed() -> void:
	Game.back_to_title()

#设置界面 按钮
func _on_button_biao_qian_1_pressed() -> void:
	show_pause(01)

#角色界面 按钮
func _on_button_biao_qian_2_pressed() -> void:
	show_pause(02)

#装备界面 按钮
func _on_button_biao_qian_3_pressed() -> void:
	show_pause(03)
