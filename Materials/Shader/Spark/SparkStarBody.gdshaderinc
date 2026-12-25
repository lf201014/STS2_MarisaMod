#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Star.gdshaderinc"
#include "res://Materials/Shader/Common/Ring.gdshaderinc"
#include "res://Materials/Shader/Canvas.gdshaderinc"
uniform float glow_factor = 4.5;
uniform float progress : hint_range(0.0, 2.0) = 0.0;
uniform float size = 1.0;
uniform sampler2D noise_tex;

uniform bool released = false;

uniform float star_ease : hint_range(1.0, 6.0, 0.1) = 3.0;
uniform float charge_gain : hint_range(0.0, 4.0, 0.05) = 1.6;

// 蓄力时受到的阻力
uniform float charge_drag
    : hint_range(1.0, 30.0, 0.5) = 12.0;

// 内环最终半径
uniform float inner_stop_radius
    : hint_range(0.0, 0.06, 0.001) = 0.010;

// 外环最终半径
uniform float outer_stop_radius
    : hint_range(0.0, 0.12, 0.001) = 0.022;

// 凝聚后的光环锐度
uniform float charge_sharpness
    : hint_range(0.5, 10.0, 0.1) = 4.0;
	
vec3 spark_ring(
	float t,
	float angle,
	float r,
	float max_radius,
	float brightness,
	float hue_shift
) {
	vec3 color = normalized_hsv(
		vec3(hue_shift + angle / TAU, 0.7, 1.0)
	);

	float sharpness = RING_SHARPNESS - 0.1 * t;

	float n = ring_noise(
		noise_tex,
		angle / TAU + 0.4,
		0.1
	);

	float intensity =
	brightness * pow(n, 6.0) * 4.0;

	return color * ring_falloff(
		r,
		max_radius * t,
		sharpness,
		50.0
	) * intensity;
}
vec3 charge_ring(
    float angle,
    float r,
    float radius,
    float sharpness,
    float brightness
) {
    vec3 color = normalized_hsv(
        vec3(angle / TAU, 0.7, 1.0)
    );

    float n = ring_noise(
        noise_tex,
        angle / TAU + 0.4,
        0.1
    );

    float intensity =
        brightness * pow(n, 6.0) * 4.0;

    return color * ring_falloff(
        r,
        radius,
        sharpness,
        50.0
    ) * intensity;
}
varying float canvas_ratio;
varying float fade_weight;

// 蓄力初始画布范围
const float canvas_start= 0.30;

// 凝聚后的最小画布范围
const float canvas_min = 0.14;

// 开始恢复画布的进度
const float canvas_expand_start = 0.45;

// 画布边界衰减起点
const float fade_start = 0.80;

void vertex() {
    float p = clamp(progress, 0.0, 1.0);

    float hold =
        (1.0 - float(released))
        * (1.0 - smoothstep(
            canvas_expand_start, 0.9, p
        ));

    float extent = mix(
        canvas_min,
        canvas_start,
        exp(-charge_drag * p)
    );

    canvas_ratio = mix(1.0, extent, hold);

    fade_weight = hold;

    VERTEX *= canvas_ratio;
}
void fragment() {
vec2 uv = canvas_coord(UV);

float radius = length(uv);
float r = radius * canvas_ratio;

float angle = atan(uv.y, uv.x) + 0.25 * PI;

	float p = clamp(progress, 0.0, 1.0);
	//float p = mod(0.5*TIME,1.0);
	float fired = float(released);
	
	float charge_t = mix(
		0.7,
		1.0,
		pow(p, star_ease)
	);

	float t = mix(charge_t, p, fired)
			- 0.5 * max(0.0, progress - 1.0);

	float pulse =
	1.0 + 0.08 * sin(TIME * 6.28318 / 1.5);

	vec2 point = fold_star(
		angle,
		r,
		6.28318 / 4.0
	);

	float falloff =
	(14.0 - 7.0 * t * t * t * t) * pulse;

	float exponent = (
	0.1
			+ 0.25 * pow(abs(t - 0.5) * 2.0, 0.4)
			+ 0.15 * t
	) * sqrt(pulse);

	float arm_weight =
	(-0.8 + 1.8 * t) * pow(pulse, 0.3);

	float d = star_distance(
		point,
		exponent,
		arm_weight
	) - 0.05 * size + 0.05;

	float rays = star_glow(
		max(0.0, d),
		falloff,
		glow_factor
	);

	vec3 color = normalized_hsv(
		vec3(TIME + angle / TAU, 0.5, 1.0)
	) * rays;
	float handoff = mix(
		smoothstep(0.78, 1.0, p),
		1.0,
		fired
	);

if (handoff < 1.0) {

    // 指数阻力，模拟高速运动后的急剧减速
    float remaining = exp(-charge_drag * p);

    // 凝聚程度
    float settled = 1.0 - remaining;

    // 初始半径，保持原有尺寸
    float inner_start = 0.03;
    float outer_start = 0.1 * SECOND_RING_SPEED;

    // 逐渐趋近各自的停留半径
    float inner_radius = mix(
        inner_stop_radius,
        inner_start,
        remaining
    );

    float outer_radius = mix(
        outer_stop_radius,
        outer_start,
        remaining
    );

    // 凝聚时逐渐变得清晰
    float sharpness = mix(
        RING_SHARPNESS,
        charge_sharpness,
        settled
    );

    // 运动停止后继续积蓄亮度
    float brightness =
        charge_gain
        * mix(0.25, 1.0, p)
        * (1.0 - handoff);

    // 内环
    color += charge_ring(
        angle,
        r,
        inner_radius,
        sharpness,
        brightness
    );

    // 外环
    color += charge_ring(
        -angle + 0.5,
        r,
        outer_radius,
        sharpness,
        brightness * 0.85
    );
}
	if (handoff > 0.0) {

		float first =
		2.5 * max(progress - 0.6, 0.0);

		float second = min(
			1.0,
			first * SECOND_RING_SPEED
		);
		
		float first_brightness =
		handoff
				* min(1.0, 2.0 - progress)
				* step(0.0001, first);

		color += spark_ring(
			first,
			angle,
			r,
			0.06,
			first_brightness,
			-TIME
		);

		if (second < 1.0) {
			float second_brightness =
			handoff
					* sqrt(clamp(1.0 - second, 0.0, 0.9))
					* step(0.0001, second);

			color += spark_ring(
				second,
				-angle + 0.5,
				r,
				0.2,
				second_brightness,
				-TIME
			);
		}
	}
	float fade = canvas_fade(radius, fade_start);

color *= mix(1.0, fade, fade_weight);

COLOR = vec4(color, 1.0);
}