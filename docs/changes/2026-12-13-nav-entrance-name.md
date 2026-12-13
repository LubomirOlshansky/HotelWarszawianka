- Close to a turn, the street's name now appears right at the entrance you turn into.

## Backlog

- fixed: the turn warning gave a direction and distance without identifying the street opening
- found: the car's lane snap can select the road below it when two roads share the same alignment on different levels
- fixed: the navigation colours are UiKit tokens (NAV_AMBER, NAV_OUTLINE, NAV_WHITE), so check_ui_kit passes

## Roadmap

- added: "Navigation: identify the chosen street entrance from the driver's view"

## Decisions

- none: the shared route owns the lane-height entrance, the main camera supplies its HUD projection, and the existing HUD draws the name and tip
