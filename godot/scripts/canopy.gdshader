shader_type spatial; // canopy glass one can look through, close up only; the light version of a model has dark glass instead
render_mode blend_mix, depth_draw_never, specular_schlick_ggx;
void fragment() {
	float edge = pow(1. - clamp(dot(NORMAL, VIEW), 0., 1.), 2.5);
	ALBEDO = pow(COLOR.rgb, vec3(2.2)); ALPHA = mix(.24, .8, edge); ROUGHNESS = .04; METALLIC = .1; SPECULAR = .9;
}
