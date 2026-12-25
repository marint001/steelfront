// Paint for the detailed models: camouflage, dust and grain without textures. Included by paint.gdshader, paint_move.gdshader (turning
// wheels and tracks, close up) and wreck.gdshader (burnt out).
// COLOR.rgb is the base colour (sRGB), UV.x the height above the ground, UV.y what it is made of (DKIND in src/js/detail.js) + 8 * number of the wheel or track link.
uniform vec3 team : source_color = vec3(.24, .55, 1.);
uniform vec3 camo_a : source_color;
uniform vec3 camo_b : source_color;
uniform float amount_b = 1.0; // 0: only one camouflage colour
uniform vec3 tint = vec3(1.06); // paint brightness; a warm tint turns the green arsenals into desert tan
uniform vec3 dust : source_color = vec3(.52, .45, .33);
uniform float dusty = 1.0;
uniform float spots = 1.0; // camouflage scale: 4 = spots a quarter of the size
varying vec3 p;
varying flat int kind;
uniform vec4 panel = vec4(0.); // panel lines of aircraft: size of a panel in metres (0: none), rivets, radius of the body, sweep of the wings
varying vec3 pn;
float hash(vec3 q) { q = fract(q * .3183099 + .1); q *= 17.; return fract(q.x * q.y * q.z * (q.x + q.y + q.z)); }
float noise(vec3 x) {
	vec3 i = floor(x), f = fract(x); f = f * f * (3. - 2. * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
// <panels> also read by tools/preview_model.mjs: panel lines, rivets, slightly different panels and streaks along the airflow. m = metres per pixel
void panels(vec3 q, vec3 n, vec4 s, float m, inout vec3 c, inout float r) {
	float ax = abs(q.x); vec2 g;
	if (length(q.xy) < s.z) g = vec2(atan(q.x, q.y) * s.z, q.z); // round the body
	else if (abs(n.x) > .75) g = vec2(q.y * 1.3 + 40., q.z + q.y * s.w); // fins
	else g = vec2(ax * .9 + 80., q.z + (ax - s.z) * s.w); // wings
	float row = floor(g.x / s.x); g.y += hash(vec3(row, 3., 7.)) * s.x * 1.4; vec2 sz = vec2(s.x, s.x * 1.4), id = floor(g / sz), f = g - id * sz, d = min(f, sz - f);
	float h = hash(vec3(id, 1.7)), fade = smoothstep(.06, .012, m), w = .005 + m * .45, line = 1. - smoothstep(w, w + m, min(d.x, d.y));
	c *= 1. + (h - .5) * .13 * fade; r += (fract(h * 7.3) - .5) * .16 * fade; c *= 1. - line * .5 * fade * min(1., .02 / (m + .008));
	if (s.y > 0. && m < .012) { // rivets along the lines
		vec2 e = abs(d - .045); float a = d.x < d.y ? g.y : g.x, k = d.x < d.y ? e.x : e.y; vec2 o = vec2(k, abs(fract(a / .07) - .5) * .07);
		c *= 1. - (1. - smoothstep(.007, .007 + m, length(o))) * .4 * s.y * smoothstep(.012, .005, m);
	}
	c *= 1. - .16 * smoothstep(.5, .9, noise(vec3(q.x * 5., q.y * 5., q.z * .45))) - .1 * smoothstep(.55, .8, noise(q * 1.1 + 5.));
}
// </panels>
#ifdef MOVING
uniform sampler2D spin : filter_nearest; // one column per wheel (centre y, z, radius, steered; centre x, -, -, 1) or track link (centre y, z, turn, step; centre x, way to the next place y, z, 2) or leg (hip y, z, rest angle, phase; below the knee?, knee y, z, 3)
instance uniform vec4 roll; // metres driven, radians turned, steering angle; how much of a full stride a soldier takes
mat2 swing(float t) { float c = cos(t), s = sin(t); return mat2(vec2(c, -s), vec2(s, c)); } // y, z: a leg that hangs down moves forward
#endif
#ifdef WRECK
uniform float dent = .16; // metres
uniform float holes = .8; // 1: none
uniform float tyres = 1.; // 0: burnt off the rims
uniform float cut = 1e6; // buildings: broken off around this height
uniform vec3 seed;
#endif
#ifdef HURT
uniform vec4 hits[24]; // where a building was hit, w = size of the hole
uniform int n_hits = 0;
#endif
void vertex() {
	int id = int(UV.y + .5); kind = id % 8; id = id / 8 - 1; p = VERTEX; pn = NORMAL;
#ifdef MOVING
	if (id >= 0) {
		vec4 a = texelFetch(spin, ivec2(id, 0), 0), b = texelFetch(spin, ivec2(id, 1), 0);
		if (b.w > 2.5) { // a soldier's leg swings at the hip and bends at the knee while it comes forward
			float f = roll.x * 2.2 + a.w; mat2 m;
			if (b.x > .5) { m = swing(-roll.w * (.15 + 1.05 * max(0., cos(f + .35)))); VERTEX.yz = m * (VERTEX.yz - b.yz) + b.yz; NORMAL.yz = m * NORMAL.yz; }
			m = swing(roll.w * (.62 * sin(f) + .1 - a.z)); VERTEX.yz = m * (VERTEX.yz - a.xy) + a.xy; NORMAL.yz = m * NORMAL.yz;
		} else {
		float way = roll.x - roll.y * b.x, t = way / a.z; vec2 go = vec2(0.);
		if (b.w > 1.5) { float f = fract(way / a.w); t = a.z * f; go = b.yz * f; }
		mat2 m = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t))); VERTEX.yz = m * (VERTEX.yz - a.xy) + a.xy + go; NORMAL.yz = m * NORMAL.yz;
		if (b.w < 1.5 && a.w > .5) { float s = roll.z; mat2 q = mat2(vec2(cos(s), -sin(s)), vec2(sin(s), cos(s))); vec2 c = vec2(b.x, a.y); VERTEX.xz = q * (VERTEX.xz - c) + c; NORMAL.xz = q * NORMAL.xz; }
		}
	}
