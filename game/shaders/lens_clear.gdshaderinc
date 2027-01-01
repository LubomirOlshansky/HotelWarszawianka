// Which trees the lens behind the car (eye_view.gd `clear_trees`) takes out of its picture: only one that
// stands between the lens and the car, or so near that line that its crown hangs across the road ahead. The
// trees beside the road stay and pass by: a wider rule, which also kept the pavement beside the car open, made
// one sink into the ground or grow back in full view 43 times a minute on ordinary streets (F, 2027-01-01).
// A tree goes whole, crown and trunk by the one rule here, so the test is only where it stands on the ground,
// never its height or the size of the part that asks. It fades where it stands and never changes its size.

// How far to the side of the line of sight a tree is cleared (m): at the lens and by the car. The trees of a
// narrow street stand just outside it. It closes a little beyond the car (a share of the way to it).
const float LENS_SIDE = 3.0;
const float LENS_SIDE_CAR = 2.6;
const float LENS_END = 1.2;
// The fade's width (m) beside that, and how fast the cleared strip closes behind its end (m for each metre).
const float LENS_FADE = 0.4;
const float LENS_CLOSE = 1.5;

// 1 a whole tree .. 0 gone. `foot`, `car`: the tree and the car in the camera's own space; `up` the world's up there.
float lens_keep(vec3 foot, vec3 car, vec3 up) {
	vec3 ahead = normalize(vec3(0.0, 0.0, -1.0) + up * up.z);
	float far = dot(foot, ahead);
	float car_far = max(dot(car, ahead), 0.1);
	float side = mix(LENS_SIDE, LENS_SIDE_CAR, clamp(far / car_far, 0.0, 1.0))
			- max(far - car_far * LENS_END, 0.0) * LENS_CLOSE;
	return smoothstep(0.0, LENS_FADE, abs(foot.x) - side);
}
