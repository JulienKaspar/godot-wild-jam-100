shader_type canvas_item;

uniform float speed : hint_range(0.0, 10.0) = 2.0;
uniform float frequency : hint_range(0.0, 50.0) = 10.0;
uniform float amplitude : hint_range(0.0, 0.2) = 0.02;

uniform float offset_x;
uniform float wobble_x;

void fragment() {
	vec2 warped_uv = UV;
	//warped_uv.y += sin(warped_uv.x * frequency + TIME * speed) * amplitude;
	
	warped_uv.x += wobble_x * pow(UV.y, 2.0);
	warped_uv.x += offset_x;
	if (warped_uv.x <= 0.0) {
		COLOR = vec4(1.0, 0.0, 0.0, 0.0);
	} else {
		// Sample the original texture using the distorted UVs
		COLOR = texture(TEXTURE, warped_uv);
	}
}
