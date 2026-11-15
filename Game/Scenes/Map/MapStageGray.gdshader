shader_type canvas_item;
uniform float gray_amount = 0.0;
void fragment() {
 vec4 pixel = COLOR;
 float luminance = dot(pixel.rgb,vec3(0.299,0.587,0.114));
 COLOR = vec4(mix(pixel.rgb,vec3(luminance*.88+0.025),gray_amount),pixel.a);
}
