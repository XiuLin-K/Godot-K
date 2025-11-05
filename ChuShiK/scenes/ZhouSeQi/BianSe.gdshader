shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}
uniform float Color: hint_range(0.0, 1.0) = 1.0; // 控制颜色混合的参数
void fragment() {
	vec4 original_color = texture(TEXTURE, UV); // 获取原始纹理颜色
	vec4 white_color = vec4(1.0, 1.0, 1.0, original_color.a); // 白色，保留原始透明度

    // 混合原始颜色和白色
	 COLOR = mix(original_color, white_color, Color);
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
