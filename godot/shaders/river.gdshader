shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
// The water of rivers. NORMAL holds the direction to the bank, UV.x half the width of the sheet. From far away the ground is drawn coarsely, so the sheet rises a little and gets as narrow as the water really is.
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 origin;
varying vec2 wp;
void vertex() {
	vec3 c = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float d = distance(c, CAMERA_POSITION_WORLD);
	VERTEX += NORMAL * (UV.x - 35.0 * smoothstep(1500.0, 5000.0, d)); VERTEX.y += max(0.0, d - 1200.0) * .0035; NORMAL = vec3(0.0, 1.0, 0.0);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz + origin;
}
void fragment() {
	float d = length(VERTEX), t = TIME; vec2 a = wp * .013 + vec2(t * .010, t * .006), b = wp * .041 - vec2(t * .016, -t * .011); float e = .004;
	vec2 g = vec2(texture(grain, a + vec2(e, 0)).r - texture(grain, a - vec2(e, 0)).r, texture(grain, a + vec2(0, e)).r - texture(grain, a - vec2(0, e)).r) + .5 * vec2(texture(grain, b + vec2(e, 0)).r - texture(grain, b - vec2(e, 0)).r, texture(grain, b + vec2(0, e)).r - texture(grain, b - vec2(0, e)).r);
	float k = .55 / (1.0 + d * .0015); NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-g.x * k, 1.0, -g.y * k)), 0.0)).xyz);
	ALBEDO = mix(vec3(.058, .066, .040), vec3(.095, .088, .052), texture(grain, wp * .0021).r); ROUGHNESS = mix(.14, .38, smoothstep(500.0, 9000.0, d)); METALLIC = 0.0; SPECULAR = .5;
}
