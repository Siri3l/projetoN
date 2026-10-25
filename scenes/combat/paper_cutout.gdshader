shader_type canvas_item;

varying vec4 inherited_color;

void vertex() {
	inherited_color = COLOR;
}

void fragment() {
	vec4 drawing = texture(TEXTURE, UV);
	float white_paper = smoothstep(0.72, 0.88, min(drawing.r, min(drawing.g, drawing.b)));
	COLOR = vec4(drawing.rgb, drawing.a * (1.0 - white_paper)) * inherited_color;
}
