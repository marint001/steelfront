shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// Blades of grass around the camera, see grass.gd. A blade is one triangle; the card puts it on the ground, bends it in the wind and gives it the colour of the field.
#include "land.gdshaderinc"
instance uniform vec4 patch_at; // world x and z of the corner of this patch
uniform sampler2D mask : filter_linear, repeat_disable; // white: roads and buildings, no grass
uniform vec4 mask_at; // world x, z of its corner, size
uniform vec2 eye; // the camera in world metres
uniform float reach = 60.0;
uniform float map_r; // width of the terrain and of its smallest triangles: grass stands on what is drawn, not on the exact height
uniform float map_w; // patch_at.z: how much finer the ground is there (temples)
uniform float cell = .5;
varying vec3 tone;
uint mixed(uint n) { n = (n ^ 61u) ^ (n >> 16u); n *= 9u; n ^= n >> 4u; n *= 0x27d4eb2du; return n ^ (n >> 15u); }
void vertex() {
	vec2 at = patch_at.xy + VERTEX.xz; ivec2 id = ivec2(floor(at / cell + .5)); uint seed = mixed(uint(id.x) * 73856093u ^ uint(id.y) * 19349663u ^ uint(UV2.x) * 83492791u);
	vec4 rnd = vec4(uvec4(seed, seed >> 8u, seed >> 16u, seed >> 24u) & uvec4(255u)) / 255.0; vec2 off = (rnd.xy - .5) * cell * 1.7; vec2 p = at + off; float d = distance(p, eye);
	float far = d / reach; bool none = far > 1.0 || rnd.w < far * far * .85; vec4 big = vec4(0.0); float h = 0.0; vec2 slope = vec2(0.0);
	if (!none) {
		float map_st = map_w / max(1.0, patch_at.z); vec2 f = (p + map_r * .5) / map_st, i = floor(f); f -= i; vec2 q = i * map_st - map_r * .5; float h1 = height(q + vec2(map_st, 0.0)), h2 = height(q + vec2(0.0, map_st));
		if (f.x + f.y <= 1.0) { float h0 = height(q); slope = vec2(h1 - h0, h2 - h0); h = h0 + dot(slope, f); } else { float h3 = height(q + vec2(map_st)); slope = vec2(h3 - h2, h3 - h1); h = h3 - dot(slope, 1.0 - f); }
		slope /= map_st; vec2 cv = textureLod(cover, (p + half_size) / 200.0 / vec2(textureSize(cover, 0)) + .5 / vec2(textureSize(cover, 0)), 0.0).rg; vec2 vb = mown(p);
		none = h < 2.0 || length(slope) > .55 || max(vb.x, vb.y) > .05 || rnd.z < cv.r * .45 + cv.g * .9 - .1 || textureLod(mask, (p - mask_at.xy) / mask_at.z, 0.0).r > .3;
		if (!none) tone = land(p, h, length(slope), vb, 40.0);
	}
	if (none) { VERTEX = vec3(0.0, -2000.0, 0.0); }
	else {
		float tuft = textureLod(grain, p * .011, 0.0).r, tall = mix(.16, .85, smoothstep(.38, .68, tuft)) * (.6 + .7 * rnd.w) * (1.0 - far * far * .6); // short and tall patches
		float a = rnd.z * TAU, t = UV.y; vec2 side = vec2(cos(a), sin(a)); float gust = sin(TIME * 1.7 + p.x * .11 + p.y * .07) * .6 + sin(TIME * 3.9 + p.x * .5 + rnd.x * 3.0) * .25;
		vec2 lean = (vec2(-side.y, side.x) * (.25 + .5 * rnd.x) + vec2(.35, .2) * (.5 + gust)) * tall * .5 * t; float w = (.018 + .016 * rnd.y) * (1.0 + d * .035);
		VERTEX = vec3(VERTEX.x + off.x + side.x * UV.x * w + lean.x, h - .04 + tall * t, VERTEX.z + off.y + side.y * UV.x * w + lean.y);
		tone = lin(mix(tone, vec3(.40, .47, .20), .35) * (.62 + .62 * t) * (.82 + .36 * rnd.x));
	}
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() { ALBEDO = tone; ROUGHNESS = 1.0; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
