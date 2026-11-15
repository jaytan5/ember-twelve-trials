shader_type canvas_item;
uniform float settings_pressed : hint_range(0.0, 1.0) = 0.0;
void fragment() {
 // Source pixels: use only the existing gear region in the full 2172 x 133 header.
 vec2 gear_delta = (UV * vec2(2172.0, 133.0) - vec2(2102.0, 66.0)) / 65.0;
 float gear = 1.0 - smoothstep(0.91, 1.0, length(gear_delta));
 COLOR.rgb *= 1.0 - gear * settings_pressed * 0.24;
}
