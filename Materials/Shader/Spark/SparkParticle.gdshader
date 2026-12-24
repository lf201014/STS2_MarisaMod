shader_type canvas_item;
render_mode blend_add;

#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Star.gdshaderinc"
//星芒
uniform float arm_factor = 1;//越大星芒越粗越远
uniform float arm_factor2 = 0.4;//越小星芒越锐利
uniform float glow_factor = 4;//越大辉光弥散越少。不要让辉光弥散到图外。
//颜色
uniform vec4 spark_color : source_color = vec4(0.4, 0.8, 0.8, 1.0);
uniform float rainbow_ratio = 0.2;
uniform float Saturation = 0.5f;
//尺寸
uniform float size = 3500;

void vertex() {
	VERTEX *= size;
	}
void fragment()
{

    vec2 uv = (UV - 0.5) * 2.0;
    float r = length(uv);//0~1
    float angle = atan(uv.y, uv.x);

    vec2 p = fold_star(angle, r, 6.28318 / 4.0);
    // 非各向同性距离
    float d = star_distance(p, arm_factor2, arm_factor);
    float rays = star_glow(d, 8.0, glow_factor);
	//rays = clamp(rays,0.0,1.0);
    //vec3 color = star_color.rgb * rays + vec3(1.0) * ring;
	vec3 hsv = vec3(TIME/2.0 + angle/(PI * 2.0),Saturation,1);//此处的亮度设置没有意义，后面会对亮度归一化
	vec3 color = normalized_hsv(hsv);
	color = mix(spark_color.rgb,color,rainbow_ratio);
	color = color * rays;
	//color *= 0.8f;
    COLOR = vec4(color, 1.0);
}