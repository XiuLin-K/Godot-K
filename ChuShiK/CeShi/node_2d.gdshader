shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0; // 控制渐变进度
uniform int XingTai = 0; // 控制颜色替换方案：0=Red, 1=Petrification, 2=Purple

void fragment() {
    vec4 original_color = texture(TEXTURE, UV);
    vec3 color = original_color.rgb;

    // 根据 XingTai 的值选择颜色替换方案
    if (XingTai == 0) { // Red 方案
        // Red 的颜色替换方案
        if (distance(color, vec3(49.0/255.0, 36.0/255.0, 74.0/255.0)) < 0.01) { // rgb(49,36,74) 替换为 rgb(76,29,24)
            color = vec3(76.0/255.0, 29.0/255.0, 24.0/255.0);
        } else if (distance(color, vec3(66.0/255.0, 49.0/255.0, 107.0/255.0)) < 0.01) { // rgb(66,49,107) 替换为 rgb(121,32,20)
            color = vec3(121.0/255.0, 32.0/255.0, 20.0/255.0);
        } else if (distance(color, vec3(121.0/255.0, 95.0/255.0, 195.0/255.0)) < 0.01) { // rgb(121,95,195) 替换为 rgb(211,91,77)
            color = vec3(211.0/255.0, 91.0/255.0, 77.0/255.0);
        } else if (distance(color, vec3(95.0/255.0, 69.0/255.0, 148.0/255.0)) < 0.01) { // rgb(95,69,148) 替换为 rgb(180,57,43)
            color = vec3(180.0/255.0, 57.0/255.0, 43.0/255.0);
        }

        // Red 的渐变方向是从上往下
        if (UV.y < progress) {
            COLOR = vec4(color, original_color.a);
        } else {
            COLOR = original_color;
        }
    } else if (XingTai == 1) { // Petrification 方案
        // Petrification 的颜色替换方案
        if (distance(color, vec3(68.0/255.0, 66.0/255.0, 76.0/255.0)) < 0.01 ||
            distance(color, vec3(49.0/255.0, 36.0/255.0, 74.0/255.0)) < 0.01 ||
            distance(color, vec3(76.0/255.0, 29.0/255.0, 24.0/255.0)) < 0.01) { // 替换为 rgb(54,58,75)
            color = vec3(54.0/255.0, 58.0/255.0, 75.0/255.0);
        } else if (distance(color, vec3(116.0/255.0, 119.0/255.0, 138.0/255.0)) < 0.01 ||
                   distance(color, vec3(66.0/255.0, 49.0/255.0, 107.0/255.0)) < 0.01 ||
                   distance(color, vec3(121.0/255.0, 32.0/255.0, 20.0/255.0)) < 0.01 ||
                   distance(color, vec3(214.0/255.0, 142.0/255.0, 112.0/255.0)) < 0.01 ||
                   distance(color, vec3(195.0/255.0, 143.0/255.0, 57.0/255.0)) < 0.01) { // 替换为 rgb(82,82,99)
            color = vec3(82.0/255.0, 82.0/255.0, 99.0/255.0);
        } else if (distance(color, vec3(192.0/255.0, 192.0/255.0, 200.0/255.0)) < 0.01 ||
                   distance(color, vec3(95.0/255.0, 69.0/255.0, 148.0/255.0)) < 0.01 ||
                   distance(color, vec3(180.0/255.0, 57.0/255.0, 43.0/255.0)) < 0.01 ||
                   distance(color, vec3(255.0/255.0, 219.0/255.0, 179.0/255.0)) < 0.01) { // 替换为 rgb(103,109,126)
            color = vec3(103.0/255.0, 109.0/255.0, 126.0/255.0);
        } else if (distance(color, vec3(246.0/255.0, 246.0/255.0, 246.0/255.0)) < 0.01 ||
                   distance(color, vec3(121.0/255.0, 95.0/255.0, 195.0/255.0)) < 0.01 ||
                   distance(color, vec3(211.0/255.0, 91.0/255.0, 77.0/255.0)) < 0.01) { // 替换为 rgb(138,139,158)
            color = vec3(138.0/255.0, 139.0/255.0, 158.0/255.0);
        }

        // Petrification 的渐变方向是从右往左
        if (UV.y > (1.0 - progress)) {
            COLOR = vec4(color, original_color.a);
        } else {
            COLOR = original_color;
        }
    } else if (XingTai == 2) { // Purple 方案
        // Purple 的颜色替换方案
        if (distance(color, vec3(49.0/255.0, 36.0/255.0, 74.0/255.0)) < 0.01 ||
            distance(color, vec3(76.0/255.0, 29.0/255.0, 24.0/255.0)) < 0.01) { // rgb(49,36,74) 和 rgb(76,29,24) 替换为 rgb(49,36,74)
            color = vec3(49.0/255.0, 36.0/255.0, 74.0/255.0);
        } else if (distance(color, vec3(66.0/255.0, 49.0/255.0, 107.0/255.0)) < 0.01 ||
                   distance(color, vec3(121.0/255.0, 32.0/255.0, 20.0/255.0)) < 0.01) { // rgb(66,49,107) 和 rgb(121,32,20) 替换为 rgb(66,49,107)
            color = vec3(66.0/255.0, 49.0/255.0, 107.0/255.0);
        } else if (distance(color, vec3(180.0/255.0, 57.0/255.0, 43.0/255.0)) < 0.01 ||
                   distance(color, vec3(95.0/255.0, 69.0/255.0, 148.0/255.0)) < 0.01) { // rgb(180,57,43) 和 rgb(95,69,148) 替换为 rgb(95,69,148)
            color = vec3(95.0/255.0, 69.0/255.0, 148.0/255.0);
        } else if (distance(color, vec3(211.0/255.0, 91.0/255.0, 77.0/255.0)) < 0.01) { // rgb(211,91,77) 替换为 rgb(121,95,195)
            color = vec3(121.0/255.0, 95.0/255.0, 195.0/255.0);
        }

        // Purple 的渐变方向是从上往下
        if (UV.y < progress) {
            COLOR = vec4(color, original_color.a);
        } else {
            COLOR = original_color;
        }
    }
}