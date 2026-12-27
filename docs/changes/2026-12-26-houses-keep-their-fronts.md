- Houses around Topiel, Dobra, Tamka and Nowy Świat have their own colours, balconies and shop fronts again.

## Backlog
- fixed: in the prebuilt city the houses near Dobra, Tamka, Topiel and Nowy Świat lost their own colours, balconies and fronts: `build_sector` emptied the streets' lines but not the flag that said they were read, so every sector after a builder's first found no such street; one cache holds both now
- fixed: `check_sector_order.gd` could not see a fault that the first sector causes for all the others (both orders agreed on it); it now also compares with a builder put back to its clean state before each sector
