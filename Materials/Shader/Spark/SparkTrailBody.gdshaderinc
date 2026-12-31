// 粒子头部尺寸
uniform float head_radius
    : hint_range(0.5, 36.0, 0.1) = 7.0;

// 拖尾宽度
uniform float trail_width
    : hint_range(0.5, 36.0, 0.1) = 4.5;

// 拖尾长度倍率
uniform float trail_scale
    : hint_range(0.0, 3.0, 0.05) = 1.0;

// 拖尾亮度
uniform float trail_gain
    : hint_range(0.0, 2.0, 0.05) = 0.85;

// 整体亮度
uniform float glow_gain
    : hint_range(0.0, 3.0, 0.05) = 1.0;


// 顶点向片元传递的数据
varying vec2 pos;
varying float tail;
varying vec4 particle_color;


void vertex() {
    // 接收粒子运动 Shader 设置的颜色
    particle_color = COLOR;

    // 读取粒子运动 Shader 计算的拖尾长度
    tail = max(
        0.0,
        INSTANCE_CUSTOM.w * trail_scale
    );

    float half_height = max(
        head_radius,
        trail_width
    );

    // 根据实际拖尾长度动态调整绘制区域
    pos = vec2(
        mix(
            -max(tail, head_radius),
            head_radius,
            UV.x
        ),
        (2.0 * UV.y - 1.0) * half_height
    );

    VERTEX = pos;
}


// 反幂次辉光衰减
float glow(float d) {
    float edge = pow(
        1.0 / 2.02,
        1.5
    );

    return max(
        pow(1.0 / (2.0 * d + 0.02), 1.5)
        - edge,
        0.0
    );
}


void fragment() {

    // 拖尾归一化坐标
    float u = clamp(
        -pos.x / max(tail, 0.0001),
        0.0,
        1.0
    );

    // 粒子停止时逐渐关闭拖尾
    float moving = smoothstep(
        0.0,
        head_radius,
        tail
    );

    float back = max(-pos.x, 0.0);


    // ==================== 粒子头部 ====================

    // 高速时向后拉伸头部
    float stretch = clamp(
        tail - head_radius,
        0.0,
        head_radius * 1.5
    );

    vec2 head = vec2(
        max(pos.x, 0.0) / head_radius
            - back / (head_radius + stretch),
        pos.y / head_radius
    );

    float core = glow(length(head));


    // ==================== 拖尾 ====================

    // 拖尾向末端逐渐变窄
    float width =
        trail_width * mix(1.0, 0.15, u);

    float side = abs(pos.y) / width;

    float streak =
        glow(0.4 * side + 0.21 + 0.19 * u)
        * (1.0 - smoothstep(0.65, 1.0, side))
        * (1.0 - smoothstep(0.0, 1.0, u))
        * smoothstep(0.0, 0.12 * head_radius, back)
        * moving
        * trail_gain;


    // ==================== 最终颜色 ====================

    float light = min(
        max(core, streak) * glow_gain,
        2.0
    );

    COLOR = vec4(
        particle_color.rgb * light,
        particle_color.a
    );
}