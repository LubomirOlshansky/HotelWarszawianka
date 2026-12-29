- Kebab shops and other chain storefronts are visible again on Blocks graphics.
- Open kebab shops have small pavement carts with tall signs beside their pickup rings.

## Backlog

- fixed: the Blocks graphics level removed the shops' fronts while leaving the kebab pickup rings
- fixed: the driving camera could show a pickup ring while the shop front faced away or stood behind a wall

## Evidence

Blocks removed the shared storefront mesh as it loaded a sector. In the guided-start sector,
the saved mesh held 20,094 vertices before conversion and disappeared after it. The same
packed-scene check keeps the mesh with the fix. Blocks uses the city's unshaded lighting for
these fronts and keeps the lit signs at night.

Jobs draws the carts in one mesh per occupied sector. The chain-store check casts rays from
the carts and their signs along the driving camera's default diagonal through the prebuilt city's
buildings. The delivery check measures their footprint against the carriageways and tracks.
At Na Wynos, Kapusta i Syn and Złota Buła the visible pavement is farther along the street.
Each cart shares the starting view with its ring from a point on the approach road.
