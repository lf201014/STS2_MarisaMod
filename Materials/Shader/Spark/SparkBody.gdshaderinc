#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Star.gdshaderinc"
#include "res://Materials/Shader/Canvas.gdshaderinc"

uniform float ray_count = 4.0;
uniform float arm_factor = 1.0;
uniform float arm_factor2 = 0.4;
uniform float glow_factor = 4.0;
uniform float pulse_period = 4.5;
uniform float pulse_amplitude = 0.25;
uniform float Saturation = 0.2;

uniform float draw_ratio : hint_range(0.01, 1.0) = 1.0;
uniform float fade_start : hint_range(0.0, 0.99) = 0.8;
void vertex() {
    VERTEX *= 150.0 * draw_ratio;
}

void fragment() {
    float pulse = 1.0
        + pulse_amplitude
        * sin(TIME * 6.28318 / pulse_period);

    vec2 coord = canvas_coord(UV);

    float radius = length(coord);
    float r = radius * draw_ratio;
    float angle = atan(coord.y, coord.x);

    vec2 p = fold_star(
        angle, r, 6.28318 / ray_count
    );

    float d = star_distance(
        p,
        arm_factor2,
        pulse * arm_factor
    ) / (arm_factor * (1.0 + pulse_amplitude));

    float rays = star_glow(
        d, 8.0, glow_factor
    );

    float hue =
        TIME / pulse_period / 2.0
        + angle / TAU;

    vec3 color =
        normalized_hsv(vec3(hue, Saturation, 1.0))
        * rays;

    color = min(color, vec3(1.0));

    color *= canvas_fade(radius, fade_start);

    COLOR = vec4(color, 1.0);
}