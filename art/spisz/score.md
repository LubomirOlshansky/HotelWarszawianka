# ŚPISZ? / MY NIE
**Astra 6.3 · performance score · Around Warsaw**

A person types one syllable. A whole building has to say **MY** before it can say **NIE**. Let the viewer discover on the second circuit that the person was already the punctuation.

Five bars of 4/4 at 120 BPM. One beat = 15 pictures = 24,000 stereo sample frames. Picture f starts at sample 1600f. All picture ranges include both ends. Fractional frames in the music retain exact sample time. Picture changes on fractional beats take the next integer frame. No edits, travelling camera, overlays or credits in the loop.

## Seating and light

Take the permitted block swap. A is the left block, Świętokrzyska **32**, 34 bays. B is the right block, **30**, 30 bays. Read (x,r) from (0,0) at the top left of each long front in the shot. The six type rows run from the highest residential floor down to the second lowest. Physical row 6 is a separate register below them. Ground-floor shops stay dark. F is A(27,5), N is A(26,4). F always wins over every other instruction, even during a blackout.

| Instrument | Light at full level | Rule |
|---|---|---|
| F, the first room | #FFB461 | Tungsten. Only room allowed a little light on its own sill. |
| A, including N | #FFE0AD | N alone uses #FFF0D5 through f194. |
| B | #FFE8C5 | A larger, paler room. |
| H, Novotel | #FFF5E5 | #FFD69F only on f225–254. Count i=0…26 from the bottom of the playing range. |
| M, Museum of Modern Art | #F0F2EF | Two voices, lower lobby and fins / upper white body. |
| L, Świętokrzyska | #FFC27B | Nine pairs of lamps, j=0…8 left to right. Each pair shares one envelope. |
| P, Palace of Culture | #FFEAC5, nominal stone highlight | Native mode 0 white-gold, flood gain **0.74 for all 300 frames**. Hands still at 03:00. |

All light numbers are percent of the instrument's calibrated linear emission. Zero leaves the architecture in ambient light. Each cell in the table gives the attack and its development. The curves below resolve every intermediate picture. [score.py](score.py) is the executable edition and emits all 300 frames. No random fills.

## The twenty beats

| f | F | A excluding F | B | H | M low/high | L | P | Music at the same time |
|---|---:|---|---|---|---|---|---:|---|
| 0–14 | 92→84 | Empty | Six floors open at 100→81 | All 100, ebb | 100/100, ebb | 100→62 | 74 | One hard knock. D2 under A3 D4 E4 A4, felt D5 and glass A5. **8** glass E6. |
| 15–29 | 83→68 | Empty | Roof row goes, then bottom | All to 76 | To 76/66 | Inward | 74 | Second knock, A2 and A4. **22.5** E4. |
| 30–44 | 67→51 | Empty | Middle rows shed rooms | Drain from top | Falling | Falling | 74 | F2, C4 A3, felt F4. A moving noise band descends for one second. |
| 45–59 | 50→35 | Empty | Last scraps of r3 die | Last 12 go | Both out by 59 | To 10 | 74 | D4, **49** D3 A3 bowed so lightly they outlive the bass. |
| 60–74 | 35 | Empty | Empty | Out | 0/0 | 10 | 74 | Hold the fifth. No attack for half a second. |
| 75–89 | 100→86 | Empty | Empty | Out | 0/0 | 10 | 74 | Felt A5 alone. Leave the floor under it empty. |
| 90–104 | 86 | N 88→63 | Empty | Out | 0/0 | 10 | 74 | Glass F5 through the wall. |
| 105–119 | 86 | Four households at 105,107,109,111 | Empty | Out | 0/0 | j2 to 40 | 74 | Muffled knock, D5. **111** A3. |
| 120–134 | 86 | Eight rooms run left along r4 | Empty | Out | 0/0 | Add j1,j3 at 32 | 74 | F5, short metal tick. **127.5** D4. |
| 135–149 | 86 | Uneven joins on three floors | Empty | i0 54→30 | 0/0 | Hold | 74 | Soft knock, D2, F3 A3, felt A5. **142.5** glass F4. |
| 150–164 | 87→94 | Bridge r3 to right edge | Catch at 158 | i0 30 | 28/0, lower rises | Hold | 74 | Knock, B♭1 under F3 D4 A4, D5 D6. **157.5** A4 reaches B. |
| 165–179 | 94 | Broad sweep left to right | Hold seven | i0 30 | To 39/0 | Chase | 74 | Regular knocks begin. D2 with A3 F4 E4. Four fast keys rising. |
| 180–194 | 94 | Recede to 44% | Out, turn at 187, back | Climb | Both rise | Chase behind | 74 | B♭1 with F3 A3 D4. Keys reverse, metal opens, breath rises. |
| 195–209 | 94 | Clear | Clear | Finish climb, fall to 28 | 65/41→42/24 | 36 | 74 | A1 under E3 G4 A4, last knock of three. Cut direct sound across **206**, reflections alone **207–209**. |
| 210–224 | 100 | **ŚPISZ?** 88 | Empty | Six at 14 | 14/6 | 14 | 74 | Soft knock. Suspended D2 D3 A3 E4 G4, felt D4 G5 A5. The A5 is the first room again. |
| 225–239 | 100 | Hold | **MY NIE** 92 | Twelve warm at 48 | 26/14 | 22 | 74 | Knock. D1, A3 D4 B3 E4 F4, D5 A5, glass F5. G falls to F. **232.5** B4. |
| 240–254 | 100 | Hold, margin at 26 | Hold, margins at 21 | Warm staircase | 26/14 | 22 | 74 | Knock. G1 B3 F4 D5, **247.5** A1 C♯4 G4 E5. Four metal ticks and intake. |
| 255–269 | 100 | Six descending floors | Same | White crest descends | 82/74→48/28 | 86→43 | 74 | Only tutti. Knock, D1, D3 A3 F4 B3 E4 A4, both A5 and F5. Six keys against four ticks. |
| 270–284 | 99→80 | Fold into F | Fold toward A | Drain two at a time | To 0/0 | To 10 | 74 | Bass stops exactly. No kick. One A4 with long reflections. |
| 285–299 | 80→92 | Empty | Six low embers | Bottom eight gather | To 24/11 | To 28 | 74 | The first felt A5 backwards and an intake. No added downbeat until 0. |

