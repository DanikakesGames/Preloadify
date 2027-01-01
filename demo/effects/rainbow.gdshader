shader_type canvas_item;
// Slides a rainbow across a 2D shape

void fragment() {
	COLOR.rgb = 0.5 + 0.5 * cos(TIME * 2.0 + UV.x * 6.0 + vec3(0.0, 2.0, 4.0));
}
