// A Gaussian blur shader for Godot 4.3 - 4.5
shader_type canvas_item;

const int M = 16;
const int N = 2 * M + 1;

// sigma = 10
const float coeffs[N] = float[N](
	0.012318109844189502,
	0.014381474814203989,
	0.016623532195728208,
	0.019024086115486723,
	0.02155484948872149,
	0.02417948052890078,
	0.02685404941667096,
	0.0295279624870386,
	0.03214534135442581,
	0.03464682117793548,
	0.0369716985390341,
	0.039060328279673276,
	0.040856643282313365,
	0.04231065439216247,
	0.043380781642569775,
	0.044035873841196206,
	0.04425662519949865,
	0.044035873841196206,
	0.043380781642569775,
	0.04231065439216247,
	0.040856643282313365,
	0.039060328279673276,
	0.0369716985390341,
	0.03464682117793548,
	0.03214534135442581,
	0.0295279624870386,
	0.02685404941667096,
	0.02417948052890078,
	0.02155484948872149,
	0.019024086115486723,
	0.016623532195728208,
	0.014381474814203989,
	0.012318109844189502
);

vec4 gaussian(sampler2D tex, vec2 uv, vec2 texture_resolution, ivec2 direction)
{
	ivec2 size = ivec2(1.f / texture_resolution);
	ivec2 pixel_coord = ivec2(uv * vec2(size));

	vec4 sum = vec4(0.0);

	for (int i = 0; i < N; ++i)
	{
		ivec2 pc = pixel_coord + direction * (i - M);
		if (pc.x < 0) pc.x = 0;
		if (pc.y < 0) pc.y = 0;
		if (pc.x >= size.x) pc.x = size.x - 1;
		if (pc.y >= size.y) pc.y = size.y - 1;

		sum += coeffs[i] * texelFetch(tex, pc, 0);
	}
	return sum;
}

uniform float strength = 1.f;

void fragment()
{
	vec4 texture = texture(TEXTURE, UV);
	vec4 g_x = gaussian(TEXTURE, UV, TEXTURE_PIXEL_SIZE, ivec2(vec2(1.f, 0.f) * strength));
	vec4 g_y = gaussian(TEXTURE, UV, TEXTURE_PIXEL_SIZE, ivec2(vec2(0.f, 1.f) * strength));
	vec4 shadow = mix(g_x, g_y, 0.5) * vec4(0.0, 0.0, 0.0, 1.0);
	COLOR = mix(shadow, texture, texture.a);
}
/*
uniform float strength = 0.015;

vec4 gaussianBlur(sampler2D source, vec2 uv, int samples, float amount) {
	vec4 color = texture(source, uv);
	amount *= strength;
	
	for (int i = 1; i < samples; i++) {
		float offset_x = sin(float(i) * 3.14 / amount) * amount - amount;
		float offset_y = cos(float(i) * 3.14 / amount) * amount + amount;

		color += texture(source, uv + vec2(offset_x, offset_y));
	}

	color = color / float(samples);

	return color;
}

void fragment() {
	COLOR = vec4(gaussianBlur(TEXTURE, UV, 12, 1).rgb, texture(TEXTURE, UV, 0.0).a);
}*/

/*shader_type canvas_item;


uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

// The radius of the blur effect (number of pixels to blur, NOT USED).
uniform int blur_radius : hint_range(1, 32) = 8;

// Controls the intensity of the blur. (NOT USED)
uniform float blur_strength : hint_range(0.1, 10.0) = 10.0;

// Direction of the fade: 0 = left, 1 = right, 2 = top, 3 = bottom.
uniform int fade_direction : hint_range(0, 3) = 0;

// Sets the cutoff point for the blur fade (0.0 to 1.0).
uniform float fade_cutoff : hint_range(0.0, 1.0) = 0.2;

// Controls the sharpness of the fade transition.
uniform float fade_intensity : hint_range(0.1, 10.0) = 2.0;


// Precomputed weights for the Gaussian kernel. (NOT USED)
float gaussian_weight(float i, float sigma) {
	return exp(-0.5 * (i * i) / (sigma * sigma));
}

// Precomputes the weights for the Gaussian kernel.
void calculate_kernel(out float kernel[32], int radius, float sigma) {
	float sum = 0.0;
	for (int i = 0; i <= radius; i++) {
		kernel[i] = gaussian_weight(float(i), sigma);
		sum += i == 0 ? kernel[i] : 2.0 * kernel[i];
	}
	for (int i = 0; i <= radius; i++) {
		kernel[i] /= sum;
	}
}

// Computes the fade factor based on the direction and UV coordinates.
float calculate_fade(vec2 uv) {
	float fade = 0.0;
	if (fade_direction == 0) {
		fade = uv.x; // Left to right
	} else if (fade_direction == 1) {
		fade = 1.0 - uv.x; // Right to left
	} else if (fade_direction == 2) {
		fade = uv.y; // Top to bottom
	} else {
		fade = 1.0 - uv.y; // Bottom to top
	}

	// Normalize fade based on cutoff and intensity.
	if (fade < fade_cutoff) {
		return 1.0; // Full blur
	}

	// Scale fade factor smoothly to 0 at the edge.
	fade = (fade - fade_cutoff) / (1.0 - fade_cutoff);
	return clamp(pow(1.0 - fade*2.0, fade_intensity), 0.0, 1.0);
}




void fragment() {
	vec2 uv = UV;

	// Gaussian kernel weights.
	float kernel[32] ;//= gaussian_32; // remove this varuble and enable the next line
	calculate_kernel(kernel, blur_radius, blur_strength);

	 vec4 final_color = vec4(0.0);

	// Horizontal blur pass.
	for (int i = -blur_radius; i <= blur_radius; i++) {
		final_color += texture(TEXTURE, uv + vec2(float(i),0.0), 0.0).rgba * kernel[abs(i)];
	}


	// Vertical blur pass.
	for (int i = -blur_radius; i <= blur_radius; i++) {
		final_color += texture(TEXTURE, uv + vec2(0.0, float(i))).rgba * kernel[abs(i)];
	}
	
	COLOR = final_color;
	COLOR.a = texture(TEXTURE, uv, 0.0).a;
}
*/
