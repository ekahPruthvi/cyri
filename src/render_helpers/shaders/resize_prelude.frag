precision highp float;

#if defined(DEBUG_FLAGS)
uniform float cyri_tint;
#endif

varying vec2 cyri_v_coords;
uniform vec2 cyri_size;

uniform mat3 cyri_input_to_curr_geo;
uniform mat3 cyri_curr_geo_to_prev_geo;
uniform mat3 cyri_curr_geo_to_next_geo;
uniform vec2 cyri_curr_geo_size;

uniform sampler2D cyri_tex_prev;
uniform mat3 cyri_geo_to_tex_prev;

uniform sampler2D cyri_tex_next;
uniform mat3 cyri_geo_to_tex_next;

uniform float cyri_progress;
uniform float cyri_clamped_progress;

uniform vec4 cyri_corner_radius;
uniform float cyri_clip_to_geometry;

uniform float cyri_alpha;
uniform float cyri_scale;

float cyri_rounding_alpha(vec2 coords, vec2 size, vec4 corner_radius);

// Compatibility aliases for custom shaders written for niri.
#define niri_v_coords cyri_v_coords
#define niri_size cyri_size
#define niri_input_to_curr_geo cyri_input_to_curr_geo
#define niri_curr_geo_to_prev_geo cyri_curr_geo_to_prev_geo
#define niri_curr_geo_to_next_geo cyri_curr_geo_to_next_geo
#define niri_curr_geo_size cyri_curr_geo_size
#define niri_tex_prev cyri_tex_prev
#define niri_geo_to_tex_prev cyri_geo_to_tex_prev
#define niri_tex_next cyri_tex_next
#define niri_geo_to_tex_next cyri_geo_to_tex_next
#define niri_progress cyri_progress
#define niri_clamped_progress cyri_clamped_progress
#define niri_corner_radius cyri_corner_radius
#define niri_clip_to_geometry cyri_clip_to_geometry
#define niri_alpha cyri_alpha
#define niri_scale cyri_scale
#define niri_tint cyri_tint
#define niri_rounding_alpha cyri_rounding_alpha
