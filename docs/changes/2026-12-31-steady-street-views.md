- Behind the car the picture no longer jumps: it eases closer before a wall and glides down under a low bridge.
- From the driver's seat a crash still turns the view, but no longer in one frame, and kerbs and tram islands don't kick it up.
- Switching between behind and inside flies in through the rear window.
- Trees beside and ahead of the car step out of the picture whole.
- Inside at night the dials are the brightest thing in the car and the road is easy to see, in all ten cars.
- The TT and the Mruczelago show more to the left, and every interior is closed at the roof and the door.

## Backlog
- fixed: Behind, the lens jumped 3.4 m when a wall came behind the car, and dropped with no easing under low decks
- fixed: Inside, the first head-on hit turned the view 21 degrees in one frame, and a tram island lifted it 20 cm
- fixed: cabin trim outshone the road at night, because the street lamps lit the cabin as if it stood in the road
- fixed: the car's body or the roof of its cabin showed for 2-3 frames in the flight in and out
- fixed: a tree near the lens stood as a dot screen while the car waited beside it
- fixed: `boot-run` went over its limit (TD-22) as three files of today joined the threaded load: the garage cards' picture and the windscreen shader load where they are drawn
- found: Behind, backed right up to a wall, the lens sits over the roof and the car fills the lower half of the picture; raising the lens there would show it
- found: Behind, the metro entrance canopy near x -1005, z -161 hides the car for a few seconds

## Evidence
Same input, old code against new, collisions Medium. The car drives exactly the same path at 30, 60 and 120 Hz:

| Largest value at 60 Hz | before | after |
|---|---|---|
| Behind, wall comes behind: lens speed to the car | 190 m/s | 15 m/s |
| Behind, low deck: first drop in one frame | 274 mm | 109 mm at mid-glide, 4 mm at its start |
| Inside, head-on hit: turn in one frame | 21.1 degrees | 4.1 degrees |
| Inside, tram island: lift in one frame | 198 mm | 21 mm |
| Inside, zoom after a hit | 182 degrees/s | 18 degrees/s |
