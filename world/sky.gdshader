shader_type sky;

// Dusty alien sky with a sun halo and a large ringless moon.
uniform vec3 zenith : source_color = vec3(0.16, 0.11, 0.27);
uniform vec3 middle : source_color = vec3(0.55, 0.27, 0.30);
uniform vec3 horizon : source_color = vec3(0.93, 0.62, 0.42);
uniform vec3 moon_direction = vec3(-0.35, 0.32, -0.88);
uniform vec3 moon_color : source_color = vec3(0.78, 0.66, 0.72);

void sky() {
	float up = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 color = mix(horizon, middle, smoothstep(0.0, 0.22, up));
	color = mix(color, zenith, smoothstep(0.18, 0.75, up));
	if (LIGHT0_ENABLED) {
		float facing = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
		color += vec3(1.0, 0.72, 0.45) * pow(facing, 24.0) * 0.45;
		color += vec3(1.0, 0.95, 0.85) * smoothstep(0.9993, 0.9996, facing);
	}
	vec3 m = normalize(moon_direction);
	float d = distance(EYEDIR, m);
	if (d < 0.11) {
		float shade = clamp(0.55 + (EYEDIR.x - m.x) * 5.0, 0.15, 1.0);
		float edge = 1.0 - smoothstep(0.103, 0.11, d);
		color = mix(color, moon_color * shade, edge * 0.8);
	}
	COLOR = color;
}
