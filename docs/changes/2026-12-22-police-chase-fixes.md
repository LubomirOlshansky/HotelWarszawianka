- In a police chase, the roadblock the megaphone warns you about now really turns up, and it is announced once it stands.

## Backlog
- fixed: koguty 2 and 3 tried their blocker or roadblock once; with no room at that spot the level gave nothing, while the megaphone still announced it (`police.gd` `_owe_barrier`, guard `check_police` "owed barrier")
- fixed: `chase_end` counted a speed-trap stop as a chase; it now carries the level (0 for a plain stop), the length and the cause