## The type is the building

One character here is one physical pane position. A period is dark. A hash is lit. The top line is the accent row. Keep the acute as one high, right-shifted light, diagonal to the S. Leave the air under the hook. A's bottom hash at x27 was lit all along. No interpolation of type.

```text
A    0000000000111111111122222222223333
     0123456789012345678901234567890123
r0   ....#.............................
r1   ..##..###..###..###.#####.###.....
r2   .#....#..#..#..#.......#.....#....
r3   ..##..###...#...##....#....##.....
r4   ....#.#.....#.....#..#............
r5   .###..#....###.###..#####..#......

B    000000000011111111112222222222
     012345678901234567890123456789
r0   ..............................
r1   .#...#.#...#...#...#.###.####.
r2   .##.##..#.#....##..#..#..#....
r3   .#.#.#...#.....#.#.#..#..###..
r4   .#...#...#.....#..##..#..#....
r5   .#...#...#.....#...#.###.####.
```

A starts Ś/P/I/S/Z/? at x=1/6/11/15/20/26. B starts M/Y/N/I/E at 1/7/15/21/25. The three empty bays between Y and N make the word space. At 210 there are 59 lit panes including F. At 225 another 55. During 240–254 only, A r6 adds x31,32,33 at 240,245,250, each at 26. B r6 adds x0 at 240 and x29 at 248, both at 21. Hold each addition. All other r6 values are zero.

## Exact picture arithmetic

Use f modulo 300. C(t) clamps to [0,1], T(t)=C(1−|t|), U(a,b)=C((f−a)/(b−a)). A sequence of **frame/level** pairs means straight segments with held ends. Evaluate in floating point, then round once with floor(value+0.5). All unspecified rooms are off. Take the greater level on overlapping entrances, then apply F last.

**F** follows 0/92 14/84 59/35 74/35 75/100 89/86 149/86 164/94 209/94 210/100 269/100 284/80 285/80 297/92 299/92. Sill spill follows F at 6% of its emission, within the same bay.

**A and B, rows 0–5**

- **0–59.** B has envelope 0/100 14/81 45/49 59/0. Multiply each cell by 1−U(d,d+5). For r=0…5 take d=[15,30,39,45,35,21] indexed by r, plus (7x+3r) mod 5, using mod 10 on r3.
- **60–149.** From 90 N follows 90/88 101/63. At 105,107,109,111 add (28,5), (26,5), (27,3), (25,4) at 61. At 120+2k add (24−k,4) at 54 for k=0…7. For x17…30 on r2,3,5 where (x+3r) mod 5 < 2, add 48 at 135+((7x+3r) mod 15). Keep all these through the sweep.
- **150–194.** On A r3 add x28…33 at 66, one per frame from 150. On B r3 add x0…6 at 62, one per frame from 158. At 165 introduce A's sweep, 78 T((x−33 U(165,179))/9). Multiply the resulting A by 1−0.56 U(179,194). From 180 B's seven cells settle to 27, overlaid by 82 T((x−29(1−|f−187|/7))/9) on all six rows.
- **195–209.** Multiply each level at 194 by 1−U(194,s). On future letter cells s=198. Else s=204+((x+r) mod 4). F is alone again by 207.
- **210–254.** Use the grids and levels above. Both words occupy the same unbroken second from 225 through 254.
- **255–269.** Replace the type in one frame. Set u=(f−255)/14, y=min(5,0.4(f−255)). On both blocks use (1−0.57u) × (21+67 T((r−y)/1.55)). Six crests 2.5 frames apart.
- **270–284.** Let X=x on A and x+39 on B. Multiply each 269 level by C(7(1−(|X−27|+2(5−r))/51−(f−270)/14)). The last lit neighbours are on the same floor as F.
- **285–299.** Only B r5 x0…5 returns, each at 32 U(285+2x,289+2x). At 299 the whole of A is identical to 0. The other instruments make a deliberate attack across the join. Never dissolve or duplicate the endpoint.

