shader_type canvas_item;
uniform sampler2D sala : source_color, filter_linear_mipmap;

float sombra(vec2 uv, vec2 pies) {
	vec2 distancia = (uv - pies) / vec2(0.087, 0.026);
	return exp(-dot(distancia, distancia));
}

void fragment() {
	float aspecto = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 recorte = min(vec2(1.0), vec2(aspecto * 9.0 / 16.0, 16.0 / (9.0 * aspecto)));
	vec2 uv = (UV - 0.5) * recorte + 0.5;
	vec3 fondo = textureLod(sala, uv, 2.35).rgb * vec3(1.08, 1.02, 0.95);
	float luz = smoothstep(0.26, 0.59, UV.x);
	fondo = mix(vec3(0.085, 0.125, 0.106), fondo, 0.12 + 0.88 * luz);
	fondo *= 1.0 - 0.50 * smoothstep(0.75, 1.0, UV.y);
	fondo *= 1.0 - 0.58 * (sombra(UV, vec2(0.57, 0.765)) + sombra(UV, vec2(0.835, 0.777)));
	COLOR = vec4(fondo, 1.0);
}
