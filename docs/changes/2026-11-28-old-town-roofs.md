- The Old Town and the New Town look like they do from a drone: bright orange-red tiled roofs, a white firewall with its chimney stack between every two houses, and rows of small white-framed dormers.

## Backlog
- fixed: Old Town roofs read as dull salmon (the tile colour was half the aerial photo's pale pink)
- fixed: every Old Town dormer, chimney and stepped gable was wound inside out and lit from inside, so they read as dark slate-blue holes whatever their colour
- fixed: steep LoD2 mansard faces in the historic districts took the house's wall colour (a blue or lilac "roof")
- found: roof_dress.gd `_tri2` winds the same way (right-hand rule, but Godot's front faces are clockwise), so the city-wide chimneys, parapets and roof rooms may be lit from inside too; check before changing (it changes the look map-wide)
- found: one light-blue pitched LoD2 face west of the Rynek still takes the wall colour; its UV2.y is not -1
- found: Krakowskie Przedmieście roofs (not in the historic circles) keep the photo colour; next PR of the Old Town roofs lane

## Roadmap
- adds: "Old Town and Krakowskie: roofs and fronts true to the 3D Tiles views (roofs done for the Old and New Town)"
