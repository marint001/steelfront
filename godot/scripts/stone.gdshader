shader_type spatial;
render_mode diffuse_lambert;
// Old stone of the Khmer temples (temple.gd, src/js/detail_temples.js), without textures. COLOR.rgb is the stone (sRGB), UV.x the height above the ground,
// UV.y the kind of surface: 0 = laterite, 2 = a single block, 3 = water, 5 = built of blocks, 6 = carved; 8 more for what hangs over a passage.
// Broken walls: `low` has the height that is left for every square of the plan, see temple.gd.
uniform sampler2D low : filter_nearest, repeat_disable; uniform vec4 grid = vec4(0.0); // corner x, z, size of a square, 1 = something is broken
instance uniform vec3 tint = vec3(1.0);
varying vec3 p; varying vec3 pn; varying flat int kind; varying float up; varying float sunk; // sunk: 1 where a piece of a roof has lost its hold
float hash(vec3 q) { q = fract(q * .3183099 + .1); q *= 17.; return fract(q.x * q.y * q.z * (q.x + q.y + q.z)); }
float noise(vec3 x) {
	vec3 i = floor(x), f = fract(x); f = f * f * (3. - 2. * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() {
	int id = int(UV.y + .5); kind = id % 8; up = UV.x; sunk = 0.;
	if (grid.w > .5) {
		float cut = texelFetch(low, clamp(ivec2(floor((VERTEX.xz - grid.xy) / grid.z)), ivec2(0), textureSize(low, 0) - 1), 0).r;
		if (cut < 90.) { cut = max(.16, cut + (hash(vec3(floor(VERTEX.xz * 2. + 100.5), 1.)) - .5) * .7); if (VERTEX.y > cut) { if (id >= 8) { sunk = 1.; VERTEX.y -= 1.2; } else VERTEX.y = cut; } }
	}
	p = VERTEX; pn = NORMAL;
}
void fragment() {
	if (kind == 3) { // the ponds inside the walls
		vec2 w = p.xz * 1.7; float t = TIME * .5, k = .05 * smoothstep(.25, .02, length(dFdx(p))); NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4((noise(vec3(w, t)) - .5) * k, 1., (noise(vec3(w + 40., t)) - .5) * k, 0.)).xyz);
		ALBEDO = mix(vec3(.03, .04, .022), vec3(.05, .075, .02), smoothstep(.5, .56, noise(vec3(p.xz * .3, 2.)) * .55 + noise(vec3(p.xz * 2.6, 5.)) * .45) * smoothstep(.45, .6, noise(vec3(p.xz * .12, 9.)))); ROUGHNESS = .12; SPECULAR = .5;
	} else {
	if (sunk > .001 && sunk > .12 + .4 * noise(p * 2.3)) discard; // a ragged edge
	vec3 fl = pn; if (grid.w > .5) { fl = normalize(cross(dFdx(p), dFdy(p))); vec3 v = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); NORMAL = dot(v, VIEW) < 0. ? -v : v; } // the slopes of broken walls
	vec3 c = pow(COLOR.rgb * tint, vec3(2.2)), a = abs(fl), q = p + 50.; float m = max(length(dFdx(p)), length(dFdy(p))); // metres per pixel
	vec2 s = a.y > .72 ? q.xz : a.x > a.z ? vec2(q.z, q.y) : vec2(q.x, q.y); float near = smoothstep(.12, .02, m), dark = 1.;
	if (kind == 5 || kind == 0) { // courses of blocks, every one a little different, with open joints
		float h = kind == 0 ? .38 : .46, row = floor(s.y / h), len = h * (1.7 + hash(vec3(row, 3., 1.))), x = s.x / len + hash(vec3(row, 9., 5.)), id = floor(x);
		vec2 f = vec2(fract(x) * len, s.y - row * h), d = min(f, vec2(len, h) - f); float w = .011 + m * .5;
		c *= 1. + (hash(vec3(id, row, 2.)) - .5) * .3 * smoothstep(.5, .1, m); dark *= 1. - (1. - smoothstep(w, w * 2.2, min(d.x, d.y))) * .5 * near * min(1., .03 / (m + .012));
	}
	if (kind == 0) c *= mix(1., .62 + .7 * noise(q * 11.), near); // laterite is full of holes
	if (kind == 6) { // rows of carving
		float y = a.y > .72 ? s.y : q.y, r = noise(vec3(s.x * 7., floor(y / .16) * 3., s.x)) ; dark *= 1. - near * (.34 * smoothstep(.3, .75, r) + .22 * smoothstep(.72, 1., abs(fract(y / .16) * 2. - 1.)));
	}
	float n1 = noise(q * vec3(1.5, .22, 1.5)), n2 = noise(q * .55 + 7.), n3 = noise(q * 3.1 + 3.);
	c = mix(c, vec3(.055, .055, .05), smoothstep(.42, .95, n1 * .7 + n2 * .5) * (a.y > .5 ? .55 : .5)); // black algae in the tracks of the rain
	c = mix(c, vec3(.32, .34, .26), smoothstep(.62, .85, n3 * .55 + n2 * .5) * (kind == 0 ? .16 : .36)); // lichen
	c = mix(c, vec3(.075, .1, .03), smoothstep(1.1, 0., up + n3 * .8) * .55); // moss at the foot
	ALBEDO = c * dark * (.9 + .2 * n3); ROUGHNESS = .95; SPECULAR = .15;
	}
}
