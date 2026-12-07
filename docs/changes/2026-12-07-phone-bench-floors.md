## Backlog
- found: the iPhone 11's "48 to 35 fps" slide of 20 Nov-6 Dec was mostly heat in single runs; alternating repeats show a real 3-5 fps from about 17 % more triangles, no single culprit (the lit panes #1397 are cleared)
- found: the opening flyover runs about 46 fps on the iPhone 11 at Auto (1 % low 21), against 60 while driving; the first-ever run opened with a 2 s freeze
- found: Samsung A56 43 fps at Auto (High), GPU-bound 20.5 ms; Nothing Phone 1 26 fps at Low (bench 6 Dec); the plan is docs/design/phone-perf-plan.md
- added: bench floors for the iPhone 16 Pro Max, Samsung A56 and Nothing Phone; check_phone_bench reads Android logcat captures and `--expect=all` fails a phone left out of the weekly run

## Roadmap
- added: "Every phone steady at Auto: Nothing Phone class a steady 30, A56 without stutter (docs/design/phone-perf-plan.md)"

## Decisions
- ADR-0015
