precision highp float;

#if defined(DEBUG_FLAGS)
uniform float cyri_tint;
#endif

varying vec2 cyri_v_coords;
uniform vec2 cyri_size;

uniform mat3 cyri_input_to_geo;
uniform vec2 cyri_geo_size;

uniform sampler2D cyri_tex;
uniform mat3 cyri_geo_to_tex;

uniform float cyri_progress;
uniform float cyri_clamped_progress;
uniform float cyri_random_seed;

uniform float cyri_alpha;
uniform float cyri_scale;

