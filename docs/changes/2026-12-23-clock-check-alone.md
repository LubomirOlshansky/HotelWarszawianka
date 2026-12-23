## Backlog
- fixed: `chair3dclock` could fail on a slow CI machine because it measures real time beside two other steps (run 51350663591: 1.677 ms against 1.5 ms); it runs alone at the end of its job now

## Decisions
- ADR-0012

## Evidence
It passed in the eight other side-by-side runs read on 23 December. The limit and the check itself are unchanged.
