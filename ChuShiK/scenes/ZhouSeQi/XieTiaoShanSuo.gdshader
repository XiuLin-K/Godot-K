shader_type canvas_item;

uniform float whiten_amount : hint_range(0, 1) = 0.0; // 控制闪白强度（0=正常，1=全白）

void fragment() {
    vec4 color = texture(TEXTURE, UV);
    // 混合原色和白色
    COLOR = mix(color, vec4(1.0), whiten_amount);
}
