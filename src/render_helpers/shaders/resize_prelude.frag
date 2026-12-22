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
