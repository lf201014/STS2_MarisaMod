shader_type canvas_item;
render_mode blend_sub;

uniform sampler2D noise_tex;
uniform float glow_factor = 1.5;
uniform float glow_factor2 = 1.6;
uniform float rainbow_ratio = 1.0;
uniform vec4 beam_color : source_color = vec4(0.13, 0.4, 0.7, 1.0);
uniform float progress: hint_range(0.0, 1.0) = 1.0;
uniform float size = 1.0;

const float BEAM_SATURATION = 0.9;

#include "res://Materials/Shader/Beam/SparkBeamBody.gdshaderinc"
