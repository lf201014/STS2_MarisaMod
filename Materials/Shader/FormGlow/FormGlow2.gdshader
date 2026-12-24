shader_type canvas_item;
render_mode blend_add;

uniform float progress: hint_range(0.0, 1.0) = 0.0f;
uniform float powerRatio: hint_range(0.0, 1.0) = 0;
uniform sampler2D noise_tex;

//c的x,y,z取值范围均为0~1
vec3 hsv2rgb(vec3 c){
    vec3 rgb = clamp(abs(mod(c.x*6.0 + vec3(0,4,2),6.0)-3.0)-1.0,0.0,1.0);
    return c.z * mix(vec3(1.0), rgb, c.y);
}
//归一化亮度
vec3 norm_col(vec3 c){
	float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c /= (lum + 1e-4);
	return c;
}

vec3 rainbow_uniform(float t) {
    vec3 rgb;
    rgb.r = sin(t * 6.28318 + 0.0);
    rgb.g = sin(t * 6.28318 + 2.09439);
    rgb.b = sin(t * 6.28318 + 4.18879);
    rgb = (rgb + 1.0) * 0.5;
    float saturation = 0.8;
    float value = 1.0;
    return value * (rgb * saturation + vec3(1.0 - saturation));
}

float lineNoise(float start,float speed)//phase的输入应当是正负PI
{
	float x = fract(start);
	//x = mod(x - 0.5 *TIME,1.0);
	float y =fract(TIME * speed);
	float noise =texture(noise_tex, vec2(x,y)).r;
	float noise2 = texture(noise_tex, vec2(mod(x + 0.5,1.0),y)).r;
	return mix(noise,noise2,0.5);
}
vec3 ring(float angle,float dis,float radius)
{
	vec3 ringColor = norm_col(hsv2rgb(vec3(-1.0*TIME + angle/(PI * 2.0),0.7,1)));
	float ring_sharp =2.0 - powerRatio;
	float ring_brightness = 4.0 * pow(lineNoise(angle/TAU + 0.8,0.04),15.0 - 10.0 * powerRatio) ;
	return ringColor *  exp(-abs((dis-radius)*ring_sharp) * 10.0)*ring_brightness;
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
