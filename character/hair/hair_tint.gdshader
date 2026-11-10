shader_type canvas_item;

uniform vec4 hair_color : source_color = vec4(0.09, 0.09, 0.09, 1.0);
uniform float hat_hairline = 0.0;
varying vec4 inherited_color;

void vertex() {
	inherited_color = COLOR;
}

void fragment() {
	// Preserve the drawing's silhouette; every style uses the selected hair color.
	COLOR = vec4(hair_color.rgb, texture(TEXTURE, UV).a * hair_color.a * step(hat_hairline, UV.y)) * inherited_color;
}
