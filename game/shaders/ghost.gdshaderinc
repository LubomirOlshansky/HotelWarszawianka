// The occlusion ghost (loop 1), shared by building.gdshader (which drops the ghosted
// fragments), ground.gdshader (which lifts the buildings' baked shade and shadow where a
// ghosted footprint shows through) and post.gdshader (no outlines on the ghost's pixels).
// main.gd sets the same values on all three materials every frame.
//
// The region: an ellipse round the vehicle on screen (wider than tall, lifted a little,
// its upper half stretched up a little), a clean core and a dithered
// rim (narrower since the look loop). Only what stands on the camera's side of the vehicle
// (more than a metre nearer, measured along the ground) is ghosted; the rest of the city
// stays whole.

// The vehicle's ground point (x, z) and the camera's horizontal forward (x, z).
uniform vec4 occluder = vec4(0.0, 0.0, 0.0, -1.0);
// The vehicle in view space (the camera's frame; orthographic, so x, y are screen metres).
uniform vec3 car_view = vec3(0.0, 0.0, -100000.0);
// The ellipse's height in view metres (0: off) and how far its middle sits above the vehicle.
uniform float occlusion_radius = 0.0;
uniform float occlusion_lift = 0.2;
// How far the region reaches up above its middle, in ellipse heights (1: a plain ellipse):
// a little taller than wide, so a tower right in front is ghosted a little way up and its
// top fades out over the dithered rim, while the skyline above stays whole.
uniform float occlusion_up = 1.35;
// The forward peek (F 2026-12-07; follow_camera.gd PEEK_*): the point ahead on the car's travel the
// window reaches to, its view-space x, y and its map x, z. The region is the ellipse swept from the
// car to it (a capsule on screen), so the street the car drives into shows through the block in
// front; equal to the car's own (car_view.xy, occluder.xy) there is no peek.
uniform vec4 peek_view = vec4(0.0, 0.0, 0.0, 0.0);

// Where along the car -> peek segment the fragment sits on screen (0 the car, 1 the peek point).
float ghost_along(vec2 view_xy) {
	vec2 seg = peek_view.xy - car_view.xy;
	float len2 = dot(seg, seg);
	return len2 > 0.01 ? clamp(dot(view_xy - car_view.xy, seg) / len2, 0.0, 1.0) : 0.0;
}

// The ellipse on screen alone (no matter which side of the vehicle): 1 in the core, 0
// outside, soft over the rim. The look loop (2026-10-28) tightened the rim from 0.55-1.0
// of the radius to 0.65-0.9 (the same middle, 0.775); G5 (2026-11-01) to 0.74-0.84 and the depth
// ramp from 1-4 m to 1-2 m: the wide halftone bands strobed as the car moved (the Bayer
// pattern is fixed on screen, the band slides over the wall), so the dither is now a thin seam: the wide soft dither speckled roofs
// that don't hide the car.
float ghost_region(vec2 view_xy) {
	if (occlusion_radius <= 0.0) {
		return 0.0;
	}
	vec2 mid = mix(car_view.xy, peek_view.xy, ghost_along(view_xy));
	vec2 dv = (view_xy - mid) / occlusion_radius - vec2(0.0, occlusion_lift);
	dv.x *= 0.78;
	float r = length(vec2(dv.x, dv.y > 0.0 ? dv.y / occlusion_up : dv.y));
	return 1.0 - smoothstep(0.74, 0.84, r);
}

// 0 outside the ghost, 1 in its core, soft in between (the dithered rim). `view_xy` is the
// fragment's view-space x, y; `world_xz` its map position.
float ghost_fade(vec2 view_xy, vec2 world_xz) {
	if (occlusion_radius <= 0.0) {
		return 0.0;
	}
	// nearer the camera than the car, or than the point of the peek it covers on screen
	vec2 ref = mix(occluder.xy, peek_view.zw, ghost_along(view_xy));
	float side = dot(world_xz - ref, occluder.zw);
	if (side > -1.0) {
		return 0.0;
	}
	return ghost_region(view_xy) * smoothstep(1.0, 2.0, -side);
}

// Clear the back of a block wall and the upright faces close to the car, including shop trim.
bool block_wall_ghost(vec2 view_xy, vec2 world_xz, float up, bool back, float dither) {
	vec2 delta = world_xz - occluder.xy;
	return (back || (up < 0.5 && dot(delta, delta) < 6.25)) && ghost_region(view_xy) > dither;
}
