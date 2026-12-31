// Which trees the lens behind the car (eye_view.gd `clear_trees`) takes out of its picture: the crowns of
// the near row fill a third of it and hide the street beside the road, and one the road bends behind hides
// the way itself. A tree goes whole, crown and trunk by the one rule here, so the test is only where it
// stands on the ground, never its height or the size of the part that asks. It shrinks into its foot over
// a metre of the drive: a dot screen stayed for as long as the car stood still beside it.

// The near row (m): how far to the side it is cleared at the lens, and how much more for each metre ahead,
// because the same crown covers less of the picture there. It ends beside the car.
const float LENS_SIDE = 3.2;
const float LENS_SPREAD = 0.28;
const vec2 LENS_ROW = vec2(-2.5, 1.5);
// The way ahead: a crown's half width across the line of sight, running out this far before the car.
const float LENS_WAY = 2.6;
const float LENS_AHEAD = 24.0;
const float LENS_SHRINK = 0.7;

// 1 a whole tree .. 0 gone. `foot`, `car`: the tree and the car in the camera's own space; `up` the world's up there.
float lens_keep(vec3 foot, vec3 car, vec3 up) {
	vec3 ahead = normalize(vec3(0.0, 0.0, -1.0) + up * up.z);
	float far = dot(foot, ahead);
	float car_far = dot(car, ahead);
	float row = (LENS_SIDE + LENS_SPREAD * max(far, 0.0)) * (1.0 - smoothstep(car_far + LENS_ROW.x, car_far + LENS_ROW.y, far));
	float way = LENS_WAY * clamp(1.0 - far / (car_far + LENS_AHEAD), 0.0, 1.0);
	float side = max(row, way);
	return side <= 0.0 ? 1.0 : smoothstep(0.0, LENS_SHRINK, abs(foot.x) - side);
}
