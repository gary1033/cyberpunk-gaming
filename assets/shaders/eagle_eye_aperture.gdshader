shader_type canvas_item;

uniform vec2 lens_center;
uniform vec2 viewport_size;
uniform float aperture_radius;

void fragment() {
	float distance_to_center = distance(SCREEN_UV * viewport_size, lens_center);
	COLOR.a *= 1.0 - smoothstep(aperture_radius - 7.0, aperture_radius, distance_to_center);
}
