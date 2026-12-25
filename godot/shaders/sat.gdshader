shader_type canvas_item;
// The ground seen from straight above, for maps that are zoomed in: the same colours as the real ground, lit from the north-west. See sat.gd
#include "land.gdshaderinc"
uniform vec2 at;     // world metres in the middle
uniform vec2 area;   // metres shown
uniform float m;     // metres per pixel
void fragment() {
	vec2 wp = at + (UV - .5) * area; float e = max(8.0, m), h = height(wp); vec2 g = vec2(height(wp - vec2(e, 0)) - height(wp + vec2(e, 0)), height(wp - vec2(0, e)) - height(wp + vec2(0, e))) / (2.0 * e);
	vec3 c = land(wp, h, length(g), mown(wp), m * 250.0) * 1.18; float ex = mix(1.0, 3.0, smoothstep(3.0, 40.0, m));
	c *= clamp(1.0 - dot(g * ex, vec2(.75, .75)), .45, 1.6);
	if (h < 0.0) c = mix(vec3(.16, .36, .42), vec3(.06, .19, .29), clamp(-h / 14.0, 0.0, 1.0));
	COLOR = vec4(c, 1.0);
}
