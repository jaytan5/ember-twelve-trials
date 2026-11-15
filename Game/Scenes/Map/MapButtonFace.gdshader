shader_type canvas_item;
uniform float press_depth = 0.0;
uniform bool round_face = false;
varying vec4 vertex_tint;
void vertex() { vertex_tint = COLOR; }
void fragment() {
 vec4 base = texture(TEXTURE,UV);
 float face;
 if (round_face) {
  face = 1.0 - smoothstep(0.29,0.34,length(UV-vec2(0.5,0.47)));
 } else {
  vec2 edge = abs(UV-vec2(0.5,0.47));
  face = (1.0-smoothstep(0.35,0.39,edge.x))*(1.0-smoothstep(0.23,0.28,edge.y));
 }
 vec4 shifted = texture(TEXTURE,UV-vec2(0.0,0.018*press_depth));
 vec4 pixel = mix(base,shifted,face*press_depth);
 pixel.rgb *= 1.0-face*press_depth*0.14;
 COLOR = pixel*vertex_tint;
}
