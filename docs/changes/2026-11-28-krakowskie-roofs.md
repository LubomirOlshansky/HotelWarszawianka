- Krakowskie Przedmieście's tenements get the Old Town's roofs: bright orange-red tiles, white firewalls with their chimney stacks between the houses and rows of small dormers. Their painted fronts stay as they were.

## Backlog
- fixed: Krakowskie Przedmieście's tiled roofs kept the aerial photo's dull brown (the photo-front skin painted every roof one flat colour) and had no firewalls or dormers
- found: a street lookup in map_builder that reads `data["roads"]` finds nothing inside a sector batch or a runtime chunk (their `data` holds buildings only); the Krakowskie roofs use a constant centre line instead (KP_LINE)
- found: check_streaming's identity reports 1073 differing meshes/grids on main c00cbe4 and on e3c18fb alike (cloud xvfb + lavapipe, 2026-11-28); it predates the Old Town roofs and isn't in CI. Which meshes differ is not yet listed; blocks nothing

## Roadmap
- adds: "Old Town and Krakowskie: roofs and fronts true to the 3D Tiles views (roofs done for the Old and New Town and Krakowskie Przedmieście)"
