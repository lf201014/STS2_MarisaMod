shader_type canvas_item;
render_mode blend_add;

#include "res://Materials/Shader/Common/Star.gdshaderinc"
#include "res://Materials/Shader/Common/Ring.gdshaderinc"
#include "res://Materials/Shader/Canvas.gdshaderinc"

//颜色
uniform float Saturation = 0.2f;
uniform vec4 spark_color : source_color = vec4(0.5, 0.3, 0.1, 1.0);

uniform sampler2D noise_tex;
uniform float projectile_speed : hint_range(0.0, 1.0) = 1.0;
uniform	float turn_amount : hint_range(0.0, 1.0) = 0.0;
uniform float visible = 1.0;
uniform float explosion_progress  : hint_range(0.0, 1.0) = 1.0;
float lineNoise(float phase)//phase的输入应当是正负PI
{
	//
	float x = abs(phase/(PI))  ;
	x = mod(x - 0.5 *TIME,1.0);
	float period = 30.0;
	float y = mod(TIME,period)/period;

    return paired_noise(noise_tex, x, y);
}

float decay(float d, float f1, float f2,float f3)
{
	float result = pow(1.0 / (d * f1 + f2), f3);
	result -= pow(1.0 / (1.0 * f1 + f2), f3);
	return result;
}
float explosion_curve(float p)
{
    return p * (1.0 - p);
}
void vertex()
{
	VERTEX *= 1.0 + 24.0 *
    explosion_curve(explosion_progress);
	float stretch_coeff = projectile_speed * mix(1.0,0.0,turn_amount);
	VERTEX.x += 0.15*stretch_coeff;
}
void fragment()
{
    vec2 coord = canvas_coord(UV);
	float radius = length(coord);

	float r = radius;
	float angle = atan(coord.y, coord.x);
	float angle_diff = abs(angle - PI/4.0);
	float noise_scale = projectile_speed * 0.03*pow(angle_diff/PI,0.5)  + 0.08;
	float stretch_coeff = projectile_speed * mix(1.0,0.1,turn_amount);
	
	float d = r + noise_scale * lineNoise( angle) + 0.8*(1.0 -abs(angle)/PI)*stretch_coeff + 3.0* explosion_progress;
	float decay_f1 = 9.0;
	float decay_f2 =0.02;
	decay_f1 -= stretch_coeff* 8.0* abs(angle)/PI + 5.0*(1.0 - stretch_coeff) ;
	float rays = decay(d,decay_f1,decay_f2,3.5);
	rays = max(rays,0);

    vec2 p = fold_star(angle, r, PI / 2.0);
    float spark_d = star_distance(p, 0.4, 0.8);
	float spark_size = explosion_curve(explosion_progress);
	spark_d = max(0,spark_d - spark_size);
 	float spark_rays = explosion_progress * max(
    decay(spark_d, 4.0, decay_f2, 2.5),
    0.0);
	
	rays += spark_rays;
	vec3 color = spark_color.rgb *rays;
	
	color *= visible;
	color *= canvas_fade(radius, 0.9);
    COLOR = vec4(color, 1.0);
}