## Backlog
- added: road works can take one lane of a street for a while (`lane_graph.gd` `close_lane`, `reopen_lane`, `works_fit`); cars and buses signal and merge past them, targets, the drawn route, parked cars and rivals keep out. Nothing closes a lane yet: the random works do in their own pull request

## Evidence

`check_lane_works.gd`: 225 streets have room for passing works. On four of them ten cars pass closed works, and works that appear in front of a queue or a long bus hold nobody up for good.
