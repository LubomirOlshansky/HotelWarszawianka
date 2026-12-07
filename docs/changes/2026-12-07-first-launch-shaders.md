- The very first launch after installing no longer freezes for many seconds on the loading screen: the city's graphics are now prepared while the loading bar moves.

## Backlog
- fixed: first launch on a fresh install froze one frame of 18.9 s on the iPhone 11 (every shader pipeline of the city built in the first drawn frame; the title's 8 s limit couldn't fire)
- found: the shader baker refuses 31 shaders on the iPhone 11 (argument buffers); worth one test on an A14+ iPhone

## Decisions
- ADR-0026
