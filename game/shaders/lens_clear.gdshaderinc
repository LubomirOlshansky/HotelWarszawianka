// Which trees the lens behind the car (eye_view.gd `clear_trees`) takes out of its picture: only one that
// stands between the lens and the car, or so near that line that its crown hangs across the road ahead. The
// trees beside the road stay and pass by: a wider rule, which also kept the pavement beside the car open, made
// one sink into the ground or grow back in full view 43 times a minute on ordinary streets (F, 2027-01-01).
// A tree goes whole, crown and trunk by the one rule here, so the test is only where it stands on the ground,
// never its height or the size of the part that asks. It fades where it stands and never changes its size.

// How far to the side of the line of sight a tree is cleared (m): at the lens and by the car. The trees of a
// narrow street stand just outside it. It closes a little beyond the car (a share of the way to it), by so
// many metres of way for each metre to the side.
const float LENS_SIDE = 3.2;
const float LENS_SIDE_CAR = 2.6;
const float LENS_END = 1.2;
const float LENS_CLOSE = 0.67;
// The fade's length (m) along the way, never to the side: the drive carries a tree past at the same side
// distance, so one on the edge of a sideways fade hung half see-through before the car for a second.
const float LENS_FADE = 3.0;

// 1 a whole tree .. 0 gone, all in the camera's own space: `at` a part's origin, `axis` its up (the leaning
// trunk's line), `car`, and the world's `up`. Crown and trunk have their origins at two heights of one leaning
// line, so each is followed down that line to the car's height: the trunk went before its crown without it.
float lens_keep(vec3 at, vec3 axis, vec3 car, vec3 up) {
	axis = normalize(axis);
	vec3 foot = at - axis * dot(at - car, up) / max(dot(axis, up), 0.5);
	vec3 ahead = normalize(vec3(0.0, 0.0, -1.0) + up * up.z);
	float way = max(dot(car, ahead), 0.1) * LENS_END;
	float side = abs(foot.x);
	// How far before the lens this tree starts to be in the way: behind the lens (never) outside LENS_SIDE.
	float gone = side <= LENS_SIDE_CAR ? way + (LENS_SIDE_CAR - side) * LENS_CLOSE
			: way * (LENS_SIDE - side) / (LENS_SIDE - LENS_SIDE_CAR);
	return smoothstep(0.0, LENS_FADE, dot(foot, ahead) - gone);
}
