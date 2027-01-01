shader_type spatial;
// A blob that wobbles and glows round its edge

uniform vec3 color : source_color = vec3(0.3, 0.8, 1.0);

void vertex() {
	VERTEX += NORMAL * sin(TIME * 3.0 + VERTEX.y * 8.0) * 0.06;
}

void fragment() {
	ALBEDO = color;
	EMISSION = color * pow(1.0 - dot(NORMAL, VIEW), 3.0) * 2.0;
	ROUGHNESS = 0.3;
}
