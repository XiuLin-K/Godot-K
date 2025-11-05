extends Resource
#保存单次对话数据
class_name Dialogue

@export_category("基础对话")
##事件名称的名称
@export var ShiJian_Name : String 
#@export var Text_DuiHua : bool 
#@export var Button_XuanXiang : bool 
##角色的名称
@export var character_name : String 
##对话的内容
@export_multiline var content : String
##说话的角色对应的头像
@export var avatar : Texture
##上一个说话角色对应的头像
@export var avatar_Jiu : Texture
##头像是否显示在左边
@export var show_on_left : bool
##头像是否显示水平翻转
@export var FanZhuan : bool

@export_category("选项事件")
##是否开启选项事件
@export var XuanXiang_bool :bool

##按钮的文本
@export var XuanXiang_content_1 :String
##返回的整数 用来跳转到其他对话组
@export var XuanXiang_1_TiaoZhuan : int
##按钮的文本
@export var XuanXiang_content_2 :String
##返回的整数 用来跳转到其他对话组
@export var XuanXiang_2_TiaoZhuan : int
##按钮的文本
@export var XuanXiang_content_3 :String
##返回的整数 用来跳转到其他对话组
@export var XuanXiang_3_TiaoZhuan : int

##单独的结束跳转到其他对话组
@export var TiaoZhuan : int
##直接结束对话
@export var JieShu :bool
