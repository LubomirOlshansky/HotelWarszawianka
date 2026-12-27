## Backlog
- fixed: `chair3dclock` could fail on a slow CI machine because it measures real time beside two other steps (run 51350663591: 1.677 ms against 1.5 ms); it runs alone at the end of its job now
- fixed: `delivery` the same way (run 51375681617; its order pick has a 25 ms limit and took 9 to 18 ms beside other steps)

## Decisions
- ADR-0012

## Evidence
`chair3dclock` passed in the eight other side-by-side runs read on 23 December and in the first run where it was alone. `delivery` passes alone on the same
commit that failed. The limits and the checks are unchanged. The other quick steps with a real-time limit have at least three times their measured value.
