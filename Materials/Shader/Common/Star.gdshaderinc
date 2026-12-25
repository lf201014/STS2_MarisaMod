// Keep the sector supplied by each effect, including its original angular precision.
vec2 fold_star(float angle, float radius, float sector) {
    float a = mod(angle + sector * 0.5, sector) - sector * 0.5;
    return vec2(cos(a), sin(a)) * radius;
}

float star_distance(vec2 point, float exponent, float arm_weight) {
    return pow(abs(point.x), exponent) + arm_weight * pow(abs(point.y), exponent);
}

float star_glow(float d, float falloff, float exponent) {
    return pow(1.0 / (d * falloff + 0.02), exponent);
}
