shader_type spatial;
render_mode cull_back, diffuse_burley;
#include "land.gdshaderinc"
uniform sampler2D fog_tex : filter_linear, repeat_disable;
uniform float fog_full = 1.0;
uniform vec2 fog_mid = vec2(0.0);
uniform float fog_on = 0.0; // Commander view: ground nobody watches is darker
instance uniform vec4 tile; // world x, z of the corner, size, cell size
varying vec2 wp; varying float vh; varying float vs; varying vec2 vb; // vb: how much of this point is airbase, naval base
void vertex() {
	wp = tile.xy + VERTEX.xz * tile.z; float e = max(tile.w, 16.0); vh = height(wp); vb = mown(wp);
	vec2 g = vec2(height(wp - vec2(e, 0)) - height(wp + vec2(e, 0)), height(wp - vec2(0, e)) - height(wp + vec2(0, e)));
	NORMAL = normalize(vec3(g.x, 2.0 * e, g.y)); vs = length(g) / (2.0 * e);
	VERTEX = vec3(VERTEX.x * tile.z, vh - VERTEX.y * (4.0 + tile.w * .9), VERTEX.z * tile.z);
}
void fragment() {
	float dist = length(VERTEX); vec3 col = land(wp, vh, vs, vb, dist); float n4 = texture(grain, wp * .13).r;
	if (fog_on > 0.0) { float fg = texture(fog_tex, (wp - fog_mid) / fog_full + .5).a * fog_on; col = mix(col, vec3(dot(col, vec3(.3, .59, .11))) * vec3(.42, .47, .52), fg * .8); }
	ALBEDO = lin(col); ROUGHNESS = .96; SPECULAR = .15;
	float bump = (1.0 - smoothstep(60.0, 900.0, dist)) * .35; vec3 bn = vec3(texture(grain, wp * .13 + vec2(.004, 0)).r - n4, 0.0, texture(grain, wp * .13 + vec2(0, .004)).r - n4);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(-bn * bump * 2.0, 0.0)).xyz);
}
