shader_type canvas_item;
uniform vec4 face_tint : source_color = vec4(0.22, 0.58, 0.92, 1.0);
varying vec4 inherited_color;
void vertex() {
 inherited_color = COLOR;
}
void fragment() {
 vec4 source = texture(TEXTURE, UV);
 // Replace only the green enamel; keep the original warm gold rim and highlights.
 float green = smoothstep(0.025, 0.14, source.g - max(source.r, source.b));
 float luminance = dot(source.rgb, vec3(0.299, 0.587, 0.114));
 vec3 enamel = face_tint.rgb * (0.35 + luminance * 1.2);
 enamel = mix(enamel, vec3(1.0), smoothstep(0.65, 1.0, luminance) * 0.35);
 COLOR = vec4(mix(source.rgb, enamel, green), source.a) * inherited_color;
}
