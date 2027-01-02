- Running clubs stride, cyclists pedal, and couriers, motorcyclists and Kukuryźnik riders have round wheels on every phone.

## Evidence

- The lite rider meshes share the detailed figures' pose builders, clothing colours and look codes.
- The worker prepares the initial set while the city loads.
- A fresh look at the day and night pictures found hair coming through the lite helmets and open, spiky sleeve ends; both are closed.
- Loading the game takes 721 MB at its peak (limit 800), the same as before this change.
- A second look found thin, half-sunk wheels: the tyres are bolder and the riders stand on the drawn road; `check_packs` now fails a rider who sinks into it.
- A read of what the new riders took away: motorbike lamps show from straight above again, and the courier's bag has its mark back (a wheel and three speed lines), now also towards the car behind. `check_packs` compares where the detailed and the light figures stand; it found the detailed fallen scooter 19 cm in the ground, now raised.
- The phones showed the two-tills scene 0.3 to 0.4 ms a frame dearer in script on the Galaxy A56. Its seven people now take 30 poses a second, like the crews of the works, and people and props that stand still are not sent to the renderer again: in 20 seconds at 60 frames the people went out 284 times instead of 1,200, the props once. The scene's own step fell from about 100 to 73 µs (cloud container).
- A third fresh look took the light runners' shirts for backpacks: a plain box, wider at the hem than the hips. The shirt now has six sides and falls straight over the shorts.
- `check_boar_rush` compiles again: #2398 used a constant of `car_spot.gd` that #2399 had removed. The helper takes any car body with a `half` once more.
