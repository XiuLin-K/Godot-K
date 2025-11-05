extends Interactable
const DIALOGUE_1 = preload("res://Class/DuiHuaXiTong/Dialogues/Dialogue1.tres")

func interact() -> void:
	super()
	print("对话")
	#启动对话传入对话数据
	DuiHuaXiTong.DuiHuaShiJian(DIALOGUE_1)
