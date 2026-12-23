- A test race seen from behind the car: three laps past Hala Koszyki and round the Nobu Hotel, between barriers, against three rivals (settings, DEV page, KOSZYKI).

## Backlog
- fixed: in the High test view a tree between the camera and the car goes whole instead of being cut into a ring
- found: tree trunks near the middle of the screen are drawn half see-through in every view, because their material never gets the car's place (map_builder.gd `trunk_mat`)
- found: the Nobu Hotel's upper floors stand out over the pavement but are not solid, so a low camera can end up inside them
