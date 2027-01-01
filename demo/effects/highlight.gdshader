shader_type spatial;
render_mode unshaded, blend_add;
// Pulses over whatever it's put on

void fragment() {
	ALBEDO = vec3(1.0, 0.7, 0.2) * (0.35 + 0.25 * sin(TIME * 5.0));
}
