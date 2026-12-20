// A Gaussian blur shader for Godot 4.3 - 4.5
shader_type canvas_item;

const int M = 16;
const int N = 2 * M + 1;

uniform float	opacity = 1.0;
uniform float 	strength = 1.f;
uniform float 	scale = 1.f;
uniform vec2 	offset = vec2(0, 0);

vec4 box_blur(sampler2D tex, vec2 uv, vec2 texture_resolution)
{
	 // Get one texel offset in UV space
	 vec2 pix_uv = texture_resolution;
	 
	 // 4x4 Gaussian. Kernel (unnormalized):
	 // (1 3 3 1)
	 // (3 9 9 3)
	 // (3 9 9 3)
	 // (1 3 3 1)
	 float su = pix_uv.x * 0.75 * strength;
	 float sv = pix_uv.y * 0.75 * strength;
	 vec4 g4x4 = 0.25*(	texture(tex, vec2(uv.x-su, uv.y-sv)) +
						texture(tex, vec2(uv.x+su, uv.y-sv)) +
						texture(tex, vec2(uv.x-su, uv.y+sv)) +
						texture(tex, vec2(uv.x+su, uv.y+sv)));
		
	return g4x4;
}

void fragment()
{
	vec4 texture = texture(TEXTURE, UV);
	
	vec2 base_offset = vec2(1.0 - scale, 1.0 - scale) * 0.5;
	vec4 shadow = vec4(0.0, 0.0, 0.0, box_blur(TEXTURE, UV * scale + base_offset + offset, TEXTURE_PIXEL_SIZE).a * opacity);
	COLOR = mix(shadow, texture, texture.a);
}
