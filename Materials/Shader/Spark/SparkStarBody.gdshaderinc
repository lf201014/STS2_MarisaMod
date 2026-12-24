#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Star.gdshaderinc"
#include "res://Materials/Shader/Common/Ring.gdshaderinc"

uniform float glow_factor = 4.5;
uniform float progress : hint_range(0.0, 2.0) = 0.0;
uniform float size = 1.0;
uniform sampler2D noise_tex;

vec3 spark_ring(float t, float angle, float r, float max_radius, float brightness) {
    vec3 color = normalized_hsv(vec3(-TIME + angle / (PI * 2.0), 0.7, 1.0));
    float sharpness = RING_SHARPNESS - 0.1 * t;
    float intensity = brightness * pow(ring_noise(noise_tex, angle / TAU + 0.4, 0.1), 6.0);
    intensity *= 4.0 * step(0.0001, t);
    return color * ring_falloff(r, max_radius * t, sharpness, 50.0) * intensity;
}

void fragment() {
    float pulse = 1.0 + 0.08 * sin(TIME * 6.28318 / 1.5);
    vec2 uv = (UV - 0.5) * 2.0;
    float r = length(uv);
    float spin = PI * 1.25;
    float angle = atan(uv.y, uv.x) + min(spin * progress, spin);
    vec2 p = fold_star(angle, r, 6.28318 / 4.0);

    // Final Spark continues past 1 during fade. Dark Spark reverses toward 0.5.
    float t = min(1.0, progress) - 0.5 * max(0.0, progress - 1.0);
    float falloff = (14.0 - 7.0 * t * t * t * t) * pulse;
    float exponent = (0.1 + 0.25 * pow(abs(t - 0.5) * 2.0, 0.4) + 0.15 * t) * sqrt(pulse);
    float arm_weight = (-0.8 + 1.8 * t) * pow(pulse, 0.3);
    float d = star_distance(p, exponent, arm_weight) - 0.05 * size + 0.05;
    float rays = star_glow(max(0.0, d), falloff, glow_factor);
    vec3 color = normalized_hsv(vec3(TIME + angle / (PI * 2.0), 0.5, 1.0)) * rays;

    float first = 2.5 * max(progress - 0.6, 0.0);
    color += spark_ring(first, angle, r, 0.06, min(1.0, 2.0 - progress));
    float second = min(1.0, first * SECOND_RING_SPEED);
    float brightness = pow(clamp(1.0 - second, 0.0, 0.9), 0.5);
    color += spark_ring(second, -angle + 0.5, r, 0.2, brightness);
    COLOR = vec4(color, 1.0);
}
