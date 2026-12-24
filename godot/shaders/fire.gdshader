shader_type spatial;
render_mode unshaded, blend_add, skip_vertex_transform, cull_disabled, depth_draw_never, shadows_disabled;
// Each instance is one particle; its motion is computed here. basis.x = velocity, basis.y = (birth, life, size0), basis.z = (size1, drag, gravity)
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float now;
varying float age; varying vec4 col; varying vec2 seed;
void vertex() {
	vec3 v = MODEL_MATRIX[0].xyz, a = MODEL_MATRIX[1].xyz, b = MODEL_MATRIX[2].xyz, p = MODEL_MATRIX[3].xyz; float t = now - a.x; age = t / max(a.y, .001);
	float k = max(b.y, .02); p += v * (1.0 - exp(-k * t)) / k; p.y += .5 * b.z * t * t; float s = mix(a.z, b.x, sqrt(clamp(age, 0.0, 1.0)));
	if (age >= 1.0 || t < 0.0) s = 0.0;
	seed = fract(p.xz * .013 + a.x * .37); col = COLOR; vec4 c = VIEW_MATRIX * vec4(p, 1.0); c.xy += VERTEX.xy * s; VERTEX = c.xyz; NORMAL = vec3(0, 0, 1);
}
void fragment() {
	vec2 q = UV - .5; float r = length(q) * 2.0, n = texture(grain, UV * .045 + seed).r * .65 + texture(grain, UV * .11 + seed.yx).r * .35;
	float a = smoothstep(1.0, .25, r + (n - .5) * .9) * (1.0 - age) * col.a; if (a < .004) discard; ALBEDO = col.rgb * (1.0 + 3.0 * (1.0 - age)); ALPHA = a;
}
