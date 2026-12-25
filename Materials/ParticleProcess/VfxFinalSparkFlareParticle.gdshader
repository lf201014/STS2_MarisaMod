shader_type particles;
render_mode disable_velocity, disable_force;

#include "res://Materials/Shader/Common/Color.gdshaderinc"


// ==================== 颜色 ====================

uniform vec4 spark_color : source_color =
    vec4(0.4, 0.8, 1.0, 1.0);

uniform bool rainbow_particles = false;


// ==================== 运动参数 ====================

// 出生圆环内半径
uniform float inner_radius
    : hint_range(0.0, 1000.0, 0.5) = 60.0;

// 出生圆环外半径
uniform float outer_radius
    : hint_range(0.0, 1000.0, 0.5) = 140.0;

// 最终停留区域
uniform float stop_radius
    : hint_range(0.0, 1000.0, 0.5) = 20.0;

// 停止时间
uniform float stop_time
    : hint_range(0.01, 2.0, 0.005) = 0.35;

// 拖尾保留时间
uniform float trail_time
    : hint_range(0.0, 0.15, 0.001) = 0.045;


// ==================== 随机数 ====================

float random01(inout uint state) {
    state = state * 747796405u + 2891336453u;

    uint x = (
        (state >> ((state >> 28u) + 4u)) ^ state
    ) * 277803737u;

    return float(
        ((x >> 22u) ^ x) >> 8u
    ) / 16777216.0;
}


// ==================== 初始化 ====================

void start() {
    uint seed = RANDOM_SEED + NUMBER;

    // 参数保护
    float a = max(
        0.0,
        min(inner_radius, outer_radius)
    );

    float b = max(
        a,
        max(inner_radius, outer_radius)
    );

    float c = clamp(stop_radius, 0.0, a);

    // 随机位置和朝向
    float angle = TAU * random01(seed);

    vec2 forward = -vec2(
        cos(angle),
        sin(angle)
    );

    // 在圆环面积上均匀分布
    float r0 = sqrt(
        mix(a * a, b * b, random01(seed))
    );

    // 在最终圆盘内随机确定停止位置
    float end_r = c * sqrt(random01(seed));

    float distance_to_go = r0 - end_r;

    float duration = max(stop_time, 0.0001);

    // 粒子局部 X 正方向指向圆心
    TRANSFORM = mat4(1.0);

    TRANSFORM[0].xy = forward;

    TRANSFORM[1].xy = vec2(
        -forward.y,
        forward.x
    );

    TRANSFORM[3].xy = -forward * r0;

    // 初速度
    VELOCITY = vec3(
        forward * (2.0 * distance_to_go / duration),
        0.0
    );

    // x：经过时间
    // y：总移动距离
    // z：最终半径
    // w：拖尾长度
    CUSTOM = vec4(
        0.0,
        distance_to_go,
        end_r,
        0.0
    );


    // ==================== 粒子颜色 ====================

    COLOR = spark_color;

    if (rainbow_particles) {
        // 为本次发射确定一个随机起始色相
        float offset =
            float(RANDOM_SEED & 65535u) / 65536.0;

        // 使用黄金比例分配每个粒子的色相
        float hue = fract(
            offset + float(INDEX) * 0.61803399
        );

        COLOR.rgb = beam_rainbow(
            hue * TAU,
            0.9
        );
    }
}


// ==================== 运动更新 ====================

void process() {
    float age = CUSTOM.x + DELTA;
    float duration = max(stop_time, 0.0001);

    // 剩余速度比例
    float q = clamp(
        1.0 - age / duration,
        0.0,
        1.0
    );

    // 拖尾对应的历史时刻
    float prev = clamp(
        1.0 - (age - trail_time) / duration,
        0.0,
        1.0
    );

    vec2 forward = TRANSFORM[0].xy;

    // 匀减速运动位置
    float radius =
        CUSTOM.z + CUSTOM.y * q * q;

    TRANSFORM[3].xy =
        -forward * radius;

    // 当前速度
    VELOCITY = vec3(
        forward * (2.0 * CUSTOM.y * q / duration),
        0.0
    );

    CUSTOM.x = age;

    // 当前时刻与历史时刻的位置差
    CUSTOM.w = max(
        0.0,
        CUSTOM.y * (prev * prev - q * q)
    );

    // 停止后的短暂淡出
    COLOR.a = spark_color.a * (
        1.0 - smoothstep(
            duration,
            max(duration + 0.0001, LIFETIME),
            age
        )
    );

    if (age >= LIFETIME) {
        ACTIVE = false;
    }
}