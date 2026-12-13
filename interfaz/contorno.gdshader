shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, depth_draw_never;

// Expande la silueta unos píxeles manteniendo la profundidad de la malla.
void vertex() {
	vec4 vista = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 clip = PROJECTION_MATRIX * vista;
	vec3 normal = MODELVIEW_NORMAL_MATRIX * NORMAL;
	vec2 borde = (PROJECTION_MATRIX * vec4(normal, 0.0)).xy;
	POSITION = clip;
	POSITION.xy += 4.0 * borde / max(length(borde), 0.001) * clip.w / VIEWPORT_SIZE;
}

void fragment() {
	ALBEDO = vec3(1.0, 0.70, 0.28);
}
