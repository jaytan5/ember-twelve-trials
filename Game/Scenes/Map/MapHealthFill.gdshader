shader_type canvas_item;
uniform float health_fraction : hint_range(0.0,1.0) = 1.0;
varying float slot_x;
void vertex() {
 // NinePatchRect UVs follow individual patches; local vertices track the whole slot.
 slot_x = VERTEX.x;
}
void fragment() {
 float edge = 34.0 + 207.0 * health_fraction;
 float visible_fill = 1.0 - smoothstep(edge - 0.45,edge + 0.45,slot_x);
 if (health_fraction <= 0.0) { visible_fill = 0.0; }
 if (health_fraction >= 1.0) { visible_fill = 1.0; }
 COLOR.a *= visible_fill;
}
