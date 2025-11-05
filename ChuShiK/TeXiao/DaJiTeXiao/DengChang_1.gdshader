shader_type canvas_item;

void fragment() {
    COLOR = texture(TEXTURE, UV) * 2.0; // 示例：简单叠加效果
}