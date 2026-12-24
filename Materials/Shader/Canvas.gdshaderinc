

// Map texture coordinates to [-1, 1].
vec2 canvas_coord(vec2 uv) {
    return uv * 2.0 - 1.0;
}

// Circular canvas boundary.
float canvas_fade(float radius, float fade_start) {
    return 1.0 - smoothstep(
        fade_start, 1.0, radius
    );
}

// Rectangular canvas boundary.
float canvas_rect_fade(vec2 coord, float fade_start) {
    float edge = max(abs(coord.x), abs(coord.y));

    return 1.0 - smoothstep(
        fade_start, 1.0, edge
    );
}