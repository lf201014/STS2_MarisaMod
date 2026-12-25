shader_type canvas_item;
render_mode blend_add;

#include "res://Materials/Shader/Common/Color.gdshaderinc"
#include "res://Materials/Shader/Common/Ring.gdshaderinc"
#include "res://Materials/Shader/Canvas.gdshaderinc"

uniform float draw_ratio : hint_range(0.01, 1.0) = 0.3;
uniform float fade_start : hint_range(0.0, 0.99) = 0.8;
uniform float power : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D noise_tex;

vec3 ring(
    float angle,
    float dis,
    float radius,
    float brightness
) {
    vec3 ring_color = normalized_hsv(
        vec3(-TIME + angle / TAU, 0.7, 1.0)
    );

    float noise = ring_noise(
        noise_tex, angle / TAU + 0.4, 0.1
    );

    float intensity =
        4.0 * brightness * pow(noise, 6.0);

    return ring_color
        * ring_falloff(dis, radius, 1.0, 50.0)
        * intensity;
}
void vertex() {
    VERTEX *= 500.0 * draw_ratio;
}

void fragment() {
    vec2 coord = canvas_coord(UV);

    float radius = length(coord);
    float r = radius * draw_ratio;
    float angle = atan(coord.y, coord.x);

    float ring_brightness =
        smoothstep(0.0, 1.0, power);

    vec3 color = ring(
        angle, r, 0.06, ring_brightness
    );

    color *= canvas_fade(radius, fade_start);

    COLOR = vec4(color, 1.0);
}
//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
