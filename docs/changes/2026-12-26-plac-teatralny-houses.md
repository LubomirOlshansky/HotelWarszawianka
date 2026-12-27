- Plac Teatralny and Plac Piłsudskiego look like the real squares: Teatr Wielki is rebuilt on all four sides with the quadriga over its portico and stepped roofs round a flat dome, and the Metropolitan has its tall round crown and vertical fins.
- The houses round them are new too: the long arcade on Moliera, Trębacka 4, the yards of Kozia, the city offices on Wierzbowa, the National Theatre with its open corner portico, the brick and ashlar houses at Fredry 6 and 8, and the blocks of flats and the school on Niecała.
- Across the square Pałac Jabłonowskich has its glass-roofed courtyard and its clock tower in the right place, and the Tomb of the Unknown Soldier is lit at night. Behind stand the three tower blocks with rows of balconies and the white corner house on Senatorska, lit from below at night.
- Plac Teatralny has life: three long buses waiting in line on the loop, café tables, people on the opera's terrace and the yards behind the houses.

## Backlog
- fixed: the facade kit drew arcade and fluted columns twice (`kit_column` went on to the plain column); Teatr Wielki lost 4,600 hidden triangles
- fixed: Pałac Jabłonowskich's clock tower stood 11 m too far east, on the pavilion instead of beside it
- fixed: Teatr Wielki's entrance portico faced Focha and the rest of the opera was a recoloured survey mesh
- found: `kit_front(a, b)` takes a front's ends in one order only; the other order puts the windows on the inside of the wall and check_mesh_quality does not see it
- found: a new site's turntable and close-ups come out empty until its box is in tools/bake_sectors.py and the sectors are split again; nothing says so
- found: the garage ramp on Moliera beside the Metropolitan is half sunk (grey stub and loose dark strips on the paving): service roads 186 and 2649 run beside the trench in the terrain, not in it; needs a map change
- found: a square patch of lawn lies on the car park of Plac Teatralny, a strip of asphalt runs beside Pałac Jabłonowskich where the real place has grass, and Saxon Garden's trees hide part of the fountain; all three are map data
- found: a place script that preloads street_parts.gd costs 24 MB at launch; it is loaded while the place is built instead
