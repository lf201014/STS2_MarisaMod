vec3 normalized_hsv(vec3 hsv) {
    vec3 rgb = clamp(abs(mod(hsv.x * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
    rgb = hsv.z * mix(vec3(1.0), rgb, hsv.y);
    float luminance = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
    return rgb / (luminance + 1e-4);
}

vec3 beam_rainbow(float phase, float saturation) {
    vec3 rgb = sin(phase * 6.28318 + vec3(0.0, 2.09439, 4.18879));
    rgb = (rgb + 1.0) * 0.5;
    return rgb * saturation + vec3(1.0 - saturation);
}
