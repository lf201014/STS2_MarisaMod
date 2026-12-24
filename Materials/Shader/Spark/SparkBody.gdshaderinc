#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Star.gdshaderinc"

uniform float ray_count = 4.0;
uniform float arm_factor = 1.0;
uniform float arm_factor2 = 0.4;
uniform float glow_factor = 4.0;
uniform float pulse_period = 4.5;
uniform float pulse_amplitude = 0.25;
uniform float Saturation = 0.2;

void vertex() {
    VERTEX *= 150.0;
}

void fragment() {
    float pulse = 1.0 + pulse_amplitude * sin(TIME * 6.28318 / pulse_period);
    vec2 uv = (UV - 0.5) * 2.0;
    float angle = atan(uv.y, uv.x);
    vec2 p = fold_star(angle, length(uv), 6.28318 / ray_count);
    float d = star_distance(p, arm_factor2, pulse * arm_factor)
            / (arm_factor * (1.0 + pulse_amplitude));
    float rays = star_glow(d, 8.0, glow_factor);
    float hue = TIME / pulse_period / 2.0 + angle / (PI * 2.0);
    vec3 color = normalized_hsv(vec3(hue, Saturation, 1.0)) * rays;
    COLOR = vec4(min(color, vec3(1.0)), 1.0);
}
