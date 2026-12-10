- Kebab orders and ŁUBER rides now prefer streets you haven't driven yet, and an order card tells you when there's a "?" place to find near the door.

## Backlog
- fixed (Codex Sol review): the score counts only the metres driven on the first and last edges and the straight last leg to a door the lanes don't reach; a way that can't be walked back scores as unbuilt; a check proves a found notebook place takes its bonus away.
- found: jobs reads the notebook through the shared context (an explicit Notebook query would be cleaner); the pick costs ~13 ms per offer against ~9 ms unscored (once per offer, guarded under 25 ms).
