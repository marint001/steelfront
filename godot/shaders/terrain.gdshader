shader_type spatial;
render_mode cull_back, diffuse_burley;
uniform sampler2D hmap : filter_nearest, repeat_disable;
uniform sampler2D cover : filter_linear, repeat_disable;
uniform sampler2D noise_tex : filter_nearest, repeat_enable;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fog_tex : filter_linear, repeat_disable;
uniform float fog_full = 1.0;
uniform float fog_on = 0.0; // Commander view: ground nobody watches is darker
uniform vec2 half_size;
instance uniform vec4 tile; // world x, z of the corner, size, cell size
varying vec2 wp; varying float vh; varying float vs;
float dec(ivec2 i) { vec2 c = texelFetch(hmap, i, 0).rg; return (floor(c.r * 255.0 + .5) + floor(c.g * 255.0 + .5) * 256.0 - 32768.0) * .25; }
float hraw(vec2 p) { vec2 f = clamp((p + half_size) * .01, vec2(0.0), vec2(textureSize(hmap, 0)) - 1.001); ivec2 i = ivec2(f); f -= vec2(i);
	return mix(mix(dec(i), dec(i + ivec2(1, 0)), f.x), mix(dec(i + ivec2(0, 1)), dec(i + ivec2(1, 1)), f.x), f.y); }
float nz(vec2 p) { ivec2 i = ivec2(floor(p)); vec2 f = p - floor(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(texelFetch(noise_tex, i & ivec2(255), 0).r, texelFetch(noise_tex, (i + ivec2(1, 0)) & ivec2(255), 0).r, f.x), mix(texelFetch(noise_tex, (i + ivec2(0, 1)) & ivec2(255), 0).r, texelFetch(noise_tex, (i + ivec2(1)) & ivec2(255), 0).r, f.x), f.y); }
float height(vec2 p) { float h = hraw(p); if (h < 1.2) return h; float w = smoothstep(1.2, 7.0, h);
	return h + (nz(p * .0061) * .62 + nz(p * .0137) * .38 - .5) * w * (3.4 + min(h * .006, 5.0)); }
void vertex() {
	wp = tile.xy + VERTEX.xz * tile.z; float e = max(tile.w, 16.0); vh = height(wp);
	vec2 g = vec2(height(wp - vec2(e, 0)) - height(wp + vec2(e, 0)), height(wp - vec2(0, e)) - height(wp + vec2(0, e)));
	NORMAL = normalize(vec3(g.x, 2.0 * e, g.y)); vs = length(g) / (2.0 * e);
	VERTEX = vec3(VERTEX.x * tile.z, vh - VERTEX.y * (4.0 + tile.w * .9), VERTEX.z * tile.z);
}
vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }
void fragment() {
	float dist = length(VERTEX); vec2 cv = texture(cover, (wp + half_size) / 200.0 / vec2(textureSize(cover, 0)) + .5 / vec2(textureSize(cover, 0))).rg;
	float n1 = texture(grain, wp * .00042).r, n2 = texture(grain, wp * .0031).r, n3 = texture(grain, wp * .021).r, n4 = texture(grain, wp * .13).r;
	float big = nz(wp * .0021);
	// rice fields: plots with their own tint and thin banks
	vec2 q = vec2(wp.x / 150.0 + nz(wp * .004) * .8, wp.y / 115.0); ivec2 qi = ivec2(floor(q)); float id = texelFetch(noise_tex, qi & ivec2(255), 0).r, id2 = texelFetch(noise_tex, (qi + ivec2(91, 37)) & ivec2(255), 0).r;
	vec3 field = mix(vec3(.30, .40, .17), vec3(.46, .42, .25), id); field = mix(field, vec3(.24, .37, .16), step(.7, id2)); field *= .86 + .28 * n3;
	vec2 qe = min(fract(q), 1.0 - fract(q)) * vec2(150.0, 115.0); field = mix(field * .72, field, smoothstep(.6, 2.2, min(qe.x, qe.y) + dist * .004));
	field = mix(field, vec3(.375, .41, .22) * (.85 + .3 * n1), smoothstep(6000.0, 22000.0, dist));
	float f = smoothstep(.25, .75, cv.r + (n2 - .5) * .5 + (big - .5) * .3 * step(.02, cv.r));
	vec3 col = mix(field, vec3(.22, .33, .145) * (.8 + .4 * n3), f);
	col = mix(col, vec3(.22, .27, .16), smoothstep(650.0, 1300.0, vh) * .5);
	col = mix(col, vec3(.50, .45, .38) * (.85 + .3 * n4), cv.g * .6);
	float rock = smoothstep(.5, .95, vs + (n3 - .5) * .3); col = mix(col, vec3(.40, .36, .30) * (.7 + .6 * n4), rock);
	col = mix(vec3(.64, .58, .43) * (.9 + .2 * n4), col, smoothstep(1.3, 2.6, vh + (n3 - .5)));
	if (vh < -.3) col = mix(vec3(.45, .43, .32), vec3(.18, .24, .24), clamp(-vh / 12.0, 0.0, 1.0));
	col *= mix(.82 + .36 * n4, 1.0, smoothstep(20.0, 500.0, dist));
	if (fog_on > 0.0) { float fg = texture(fog_tex, wp / fog_full + .5).a * fog_on; col = mix(col, vec3(dot(col, vec3(.3, .59, .11))) * vec3(.42, .47, .52), fg * .8); }
	ALBEDO = lin(col); ROUGHNESS = .96; SPECULAR = .15;
	float bump = (1.0 - smoothstep(60.0, 900.0, dist)) * .35; vec3 bn = vec3(texture(grain, wp * .13 + vec2(.004, 0)).r - n4, 0.0, texture(grain, wp * .13 + vec2(0, .004)).r - n4);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(-bn * bump * 2.0, 0.0)).xyz);
}
