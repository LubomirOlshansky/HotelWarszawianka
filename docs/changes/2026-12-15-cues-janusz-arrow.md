- Driving tips use the new ticket style. You can skip them from the tip itself.
- Janusz offers a race beside the road view. Keep driving and the offer expires on its own.
- Your first flight points you to the helicopter rescue in QUESTS. Mixtapes are still there to collect.
- The navigation arrow and delivery card show the same distance. The route can recover when you miss a turn.

## Backlog
- note: the ten-minute career gate for dispatch calls that this PR once carried is dropped: main's HELI-after-chapter-one gate (opening_settled, auto_admitted) covers it.

- fixed: PT-88, route distance could differ from the status card or carry over to the next objective
- fixed: changing objectives could leave an old activity route on the minimap and arrow
- fixed: the guide could keep the old travel direction after reversing or being towed
- fixed: the optional race interrupted play and opened a retry card if the rival could not stage

## Roadmap

- added: Verify the onboarding tickets and navigation handoff on the phone at standard and large text sizes.

## Decisions

- none: the coach and Janusz use the HUD's existing layout and card controls, and the route still owns the measured distance.
