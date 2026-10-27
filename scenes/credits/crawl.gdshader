shader_type canvas_item;
uniform float progress = 0.0;

void fragment() {
 float width_at_depth = mix(0.18, 1.0, UV.y);
 float u = (UV.x - 0.5) / width_at_depth + 0.5;
 float v = (UV.y - 1.0) * 0.55 + progress;
 if (u < 0.0 || u > 1.0 || v < 0.0 || v > 1.0) {
  COLOR = vec4(0.0);
 } else {
  COLOR = texture(TEXTURE, vec2(u, v));
  COLOR.a *= smoothstep(0.02, 0.22, UV.y);
 }
}
