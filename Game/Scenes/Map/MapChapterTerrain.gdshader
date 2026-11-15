shader_type canvas_item;
uniform sampler2D chapter_mask : filter_linear;
uniform vec3 chapter_reveal = vec3(0.0);
uniform vec2 design_size = vec2(1671.0, 941.0);
float grain(vec2 p) {
 return sin(p.x * 0.043 + sin(p.y * 0.031) * 2.2) * 0.5 + sin(p.y * 0.056 + p.x * 0.019) * 0.5;
}
float ink(vec2 p, vec2 origin, float progress) {
 if (progress <= 0.0) { return 0.0; }
 if (progress >= 0.999) { return 1.0; }
 float radius = mix(-80.0, 850.0, progress);
 float distance_to_origin = length(p - origin) + grain(p) * 19.0;
 return 1.0 - smoothstep(radius - 48.0, radius + 48.0, distance_to_origin);
}
void fragment() {
 vec4 original = COLOR;
 vec4 mask = texture(chapter_mask, UV);
 vec3 coverage = mask.rgb * mask.a;
 vec2 p = UV * design_size;
 float hidden = coverage.r * (1.0 - ink(p, vec2(341.0,432.0), chapter_reveal.r));
 hidden += coverage.g * (1.0 - ink(p, vec2(923.0,434.0), chapter_reveal.g));
 hidden += coverage.b * (1.0 - ink(p, vec2(865.0,722.0), chapter_reveal.b));
 float luminance = dot(original.rgb, vec3(0.299,0.587,0.114));
 vec3 gray = vec3(luminance);
 COLOR = vec4(mix(original.rgb, gray, clamp(hidden,0.0,1.0)), original.a);
}
