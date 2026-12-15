- Low graphics draw simpler trees and fewer street props. Low and Medium also simplify falling snow and snow patches.
- Auto keeps traffic and crowds lighter when it steps down. Flight and wide views can temporarily reduce detail further. Returning to the driving view restores its previous reductions.
- The sun now moves between clock updates. The Rising camera keeps the same shadow coverage as the car speeds up.
- The city stops drawing behind the map, quests, collection and garage. The garage preview keeps turning.

## Backlog
- fixed: Auto used simulation time to estimate frame rate and could add cars and walkers when it lowered quality
- fixed: the governor could wait through a full hold on a reflection or shadow cut that did nothing
- fixed: a held benchmark could influence the next launch, and a partial bucket of flight frames could reduce driving detail on landing
- fixed: dry streets could hide the cost of reflections on the river
- fixed: Low still submitted the hidden limbs of broadleaf trees
- found: the optional local minimap needs phone measurements of frame time, memory and hitches at refreshes before it can become the default

## Roadmap
- added: "Compare hard and Soft Low shadows on Medium and High with --gfx=pcf=off and --gfx=pcf=on before changing defaults"
- added: "Measure Low and Medium driving, winter, covered screens and the local minimap on Nothing and A56"

## Decisions
- ADR-0035
