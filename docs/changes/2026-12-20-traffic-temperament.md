- Warsaw's drivers now vary their pace, leave different amounts of room, and wait for different lengths of time before honking or going around something in their way.

## Backlog

- fixed: N03, a driver could carry waiting time from a cleared obstruction to a new one.

## Roadmap

- added: "Living street S5a1: driver temperament and one waiting clock per obstruction"

## Decisions

- ADR-0047

## Evidence

A headless single-lane 50 km/h fixture compared C1 with S5a1 using the real ambient spawn and
driving paths. It measured one free-flow observation after 20 seconds per ordinary car and counted
the time from green until the sixth car crossed the line in each queue. The overlap counts use
the visible cars' longitudinal bumper extents on that straight lane.

| Measurement | C1 | S5a1 |
| --- | ---: | ---: |
| Ordinary car desired-factor P90−P10, 1,200 cars | 0.187 | 0.283 |
| Free-flow speed ratio P90−P10, 1,200 cars | 0.187 | 0.283 (+51.1%) |
| Free-flow median speed ratio | 0.970 | 0.952 (−1.8%) |
| Queue discharge p50 / p90, 120 six-car queues | 13.33 / 13.83 s | 13.97 / 14.85 s (+4.8% / +7.3%) |
| Visible overlap pair-frames in those queues | 0 | 0 |

The street census includes stopped cars in its percentiles. The fixture isolates free flow and
queue discharge. In a separate interleaved Linux test with 24 fixed drivers, eight held, and
6,120 frames per mode, enabling the profile logic in the same build added 8.5 µs mean and
16 µs p95 to the traffic frame. The rendered city and iPhone 11 traffic timing still need verification.

### Runtime street census

The headless runtime sample covered both seeds on all three routes. C1 figures are from the
[original census](2026-12-20-traffic-seam-census.md). The ratios include every car speed sample
in each minute, including stops.

| Route | Seed | C1 minute 1 P10/P50/P90 | S5a1 minute 1 | C1 minute 2 P10/P50/P90 | S5a1 minute 2 |
| --- | ---: | --- | --- | --- | --- |
| Marszałkowska | 17 | 0.000/0.649/0.965 | 0.000/0.524/0.888 | 0.029/0.768/0.924 | 0.001/0.789/0.945 |
| Marszałkowska | 43 | 0.000/0.649/0.965 | 0.000/0.524/0.888 | 0.000/0.746/0.924 | 0.000/0.793/0.917 |
| Hoża | 17 | 0.689/0.852/0.922 | 0.577/0.905/1.003 | 0.000/0.597/0.903 | 0.077/0.607/0.864 |
| Hoża | 43 | 0.689/0.852/0.922 | 0.577/0.905/1.003 | 0.000/0.597/0.903 | 0.090/0.640/0.900 |
| Powiśle | 17 | 0.740/0.858/0.909 | 0.764/0.942/1.164 | 0.000/0.477/0.872 | 0.005/0.808/1.047 |
| Powiśle | 43 | 0.740/0.858/0.909 | 0.764/0.942/1.164 | 0.000/0.478/0.877 | 0.005/0.808/1.047 |

The sample recorded one lane change and one horn request with S5a1. Both were on Marszałkowska
in the second minute with seed 17. C1 recorded zero lane changes and two horn requests across
the twelve windows.
