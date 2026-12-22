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

// Compatibility aliases for custom shaders written for niri.
#define niri_v_coords cyri_v_coords
#define niri_size cyri_size
#define niri_input_to_geo cyri_input_to_geo
#define niri_geo_size cyri_geo_size
#define niri_tex cyri_tex
#define niri_geo_to_tex cyri_geo_to_tex
#define niri_progress cyri_progress
#define niri_clamped_progress cyri_clamped_progress
#define niri_random_seed cyri_random_seed
#define niri_alpha cyri_alpha
#define niri_scale cyri_scale
#define niri_tint cyri_tint
