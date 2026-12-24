shader_type canvas_item;
render_mode blend_sub;

uniform sampler2D noise_tex;
uniform sampler2D noise_tex2;
uniform float progress: hint_range(0.0, 1.0) = 0.0f;
float lineNoise()
{
	float x = mod(0.4*TIME,1.0);
	float period = 10.0;
	float y = mod(TIME,period)/period;
	return texture(noise_tex, vec2(x,y)).r;
}
void vertex() {

}

void fragment() {
	vec2 uv = (UV - 0.5) * 2.0;
	float r = length(uv);
	float index = 2.0 + lineNoise() + 8.0*(1.0-progress);
	
	vec4 color = texture(noise_tex2, uv);
	COLOR.a = 0.8 * pow(max(1.0 - r, 0.0), index);
}