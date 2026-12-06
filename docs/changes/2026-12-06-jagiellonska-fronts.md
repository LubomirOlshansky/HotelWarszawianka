- Twelve houses along Jagiellońska in Praga now have their own fronts from street photos: the worn grey and bare-brick tenements with their iron balconies and shop floors, and the white modern blocks between them.

## Backlog
- fixed: the plain map house was still drawn inside a street-front house whose outline is concave (its centre falls in the court): z-fight speckle on Jagiellońska 1757 and on Dobra 1345, 2351, 9819. Root cause: the map tests one point per building; fronts.gd now covers that point, check_fronts.gd COVER fails it (with a selftest)
- fixed: parked question "Street View for the street-fronts photos": F answered yes (2026-12-06)
- found: four Jagiellońska buildings are blocks with towers in LoD2 (centrum 913, 919, 12644, 13926): they need cuts from the 3D view before a front (model queue)
