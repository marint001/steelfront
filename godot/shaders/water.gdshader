shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 origin;
varying vec2 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz + origin; }
void fragment() {
	float d = length(VERTEX), t = TIME;
	vec2 a = wp * .011 + vec2(t * .012, t * .007), b = wp * .034 - vec2(t * .02, -t * .014), c = wp * .0017 + t * .001; float e = .004;
	vec2 g = vec2(texture(grain, a + vec2(e, 0)).r - texture(grain, a - vec2(e, 0)).r, texture(grain, a + vec2(0, e)).r - texture(grain, a - vec2(0, e)).r) + .6 * vec2(texture(grain, b + vec2(e, 0)).r - texture(grain, b - vec2(e, 0)).r, texture(grain, b + vec2(0, e)).r - texture(grain, b - vec2(0, e)).r);
	float k = 1.0 / (1.0 + d * .0012); NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-g.x * k, 1.0, -g.y * k)), 0.0)).xyz);
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = mix(vec3(.012, .06, .085), vec3(.02, .10, .12), texture(grain, c).r); ROUGHNESS = mix(.12, .35, smoothstep(500.0, 9000.0, d)); METALLIC = 0.0; SPECULAR = .6; ALPHA = mix(.82, .98, fr);
}
