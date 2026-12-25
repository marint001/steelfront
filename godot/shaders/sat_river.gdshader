shader_type canvas_item;
// River water on zoomed maps: wherever the ground is below the water, UV.x = its height
#include "land.gdshaderinc"
uniform vec2 from; // world metres of the mesh's origin
uniform float m; // metres per pixel: from far away rivers are blue, like on any map
varying vec2 wp;
void vertex() { wp = from + VERTEX; }
void fragment() { float d = UV.x - height(wp); if (d < -.03 * max(m - 10.0, 0.0)) discard; COLOR = vec4(mix(mix(vec3(.36, .37, .26), vec3(.17, .25, .22), clamp(d / 4.0, 0.0, 1.0)), vec3(.25, .50, .66), smoothstep(4.0, 25.0, m)), 1.0); }
