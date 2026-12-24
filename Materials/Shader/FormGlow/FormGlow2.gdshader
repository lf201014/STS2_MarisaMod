shader_type canvas_item;
render_mode blend_add;

#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Ring.gdshaderinc"

uniform float progress: hint_range(0.0, 1.0) = 0.0f;
uniform float powerRatio: hint_range(0.0, 1.0) = 0;
uniform sampler2D noise_tex;

vec3 ring(float angle,float dis,float radius)
{
    vec3 ringColor = normalized_hsv(vec3(-TIME + angle / (PI * 2.0), 0.7, 1.0));
	float ring_sharp =2.0 - powerRatio;
	float ring_brightness = 4.0 * pow(ring_noise(noise_tex, angle/TAU + 0.8,0.04),15.0 - 10.0 * powerRatio) ;
    return ringColor * ring_falloff(dis, radius, ring_sharp, 10.0) * ring_brightness;
}
void vertex() {
	//VERTEX *= (0.5+0.5* size);
}
void fragment()
{
    vec2 uv = (UV - 0.5) * 2.0;
    float r = length(uv);//0~1

	float total_spin = PI*1.25;
    float angle = atan(uv.y, uv.x) ;

	vec3 color = vec3(0,0,0);
	color +=  ring(angle,r,0.4*progress);
	
    COLOR = vec4(color, 1.0);
}
