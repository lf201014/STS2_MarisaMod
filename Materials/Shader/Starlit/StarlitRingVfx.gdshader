shader_type canvas_item;
render_mode blend_add;

#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Ring.gdshaderinc"
uniform float power : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D noise_tex;

vec3 ring(float angle,float dis,float max_radius,float brightness)
{
    vec3 ringColor = normalized_hsv(vec3(-TIME + angle / (PI * 2.0), 0.7, 1.0));
	float ring_radius = max_radius ;
	float ring_sharp =1.0;
	float ring_brightness = brightness * pow(ring_noise(noise_tex, angle/TAU + 0.4,0.1),6) ;
	ring_brightness *= 4.0* step(0.0001,1.0);
    return ringColor * ring_falloff(dis, ring_radius, ring_sharp, 50.0) * ring_brightness;
}

void vertex() {
	VERTEX *= 500.0;
}

void fragment() {
    vec2 uv = (UV - 0.5) * 2.0;
    float r = length(uv);//0~1

	float total_spin = PI*1.25;
    float angle = atan(uv.y, uv.x);

	float ring_brightness = smoothstep(0.0,1.0,power);
	vec3 color =  ring(angle,r,0.06,ring_brightness);
	COLOR = vec4(color, 1.0);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
