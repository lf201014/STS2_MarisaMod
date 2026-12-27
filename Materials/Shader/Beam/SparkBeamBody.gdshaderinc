#include "res://Materials/Shader/Common/Color.gdshaderinc"

void vertex() {
    float stretch = pow(UV.x + 0.0001, 0.3) - pow(0.0001, 0.3);
    float growth = smoothstep(0.0, 1.0, progress) * 0.9;
    float exponent = 1.0 / (growth + 0.001) - 0.85;
    VERTEX.x += 0.005 * progress * size;
    // Preserve the centerline even when the mesh has a vertex at y = 0.
    VERTEX.y = size * sign(VERTEX.y) * pow(abs(VERTEX.y), exponent) * stretch / 2.0;
}

float beam_glow(float d) {
    float pulse = 1.0 + 0.05 * sin(TIME * 10.0);
    float brightness = pow(1.0 / (d * glow_factor * pulse + 0.002), glow_factor2);
    brightness -= pow(glow_factor * pulse + 0.002, -glow_factor2);
    return max(brightness, 0.0);
}

void fragment() {
    vec2 noise_uv = vec2(mod(TIME, 10.0) / 10.0, UV.y);
    float n1 = texture(noise_tex, noise_uv).r;
    float n2 = texture(noise_tex, noise_uv * 2.0 + 0.3).r;
    float noise = mix(n1, n2, 0.5);
    float d = (abs(UV.y - 0.5) * 2.0 + noise * 0.2) / (1.0 + noise * 0.2);
    float phase = -UV.x * 0.5 + UV.y + mod(TIME, 0.8) / 0.8;
    vec3 rainbow = beam_rainbow(phase, BEAM_SATURATION);
    COLOR = vec4(mix(beam_color.rgb, rainbow, rainbow_ratio) * beam_glow(d), 1.0);
}