**Hotel** uses bottom-up index i=0…26. At 0–59 use 0/100 29/76 59/0 times C(27−i−(f−30)). Rest until 135. At 135–179 only i0 follows 135/54 149/30. At 180–209 use 180/39 195/64 209/28 times C(1+1.5(f−180)−i). The six and twelve in the table count from i0. At 240,244,248,252 take the bottom 15,19,23,27 respectively at 56. At 255–269 use (1−0.36u) × (56+37 T((i−26(1−u))/7)) with u as above. At 270–284 multiply the 269 value by C(27−i−2(f−270)). At 285–299 use 25 U(286+i,299) on i0…7 only.

**Museum** lower follows 0/100 29/76 59/0 149/0 150/28 179/39 195/65 209/42 210/14 224/14 225/26 254/26 255/82 269/48 284/0 285/0 299/24. Upper follows 0/100 29/66 55/0 179/0 195/41 209/24 210/6 224/6 225/14 254/14 255/74 269/28 282/0 291/0 299/11.

**Lamps** share 0/100 14/62 29/36 59/10 164/10 179/26 195/36 209/36 210/14 224/14 225/22 254/22 255/86 269/43 284/10 285/10 299/28. Add 31 T((f−17−3 min(j,8−j))/3) on 15–32. Add 30 on j2 at 105–164, 22 on j1 and j3 at 120–164. At 165–194 add 41 T((f−166−3j)/5).

## The street as an instrument

Two strings beat against one another under a felt hammer. The answering glass has upper modes at 2.712 and 4.091 times its pitch. Both touch the same 184 Hz sill. Each wall sends back a quiet reflection delayed by its length divided by 343 m/s. This is an imagined acoustic. The two lengths come from the map.

At 165+3.75k, k=0…10, alternate felt and glass on **D4 F4 A4 D5 | D5 A4 F4 D4 | E4 A4 E5**. Hinge strikes on k=1,3,5,7,8,9, the one at 8 open. At 240 and 255 place ticks at +0,3.75,7.5,11.25, opening the third tick of 255. At 255+2.5k, k=0…5, play **D6 A5 F5 D5 A4 D4**, alternating glass and felt. That brief disagreement between six floors and four ticks should feel like many people doing one thing.

### Meter notes

Half-second K-weighted stereo mean-square levels, ungated, from the delivered float WAV. Percentages are the square root of energy relative to the strongest beat. They describe the shape of the music independently of master gain.

| Beat starts | 0 | 15 | 30 | 45 | 60 | 75 | 90 | 105 | 120 | 135 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| LUFS equivalent | −10.09 | −14.15 | −17.26 | −23.08 | −28.82 | −19.64 | −21.37 | −17.64 | −18.47 | −15.58 |
| Relative % | 86 | 54 | 38 | 19 | 10 | 29 | 23 | 36 | 33 | 46 |

| Beat starts | 150 | 165 | 180 | 195 | 210 | 225 | 240 | 255 | 270 | 285 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| LUFS equivalent | −13.61 | −12.45 | −11.53 | −10.70 | −11.81 | −9.26 | −10.54 | −8.74 | −24.91 | −25.53 |
| Relative % | 57 | 65 | 73 | 80 | 70 | 94 | 81 | 100 | 16 | 15 |

The first pass peaked at the opening, with the question at 99% and the answer at 94%. I adjusted the players before the reverb and left more headroom for the low D. The final landmarks 86 → 10 → 46 → 73 → 100 → 15 follow the intended 85 → 10 → 45 → 75 → 100 → 15. At 225 the widening is audible in the numbers too. Side/mid RMS rises from −14.3 dB at 210 to −8.9 dB. The breath rises inside the last beat from −40.6 dBFS RMS at 285 to −23.5 at 299.
