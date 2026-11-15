shader_type canvas_item;
uniform vec2 blur_step = vec2(0.02);
varying float vertex_opacity;
void vertex() { vertex_opacity = COLOR.a; }
void fragment() {
 float a = texture(TEXTURE,UV).a*0.20;
 a += texture(TEXTURE,UV+vec2(blur_step.x,0.0)).a*0.12;
 a += texture(TEXTURE,UV-vec2(blur_step.x,0.0)).a*0.12;
 a += texture(TEXTURE,UV+vec2(0.0,blur_step.y)).a*0.12;
 a += texture(TEXTURE,UV-vec2(0.0,blur_step.y)).a*0.12;
 a += texture(TEXTURE,UV+blur_step).a*0.08;
 a += texture(TEXTURE,UV-blur_step).a*0.08;
 a += texture(TEXTURE,UV+vec2(blur_step.x,-blur_step.y)).a*0.08;
 a += texture(TEXTURE,UV+vec2(-blur_step.x,blur_step.y)).a*0.08;
 COLOR = vec4(0.16,0.065,0.02,a*0.62*vertex_opacity);
}
