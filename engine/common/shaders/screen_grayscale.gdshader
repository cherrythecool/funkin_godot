shader_type canvas_item;

uniform float mix_amount : hint_range(0.0, 1.0, 0.01) = 1;
uniform vec3 dot_constant = vec3(0.333333);

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;

void fragment() {
	vec3 screen_rgb = texture(SCREEN_TEXTURE, SCREEN_UV).rgb;
	COLOR.rgb = mix(screen_rgb, vec3(dot(screen_rgb, dot_constant)), mix_amount);
}
