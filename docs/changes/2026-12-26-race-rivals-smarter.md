- The rivals in the closed street races drive like racers now: they keep one steady pace that suits you instead of waiting on empty straights, you see their brake lights and indicators, they lean in the bends and dive on the brakes, a touch no longer stops them dead, and when you run into one it blinks its lights and keeps going.

## Backlog
- fixed: a rival's brake lights, indicators and headlight flash were never seen in any race: the post-process quad painted over them
- fixed: a closed race's rivals slowed to half their pace on an empty straight when they were ahead, and drove up to 1.6 times faster than their cars behind a quick player
- fixed: two rivals that brushed each other stopped dead on a free road
- fixed: a rival the player touched let go of the gas for up to 2.5 s, again with every push: at the start of a race both cars crawled
- fixed: a rival on its way past a standing car stopped dead at its corner
- fixed: on the Palace loop a rival and a town car it had run into could wait for each other for good, with the field piled up behind
- fixed: a rival could turn on the spot where the lane map has a kink
- found: the Palace loop at 880 m (Marszałkowska, x -996, z 60) starts with a 2 m sideways jog in the lane map; every car there, the player's line too, slows to about 30 km/h
- found: in the first race downtown an average driver loses Halina out of sight for the last 45 s, about 100 m ahead; her driving itself is smooth
- found: on the Palace loop (DEV page only) the rivals queue in the town's traffic behind lorries, once for 16 s at -874, 423; race craft doesn't go round town cars
- found: a radar-gun message from the police comes in the middle of the Palace loop's race
- found: in the view from above, the cars vanish behind the cut-away house at Koszyki's first corner
- found: from above, the turn sign's pill sits right on the car ahead in a closed race
- found: when the player stops dead at the Poznańska crossing in front of the field, the rivals queue for about 4 s before they go round
- found: idea from the code review: a split time against the player's last clean lap when Halina is out of sight in the first race downtown