#endif
#ifdef WRECK
	VERTEX += (vec3(noise(p * 1.3 + seed), noise(p * 1.3 + seed + 17.), noise(p * 1.3 + seed + 41.)) - .5) * 2. * dent;
#endif
}
void fragment() {
	vec3 c = pow(COLOR.rgb * (kind == 4 ? tint : vec3(1.1)), vec3(2.2)); float r = .8, m = 0., near = smoothstep(120., 40., -VERTEX.z);
	float grain = near > 0. ? noise(p * 13.) * .6 + noise(p * 41.) * .4 : .5; float dirt = 1.;
	if (kind == 4) {
		vec3 q = p * spots * vec3(1.05, 1.4, .72) + 7.3; float a = noise(q) + .3 * noise(q * 2.7), b = noise(q * 1.15 + 31.) + .3 * noise(q * 3.1 + 5.);
		c = mix(c, camo_a, smoothstep(.70, .725, a)); c = mix(c, camo_b, smoothstep(.84, .865, b) * amount_b); r = .72;
	} else if (kind == 0) { c = team * .8; r = .6; }
	else if (kind == 6) { r = .5; m = .15; dirt = .5; }
	else if (kind == 1) { r = .42; m = .55; }
	else if (kind == 2) { r = .95; }
	else if (kind == 3 || kind == 7) { r = .08; m = .4; dirt = .25; }
	if (panel.x > 0. && (kind == 0 || kind == 4 || kind == 6)) panels(p, normalize(pn), panel, max(length(dFdx(p)), length(dFdy(p))), c, r);
	float low = smoothstep(1.7, .1, UV.x) * .42 + .06; // dust gathers low down
	c = mix(c, dust, clamp(low * (.45 + grain * .9), 0., .75) * dirt * dusty * (kind == 2 ? .8 : 1.));
#ifdef HURT
	float burnt = 0., rag = (noise(p * .9) - .5) * .8 + (noise(p * 3.3) - .5) * .35;
	for (int i = 0; i < n_hits; i++) { // ragged holes with soot around them
		float w = hits[i].w; if (w < .1) continue;
		float d = (UV.x > .5 ? distance(p, hits[i].xyz) : distance(p.xz, hits[i].xz) * .8) / w; if (d > 2.4) continue;
		if (d + rag < .8 && UV.x > .5) discard;
		burnt = max(burnt, smoothstep(2.1, .7, d + rag));
	}
	c = mix(c, vec3(.014, .013, .012), burnt * .9); r = mix(r, 1., burnt); m *= 1. - burnt; AO = 1. - burnt * .75; if (!FRONT_FACING) { c *= .3; AO = .2; } // dark inside
#endif
#ifdef WRECK
	// soot, bare rusting steel and pale ash; the thin parts are eaten away
	vec3 w = p + seed; float n1 = noise(w * .55) * .6 + noise(w * 1.9) * .4, n2 = noise(w * 3.1 + 9.) * .6 + noise(w * 9.) * .4;
	if (kind == 2 && tyres < .5 && UV.x < 2.2) discard;
	if (UV.x > cut * (.55 + .6 * noise(vec3(w.x, 0., w.z) * .23) + .3 * noise(vec3(w.x, 3., w.z) * 1.1)) || (UV.x > .6 && n2 * .6 + n1 * .4 > holes)) discard;
	float soot = smoothstep(.22, .5, n1), rust = smoothstep(.38, .85, noise(w * 2.2 + 9.) * .45 + noise(w * 7.) * .3 + noise(w * 23.) * .25) * (kind == 5 ? .35 : 1.), ash = smoothstep(.66, .8, noise(w * 1.4 + 60.)) * .6;
	vec3 whole = c; if (kind == 0 || kind == 3) c = vec3(.03); c = mix(c * .35, vec3(.012, .011, .01), .55 + .43 * soot); c = mix(c, vec3(.13, .048, .017) * (.5 + grain), rust * .8); c = mix(c, vec3(.16, .15, .14), ash * .6 * smoothstep(-.2, .8, NORMAL.y + .4));
	if (cut < 1e5) c = mix(c, mix(whole, c * .7, smoothstep(.5, .72, noise(w * .16) * .75 + n1 * .25)), smoothstep(.7, .35, UV.x)); // runways and yards: burnt patches only
	if (!FRONT_FACING) c *= .4;
	r = .95; m = 0.;
#endif
	ALBEDO = c * mix(1., .82 + grain * .36, near); ROUGHNESS = clamp(r + (grain - .5) * .2 * near, .05, 1.); METALLIC = m; SPECULAR = .4;
}
