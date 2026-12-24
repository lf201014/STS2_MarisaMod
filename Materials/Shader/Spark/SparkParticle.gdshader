shader_type canvas_item;
render_mode blend_add;

#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Star.gdshaderinc"
#include "res://Materials/Shader/Canvas.gdshaderinc"

//星芒
uniform float arm_factor = 1;//越大星芒越粗越远
uniform float arm_factor2 = 0.4;//越小星芒越锐利
uniform float glow_factor = 4;//越大辉光弥散越少。不要让辉光弥散到图外。
//颜色
uniform vec4 spark_color : source_color = vec4(0.4, 0.8, 0.8, 1.0);
uniform float rainbow_ratio = 0.2;
uniform float Saturation = 0.5f;
//尺寸
uniform float size = 2000;
uniform float draw_ratio : hint_range(0.01, 1.0) = 0.2;
uniform float fade_start : hint_range(0.0, 0.99) = 0.8;
void vertex() {
    VERTEX *= size * draw_ratio;
}

void fragment() {
    vec2 coord = canvas_coord(UV);

    float radius = length(coord);
    float r = radius * draw_ratio;
    float angle = atan(coord.y, coord.x);

    vec2 p = fold_star(angle, r, 6.28318 / 4.0);

    float d = star_distance(
        p, arm_factor2, arm_factor
    );

    float rays = star_glow(d, 8.0, glow_factor);

    vec3 hsv = vec3(
        TIME / 2.0 + angle / TAU,
        Saturation,
        1.0
    );

    vec3 color = normalized_hsv(hsv);

    color = mix(
        spark_color.rgb,
        color,
        rainbow_ratio
    );

    color *= rays;
    color *= canvas_fade(radius, fade_start);

    COLOR = vec4(color, 1.0);
}