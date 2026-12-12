- Snowy roads drive like snow: the back steps out when you lift off or brake in a corner and catches itself in about a second, braking takes longer, the wheels spin from a stop, and your tyres leave a trail. The town's cars drive slower, sometimes slide wide in a corner near you, and fender benders turn up more often. Races and other timed runs stay on a dry road so they are fair; jobs keep the snow. For now a tester switches it on in DEV ("Śnieg na drodze"); the snowy look will switch it on by itself.

## Backlog
- found: the snow look (shader global `snow_cover`, reel branch) must set weather.gd `snow` when it lands; lane ruts in the road shader belong to that work
- found (Codex review 2026-12-11, left for later): job time pars on snow (slower traffic, longer stops) may need a snow allowance; police pursuit on snow (a fixed ~10 % slower chase, no random fishtails); GROUNDED keeps its dry steering authority while its snow lateral budget shrinks (cap its steady yaw to that budget if it feels too loose on the phone); measured lift-off traces in check_steering for both steering schemes

## Roadmap
- added: "Snow weather: the look, snowfall like the showers, and driving on snow (grip, tail swing, trail, traffic)"
