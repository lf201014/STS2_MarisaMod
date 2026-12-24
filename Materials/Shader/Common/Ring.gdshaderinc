// Average opposite samples. Callers control the time and angle mapping.
float paired_noise(sampler2D noise_map, float x, float y) {
    float a = texture(noise_map, vec2(x, y)).r;
    float b = texture(noise_map, vec2(mod(x + 0.5, 1.0), y)).r;
    return mix(a, b, 0.5);
}

float ring_noise(sampler2D noise_map, float phase, float speed) {
    return paired_noise(noise_map, fract(phase), fract(TIME * speed));
}

float ring_falloff(float d, float radius, float sharpness, float falloff) {
    return exp(-abs((d - radius) * sharpness) * falloff);
}
