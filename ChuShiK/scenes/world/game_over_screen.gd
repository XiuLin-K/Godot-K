extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	hide()
	#暂时不处理脚本里的函数
	set_process_input(false)

func _input(event: InputEvent) -> void:
	#停止输入
	get_window().set_input_as_handled()

	#如果结束动画还在播放直接跳出，不让玩家输入
	if animation_player.is_playing():
		return

	#点击任意按键
	if (
		event is InputEventKey or
		event is InputEventMouseButton or 
		event is InputEventJoypadButton 
	):	#如果按下 并且 排除 回弹事件（一直按住键盘的事件叫做回弹事件）
		if event.is_pressed() and not event.is_echo():
			if Game.has_save():
				Game.load_game()
			else:
				Game.back_to_title()


func show_game_over() -> void:
	show()
	animation_player.play("enter")
	set_process_input(true)
