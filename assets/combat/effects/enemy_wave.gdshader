shader_type canvas_item;

uniform bool tentacles = false;
uniform float phase = 0.0;
uniform float amplitude = 0.0;
varying vec4 tint;

void vertex() {
	// Leave room for the outlines to bend past the original drawing.
	VERTEX *= 1.18;
	tint = COLOR;
}

void fragment() {
	vec2 sample_uv = (UV - vec2(0.5)) * 1.18 + vec2(0.5);
	if (tentacles) {
		float tip = smoothstep(0.53, 1.0, sample_uv.y);
		sample_uv.x -= sin(phase + sample_uv.y * 9.0 + sample_uv.x * 7.0) * tip * amplitude;
	} else {
		float body = 1.0 - smoothstep(0.72, 0.94, sample_uv.x);
		sample_uv.y -= sin(sample_uv.x * 12.0 - phase) * body * amplitude;
	}
	vec2 inside = step(vec2(0.0), sample_uv) * step(sample_uv, vec2(1.0));
	COLOR = texture(TEXTURE, sample_uv) * tint * inside.x * inside.y;
}
