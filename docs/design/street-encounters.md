# Street encounters: the catalogue (R1)

F, 2026-12-12: "more variety; research what we can actually do". This is the authoring catalogue
that the street PRs of [chases-and-living-street.md](chases-and-living-street.md) draw from. It is
not a runtime list: each encounter is built by the owner named in its row (ADR-0021, no director),
with its times in `game/data/pacing.json`. Source: a read-only gpt-6.3-astra research run on main
251754b, edited by Opus (raw report in `/mnt/project-files/astra-chases-city-2026-12-12/`).

Rules for every row: readable at 40 m with the radio and speech off; nothing pays for scaring or
hitting people; parody brands only; a narrow-street (Hoża, Wilcza) form where the row says so;
draw calls counted against section 6 of the plan.

## Catalogue — 60 new encounters

### Reading the tables

Each encounter describes approximately **3–8 seconds of visible action**. The scene can exist before and after that interval.

**Owner abbreviations**

| Code | Existing script | Code | Existing script |
|---|---|---|---|
| CL | `city_life.gd` | CR | `crowds.gd` |
| CS | `crash_scenes.gd` | RL | `road_life.gd` |
| TF | `traffic.gd` | GP | `gps_moments.gd` |
| ST | `soft_things.gd` | SF | `storefronts.gd` |
| PE | `pedestrians.gd` | PK | `packs.gd` |
| BU | `buses.gd` | TR | `trams.gd` |
| FA | `fans.gd` | PZ | `plac_zamkowy_life.gd` |
| ED | `event_day.gd` | EW | `edge_roadworks.gd` |

The first listed script is the proposed encounter owner. Other scripts supply actors, capabilities or existing assets.

**Ratings and estimates**

- **DC** — estimated additional visible world draw calls, assuming batching and reuse.
- **R** — readability at 40 m, 1–5.
- **F** — expected fun, 1–5.
- **Days** — incremental agent-days, including implementation and relevant checks, after shared foundations exist. Estimates have approximately ±40% uncertainty.
- **Risk** — L low, M requires careful staging. The reason for medium risk is included.
- Unspecified days, weather and seasons mean any. Hours use the game clock. WD means Monday–Friday, WE means Saturday–Sunday.
- `+0` assumes an already visible compatible MultiMesh. A separate material, newly activated batch or shadow pass may increase measured costs. New objects are explicitly identified.

### Family A — Dostawa / Deliveries

The existing hazard van provides a foundation. Give its occupants and cargo something visible to do.

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| A1 **Lawina paczek / Parcel avalanche** | A courier turns with a stack of cartons. Three tumble towards the kerb. Dodge or scatter the empty boxes. | Hoża, Wilcza, avenues, 08–18 WD | CS+ST · panel van, SCENE figures, new carton batch | +1 | 5/5 | 0.8 | L |
| A2 **Dostawa do Frogs / Frogs restock** | A tall green stack of trays rolls from a van towards a Frogs door. It wobbles and the shopkeeper steadies it. Pass cleanly. | Frogs corners, 06–12 and 15–18 | CL+SF · shop anchor, guests, van, new trolley | +1 | 5/4 | 0.6 | L |
| A3 **Nie ta brama / Wrong entrance** | Courier marches towards one doorway. Customer appears further along. Courier reverses direction with the entire stack. | Residential frontages, 09–20 | CL · guest walkers, address POIs, cartons | +1 | 4/4 | 0.3 | L |

A1 has a pavement-only version. On a narrow street the delivery is already unloaded and the van is absent.

### Family B — Przeprowadzka / Moving day

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| B1 **Kanapa nie przejdzie / Sofa won't fit** | Two movers rotate a mustard-yellow sofa through 90°, retreat, then try the other way. Slow down or watch. | Hoża, Wilcza, Mokotowska, 09–18, especially WE | CL · two guests, carried-armchair modelling techniques, new sofa | +1 | 5/5 | 0.7 | L |
| B2 **Materac na wietrze / Flying mattress** | A mattress carried upright catches the wind and briefly turns the two movers around. Give them room. | Residential streets, 09–17, dry | CL · guest pair, oversized box mesh | +1 | 5/4 | 0.5 | L |
| B3 **Jeszcze jedno piętro / One more floor** | A box van stands open. Three movers form a rapid chain, passing cartons towards a gate until one sits down on a box. | Courtyard entrances, 08–18 WE | CS+CL · box van, SCENE figures, cartons | +1 | 4/4 | 0.5 | L |

The visual joke comes from coordinated movement. It remains distinguishable from the existing single armchair carrier.

### Family C — Miasto sprząta / City services

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| C1 **Śmieciarka / Bin lorry** | A green refuse truck crawls forward, stops, lifts a large bin and lowers it. Pass or wait. | Residential and mixed streets, 05–11 WD | RL+TF · truck cab geometry, new refuse body and lifting bin | +2 | 5/5 | 1.5 | M · blockage |
| C2 **Zamiatarka / Street sweeper** | Small orange sweeper hugs the kerb. Two rotating brushes and a dust or water trail follow it. Pass wide. | Avenues, market streets, 04–10, 21–02, snow-free | RL+TF · van chassis, new brushes, pooled particles | +2 | 5/4 | 1.1 | L |
| C3 **Gabaryty / Bulky collection** | Workers drag a wardrobe onto a trolley. A small cupboard door swings open, revealing another cupboard. | Apartment blocks, 06–14 WD | CL · guests, box geometry, trolley | +1 | 4/4 | 0.5 | L |

A bin lorry is especially valuable because the same vehicle can remain interesting across multiple streets.

### Family D — Na bazarze / At the market

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| D1 **Jabłka na wolności / Apples on the loose** | A crate tips and a bright stream of oversized red apples rolls towards the gutter. Dodge or push them aside. | Hala Mirowska, bazaars, 07–16, summer/autumn | ST+CL · crate, simple coloured fruit instances | +1 | 5/5 | 0.7 | L |
| D2 **Kwiaty dla wszystkich / Flowers for everyone** | A customer emerges from a flower stall hidden behind an enormous bouquet. Two passers-by part to let them through. | Mirowska, kiosks, 08–19, Fri–Sun | CL+CR · flower-stall geometry, guests, new bouquet | +1 | 5/4 | 0.4 | L |
| D3 **Wózek bez kierowcy / Runaway trolley** | An empty shopping trolley rolls down a slight slope. Its owner retrieves it at the opposite end of the stall. Avoid or nudge the trolley. | Market access roads, 08–17, dry | ST+CL · trolley, guest, terrain height | +1 | 4/5 | 0.7 | M · keep people clear |

Fruit should move as small visual clusters within the loose-object cap. There is no need for dozens of individual physics bodies.

### Family E — Gdzie pan stoi? / Where are you parked?

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| E1 **Druga strona dworca / Other side of the station** | Łuber rolls past a waiting passenger. The passenger wheels a suitcase along the pavement while the taxi inches back into a bay. Wait or pass. | Centralny, hotels, 06–23 | GP+CS · app taxi, passenger pose, new suitcase | +1 | 5/5 | 0.8 | M · reversing |
| E2 **To mój Łuber! / That's my Łuber!** | Two passengers approach the same taxi from opposite directions. One turns towards a second identical taxi. | Restaurants, offices, nightlife, 11–14 and 18–02 | RL+CR · TAXI instances, guest walkers | +0 | 4/5 | 0.5 | L |
| E3 **Walizka XL / Suitcase XL** | A driver and passenger try to fit a huge suitcase into a hatchback. It rotates twice before disappearing into the boot. | Hotels, Centralny, 06–22 | CS · parked taxi, SCENE pair, luggage mesh | +1 | 5/4 | 0.5 | L |

These extend the app-taxi world beyond the three existing GPS jokes.

### Family F — Autobus! / Catch that bus!

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| F1 **Jeszcze jeden! / One more!** | A late passenger runs parallel to a departing bus. The doors reopen and the passenger boards. Wait behind the bus. | Daytime bus stops, 06–22 WD | BU · existing stop session, passenger slots | +0 | 4/4 | 0.4 | L |
| F2 **Wpuszczasz? / Let me out?** | Bus signals, noses out from a bay and waits. Leave a gap and it joins smoothly with an acknowledgement. | Main bus streets, 06–22 | BU+TF · existing bus, stop and traffic gap logic | +0 | 5/5 | 0.8 | M · merge |
| F3 **Nie ten numer / Wrong number** | Everyone waiting steps towards an arriving bus, immediately retreats and watches it leave. | Multi-route stops, 07–20, rain favoured | BU+PE · STOP figures, passing bus | +0 | 4/4 | 0.3 | L |

### Family G — Tramwajowa Warszawa / Tram city

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| G1 **Minuta postoju / Just a minute** | Tram remains at the platform. Closed-door passengers shift towards the next door. Tram rings and departs. | Marszałkowska and Aleje, 07–19 WD | TR+CR · tram dwell and platform figures | +0 | 5/4 | 0.6 | L |
| G2 **Na centymetry / Inches to spare** | A van protrudes towards a rail corridor. Tram stops and rings. Van pulls forward and clears it. Wait or pass safely. | Street-running rail sections, 08–18 | CS+TR+TF · van, tram braking and bell | +0 | 5/5 | 1.0 | M · deadlock |
| G3 **Przesiadka / Connection** | Two trams arrive in opposite directions. A platform group splits into two streams, then one stream changes its mind. | Large interchange platforms, 07–09, 15–18 WD | CR+TR · platform subset, existing trams | +0 | 4/4 | 0.5 | L |

G2 should have a short timeout and a guaranteed release. Tramways already have strong visual presence, which makes these inexpensive encounters valuable.

### Family H — Roboty drogowe / Roadworks

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| H1 **Pan z chorągiewką / The flagger** | Worker raises an orange paddle beside a short cone taper. A maintenance van pulls behind the cones. Pass cleanly. | Wide streets, 08–17 WD | RL+EW · cones, barrier, van, worker, new paddle | +1 | 5/5 | 0.7 | L |
| H2 **Frezowanie / Fresh asphalt** | Yellow detour board, red-white barricades, excavator turning behind them. Approaching cars take the previous turn. Follow the detour. | Selected side streets, Fri 22–Mon 05, snow-free | ED+EW+RL · existing roadworks kit, shared closure logic | +2 | 5/5 | 0.8* | M · routing |
| H3 **Awaria wodociągu / Water main** | A short jet of water rises behind cones. Two workers drag a hose and a van closes the shoulder. Pass through the dry lane. | Mixed roads, 06–21, above freezing | CS+EW · barrier, van, workers, pooled water effect | +2 | 5/5 | 0.8 | L |

\* H2 needs the S15 shared-routing foundation. Estimate **3–4 days total** for the first functioning random closure.

### Family I — Motocykliści / Motorbikes

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| I1 **Między pasami / Between lanes** | A motorcycle approaches between two slow queues, passes beside the player and settles ahead at the lights. Hold the line. | Multi-lane avenues, 07–10 and 15–19 WD, dry | TF · new rider family, traffic Driver | +1 | 5/5 | 0.8* | M · contact |
| I2 **Jeszcze zdążę / I can make it** | A brighter sports bike accelerates through two available gaps, then brakes theatrically behind the next queue. Keep clear. | Long avenues, 10–22, dry spring–autumn | TF · same motorcycle family, lateral planning | +0 | 5/5 | 0.5 | M · fairness |
| I3 **Niedzielna ekipa / Sunday riders** | Three motorcycles ride staggered, draw together at a red light and depart one after another. Follow or pass. | Broad roads and bridge approaches, 10–18 WE, dry | RL+TF · motorcycle pool, convoy spacing | +0 | 5/4 | 0.5 | L |

\* The shared rider, traffic and recovery foundation is described in section 7.

### Family J — Jedzenie w drodze / Food in transit

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| J1 **Pędzik na skuterze / Motorised Pędzik** | A seated moped with a big food box pulls out from a restaurant and joins the queue. Leave space. | Wilcza 70, kebab stands, food streets, 11–15 and 18–23 | TF+CL · new moped shape, courier colours, stand anchors | +1 | 5/5 | 0.6* | M · contact |
| J2 **Podwójne zamówienie / Double order** | Two mopeds wait outside a restaurant. A server emerges, hands the bag to the wrong rider and swaps it. Watch or pass. | Pawilony, Koszyki, kebabs, 12–15 and 19–01 | CL+TF · moped family, standing courier, guest | +0 | 4/5 | 0.5 | L |
| J3 **Pizza jedzie bokiem / Sideways pizza** | Courier carefully leans through a corner. A stack of pizza boxes remains comically horizontal on its rack, then settles. Pass wide. | Food streets, 12–23, dry | TF · moped, courier box attachment | +1 | 5/4 | 0.4 | M · gentle reaction |

\* J1 and I1 share development work. The new road rider should coexist with today's pedestrian-scale Pędzik and Kukuryźnik.

### Family K — Zwierzaki / Animals

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| K1 **Pies kontra kurier / Dog versus courier** | A dog trots after a Pędzik bag. Courier circles a tree, walker catches up, dog sits proudly. Watch. | Powiśle, Zbawiciela, residential paths, 07–20 | CL · dog, courier, walker and tree index | +0 | 5/5 | 0.5 | M · animal safety |
| K2 **Psie zebranie / Dog conference** | Three dogs converge and orbit each other while the walkers shuffle around their leads. | Park edges, residential squares, 07–10 and 17–22 | CL · dog family and guest walkers | +0 | 4/5 | 0.4 | L |
| K3 **Gołębie kontra bułka / Pigeons versus a roll** | A dropped bread roll creates a moving carpet of pigeons. A shopper lifts the bag and the flock changes direction together. | Plac Zamkowy, Mirowska, squares, 08–18 | PZ+CL · existing pigeon geometry, new food-following behaviour | +1 | 5/4 | 0.6 | L |

Animals stay away from vehicle contact. K3 introduces flock movement towards food, extending the existing player-triggered flight behaviour.

### Family L — Turyści / Tourists

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| L1 **Za parasolką! / Follow the umbrella!** | A guide lifts a bright umbrella. The entire group marches one way, pauses and reverses in formation. | Krakowskie, Old Town approaches, 09–17 | CR+PE · tourists, new umbrella | +1 | 5/5 | 0.5 | L |
| L2 **Mapa do góry nogami / Upside-down map** | Two visitors unfold an enormous paper map. A third steps around and turns it 180°. | Metro exits, squares, stations, 08–20 | CL · guests, rectangular prop | +1 | 4/4 | 0.3 | L |
| L3 **Siedem osób, jedna taksówka / Seven people, one taxi** | A large group surrounds a tiny taxi. Driver steps out and the travellers divide into two smaller groups. | Hotels, Centralny, tourist areas, 08–22 | CS+CR · taxi, SCENE capacity, crowd subset | +0 | 5/4 | 0.5 | L |

### Family M — Do zdjęcia! / Cameras rolling

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| M1 **Ślubna sesja / Wedding shoot** | White dress, dark suit and a huge bouquet. Photographer backs up, couple spins, guests arrange themselves. Drive past smoothly. | Plac Zamkowy and Krakowskie, 07–12 WE, dry | PZ+CL · photographer figures, new dress and bouquet silhouette | +1 | 5/5 | 0.7 | L |
| M2 **Cisza na planie / Quiet on set** | A camera on a trolley moves alongside two actors. A crew member swings a large reflector. A raised clapper ends the take. | Hotel fronts, Foksal, central streets, 08–19 | CL+CS · van, guests, new film kit | +1 | 5/5 | 0.9 | L |
| M3 **Jeszcze jedno ujęcie / One more take** | A small group records a synchronised dance. A passer-by accidentally joins the final pose. | Patelnia, Zbawiciela, boulevard, 13–21 | CR+PK · crowd movement and rave poses | +0 | 4/5 | 0.4 | L |

A clean pass past M2 could earn a friendly director's acknowledgement. No reward depends on disrupting filming.

### Family N — Kolejki i kioski / Queues and kiosks

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| N1 **Druga kasa! / Second till!** | A long shop queue suddenly divides and flows towards two doors. The person at the back reaches the front. | Frogs, bakeries, café fronts, 07–18 WD | CR+SF · existing queue layouts, reacting subset | +0 | 5/5 | 0.4 | L |
| N2 **Ostatnie jagodzianki / Last blueberry buns** | A baker appears with a tray. The line compresses, the final bun goes, three people turn around together. | Bakeries, 08–13, June–August | CR+CL · queue, serving tray, guest | +1 | 4/4 | 0.4 | L |
| N3 **Która skrytka? / Which locker?** | A locker door pops open behind a waiting customer. They inspect three other doors before noticing it. | Skrytkomat locations, 08–22 | SF+CL · locker POI and chain catalogue, new locker bank | +1 | 4/5 | 0.7 | L |

The map contains 183 locker POIs, including 91 associated with the existing parody SKRYTKOMAT. The complete physical locker frontage still needs implementation.

### Family O — Warszawa pracuje / Work and study

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| O1 **Spotkanie na Teamsach? / Meeting outside?** | Two streams of office workers meet outside a building, form a tight meeting circle and disperse towards separate cafés. | Rondo Daszyńskiego, Wola, 10–15 WD | CR · office group and walker routes | +0 | 4/4 | 0.3 | L |
| O2 **Koniec wykładu / Lecture's over** | A gate releases a compact wave of students. The wave separates into three groups at the pavement. | UW and university approaches, 09–18 WD, term time | CR+PE · campus walkers, gates and routes | +0 | 5/4 | 0.4 | L |
| O3 **Projekt na jutro / Due tomorrow** | Students carry giant coloured architecture models. One model turns sideways to pass a lamppost. | University streets, 10–19 WD, term time | CL · guest pair, new block model | +1 | 5/4 | 0.4 | L |

For O1, the in-game name should use an invented service or the simpler **Spotkanie na chodniku / Pavement meeting** to comply with the parody rule.

### Family P — Nad Wisłą / Riverside sports

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---|
| P1 **Rozgrzewka / Warm-up** | Six runners suddenly line up and perform coordinated sideways lunges before setting off. | Boulevard, park entrances, 06–10 and 17–21 | PK · runner MultiMesh, existing pack formations | +0 | 5/4 | 0.4 | L |
| P2 **Zgubiony trener / Lost coach** | A running-club leader stops to check the route. The rest overshoot, turn around and run back. | Wisła, office and park routes, club hours | PK · existing running packs, route positions | +0 | 5/5 | 0.4 | L |
| P3 **Ostatni wolny rower / Last rental bike** | Two people simultaneously head for the last docked Rowerilo. One takes it, the other sets off jogging. | Rental docks, 07–10 and 15–20, spring–autumn | CL+SF · dock, rider, runner and guests | +0 | 4/5 | 0.5 | L |

### Family Q — Pogoda / Weather and seasons

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| Q1 **Las parasoli / Umbrella forest** | At the start of rain, five brightly coloured umbrellas open across a pavement in succession. | Metro exits, crossings, queues, 06–23, rain onset | CR+PE · existing people, umbrella batch | +1 | 5/5 | 0.5 | L |
| Q2 **Choinka większa od auta / Tree bigger than the car** | A tiny hatchback carries an absurdly long Christmas tree. Its soft tip bobs as the car turns. | Market approaches, residential streets, 10–21, December | RL+TF · hatch, new tree attachment | +1 | 5/5 | 0.6 | L |
| Q3 **Pług w akcji / Snowplough at work** | An orange vehicle clears the kerb. A ribbon of snow curls beside it and disappears behind parked cars. Pass on the open side. | Major roads, 04–10 and 18–24, snow | RL+TF · maintenance chassis, new blade and snow plume | +2 | 5/5 | 1.0 | M · clear path |

Q3 waits for the normal snow presentation. `weather.gd` currently exposes road snow primarily through development controls.

### Family R — Warszawska uprzejmość / Warsaw driving manners

These are authored little stories made out of the traffic behaviours in section 6.

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| R1 **Elka zgasła / Learner stalled** | At green the learner twitches, stops and tries again. The following driver waits, then gives a restrained beep. Wait or pass. | Signalised streets, 08–18 WD | RL+TF · Elka, traffic lights, waiting drivers | +0 | 5/5 | 0.4 | L |
| R2 **Na suwak / Zipper merge** | A queue forms at a lane reduction. Cars alternate into one lane, including a gap for the player. Merge cleanly. | Multi-lane approaches, 07–10 and 15–19 WD | TF+RL · existing lanes, cars, merge logic | +0 | 5/5 | 0.6 | M · congestion |
| R3 **Proszę bardzo / After you** | Two vehicles hesitate at a narrow gate. One reverses slightly, the other passes and acknowledges it. Take the offered space or wait. | Courtyard mouths, narrow streets, 08–22 | TF+RL · cars, reversing and gap checks | +0 | 5/5 | 0.6 | M · deadlock |

### Family S — Święto na ulicy / Little celebrations

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| S1 **Odpust / Parish fair** | A small stall opens, bright balloons rise, and visitors gather around a cake table. Watch or roll past slowly. | Church forecourts, selected Sunday afternoons, spring–autumn | CR+CL · market tables, crowd figures, balloons | +1 | 5/4 | 0.7 | M · respect worship |
| S2 **Koncert na dwie walizki / Suitcase concert** | A busker opens two instrument cases. Three listeners begin bouncing in rhythm and a fourth joins. | Underpass mouths, squares, 12–20, dry | CL+PK · guitarist styling, dance poses, cases | +1 | 4/4 | 0.5 | L |
| S3 **Sto lat! / Many happy returns!** | Friends emerge from a restaurant carrying a huge cake. The group forms a circle and coloured balloons lift away. | Restaurant streets, courtyards, 17–23 Fri–Sun | CR+CL · restaurant groups, serving tray, balloons | +1 | 5/5 | 0.5 | L |

S1 should celebrate the neighbourhood gathering. Sacred objects, worship and individual clergy should never become collision jokes.

### Family T — Uwaga, wyjazd! / Mind the driveway!

| ID · PL / EN | Visible action and player choice | Where and when | Owner · reuse | DC | R/F | Days | Risk |
|---|---|---|---|---:|---:|---:|---|
| T1 **Cofam! / Reversing!** | A box van reverses slowly towards a courtyard gate. A spotter directs it from the pavement. Wait or pass in the clear lane. | Verified wide gate sites, 07–16 WD | CS+TF · box van, SCENE worker, reverse motion | +0 | 5/5 | 0.9 | M · obstruction |
| T2 **Parkowanie na trzy razy / Third time lucky** | A hatchback attempts a parallel park, corrects its angle twice and finally settles into a bay. Wait or pass. | Residential streets, 08–22 | TF+ST · hatch, parked bay geometry | +0 | 5/5 | 0.9 | M · reversing |
| T3 **Szlaban / The barrier** | A garage barrier lifts for a car. The next car starts too early, brakes, then has to wait for a second lift. | Garages, hotel and office forecourts, 07–19 WD | CL+TF · garage anchors, car, new pivoting barrier | +1 | 4/5 | 0.7 | L |

---

## How 20 families become hundreds of variations

### Each family supplies a small set of compatible performance choices

The unit of variety is a **recognisable change in what happens**, rather than just a different shirt colour or dialogue line.

Each owner can select compatible elements from its own local definitions.

| Element | Example options |
|---|---|
| People | One courier, two movers, office trio, shopper and assistant |
| Prop | Carton stack, drinks tray, flower bucket, oversized parcel |
| Vehicle | Panel van, box van, hatchback, moped, no vehicle |
| Movement | Carry, rotate, wobble, roll, reverse, split into groups |
| Reaction | Catch, step back, regroup, wave, change direction |
| Ending | Successful handoff, retry, short rest, satisfied departure |
| Line | Three short PL/EN possibilities |
| Setting | Shop door, courtyard, market, pavement, loading bay |

For example, a parcel delivery performance might have:

- Three customer arrangements.
- Four cargo presentations.
- Three vehicle arrangements, including pavement-only.
- Three cargo reactions.
- Three endings.

That produces **324 theoretical combinations** before dialogue.

Many combinations would be unsuitable. Author roughly 12–20 visibly distinct compatible results per family.

| Scope | Result |
|---|---:|
| 20 families | 20 memorable themes |
| Three principal performances each | 60 base encounters |
| Four meaningful staging variations per performance | 240 visual variants |
| Two different endings per visual variant | Up to 480 situations |
| Three lines per situation, when appropriate | Up to 1,440 presentation combinations |

The 240 visual variants are the useful target. Dialogue variation is additional.

### Example — one family, six different deliveries

| Location | Cast and vehicle | Visible incident |
|---|---|---|
| Hoża | Two people, no van | Cartons fall sideways along the pavement. |
| Marszałkowska | Box van and courier | A stack tips towards the kerb lane. |
| Frogs | Shopkeeper and van | Green trolley wobbles through the doorway. |
| Wilcza | Courier and customer | Customer appears at the next gate. |
| Hala Mirowska | Vendor and hatchback | Flower buckets are passed hand to hand. |
| Wola | Courier and office workers | Three identical recipients step forward for one parcel. |

The street determines what happens. A delivery does not require a special vehicle every time.

### Recency memory without a city director

Keep ADR-0021.

**No new director, event bus, global queue, runtime encounter catalogue or simulated off-screen citizens.**

Each family has exactly one scheduling owner. Other scripts provide actors and reactions.

For example:

- `city_life.gd` owns dog versus courier.
- `crash_scenes.gd` owns the reversing van.
- `packs.gd` owns the lost running coach.
- `traffic.gd` owns the motorcycle passing through traffic.
- `road_life.gd` owns the occasional motorcycle group.

Use small local records in each owner.

| Memory | Proposed exclusion |
|---|---:|
| Encounter family | **120 moving seconds**, hard minimum |
| Exact performance | 300 moving seconds |
| Exact staging combination | 600 moving seconds |
| Same physical site | 180 seconds or 350 m travelled |
| Same prominent prop | 60 seconds |
| Same memorable line | 8 minutes |
| Full road closure | 8–12 minutes between new exposures |
| Same major landmark performance | Once per game day |

Use existing owner-to-owner queries for the latest visible moment and whether a consequential road situation is active. `road_rules.gd` can provide pure eligibility calculations using those values.

Cross-owner timing needs a small agreed interface. Otherwise independent countdowns can produce three events at once followed by silence.

There is no need for one object that selects the next encounter for the whole city.

**Important distinction:** ordinary background traffic, pigeons pecking, ongoing bus service, people walking and continuing roadworks remain visible. The 120-second rule controls the distinctive performed moments, including their new exposures. It should not make the street disappear when the player turns around.

### Cadence

Three layers should operate independently.

| Layer | Frequency | Examples |
|---|---|---|
| Continuous ordinary life | Always where appropriate | Walkers, cyclists, waiting passengers, moving traffic |
| Small readable encounter | Every 20–30 moving seconds | Sofa rotation, queue splitting, rider filtering, umbrella wave |
| Larger situation | Every 60–100 moving seconds | Bin truck, filming, delivery spill, tram delay |

A larger situation can satisfy the small encounter interval. It does not need a second simultaneous incident.

Suggested pacing values for `pacing.json`:

| Parameter | Starting value |
|---|---:|
| First small visual opportunity | 8–16 s |
| Target time between exposed moments | 20–30 s |
| Earliest next independent moment | 16 s |
| Begin favouring readily available performances | 25 s quiet |
| Attempt a cheap pavement fallback | 30 s quiet |
| Quiet-gap target | ≤35 s |
| Major situation interval | 60–100 s |
| Minimum family separation | 120 s |
| Placement lookahead | 6–12 driving seconds |
| Movement threshold for pacing | 2 m/s |
| Owner eligibility ticks | 2–4 Hz |

At a 25-second average, a player experiences approximately **24 moments during a ten-minute drive**.

A six-family eligible pool is the theoretical minimum to sustain a 20-second cadence with a two-minute exclusion. In production I would aim for **at least eight to ten eligible families** in common daytime locations so that failed placements and weather restrictions have room.

### Geometry first, then performance

Use the planned `route_ahead.gd` as the pure helper outlined in section 3.2 of the build plan.

| Available space | Suitable performance |
|---|---|
| 6–10 m footway, narrow frontage | One courier, map, shop handoff, two people carrying something |
| 10–18 m footway | Sofa, queue split, dog versus courier, moving-day chain |
| Open plaza | Tourist formation, filming, wedding shoot, umbrella wave |
| Verified recessed parking bay | Taxi pickup, van unloading, parallel parking |
| Two or more lanes with escape room | Delivery spill, service vehicle, flagger |
| Verified junction with alternate route | Repair closure |
| Bridge or tunnel | Moving traffic manners, existing transport, suitable rider behaviour |
| Uncertain geometry | Existing-actor reaction only |

Do not use the road class alone to choose a pavement performance.

A notable map constraint is that 18,116 of 18,782 baked `foot` paths report a width of exactly 2.2 m. That strongly suggests the encoded width is frequently generic. Larger props need actual open-space checks, frontage clearance or manually approved positions.

### Lifecycle

Extend the lifecycle already specified for S7.

`eligible → prepared → placed → exposed → responded → cleared`

- **Eligible** checks the clock, family exclusion and activity state.
- **Prepared** reserves an appropriate location and confirms that resources are available.
- **Placed** creates the situation outside the current visible area.
- **Exposed** requires the important action to be visible.
- **Responded** records passing, waiting, yielding or other involvement.
- **Cleared** releases reservations and restores actors.

If the player unexpectedly turns left, cancel an unseen scene and retry.

A placed scene should only spend its recency and pacing allowance when the player actually sees it. That also corrects the long-leg delivery issue described in PR 0.

### District flavours

Use these as weighting preferences inside owners.

| District or street | Dominant encounters | Occasional surprise |
|---|---|---|
| Hoża, Wilcza, Poznańska | Parcels, moving day, restaurant pickups, parking | Film shoot |
| Marszałkowska | Tram interactions, learner stalls, taxis, lane splitting | Enormous seasonal cargo |
| Aleje Jerozolimskie | Bus departures, luggage, service traffic | Staggered motorcycle group |
| Rondo Daszyńskiego and Wola | Office movements, lunch couriers, garages | Street video shoot |
| Powiśle | Dogs, cyclists, takeaway food, joggers | Runaway trolley |
| Hala Mirowska | Fruit, flowers, deliveries, collection vehicles | Oversized purchase |
| Nowy Świat and Krakowskie | Visitors, cameras, cafés, performers | Wedding photos |
| Plac Zbawiciela | Dogs, food, small gatherings | Cake procession |
| University area | Lecture changes, luggage, student projects | Reversing tourist group |
| Dworzec Centralny | Taxis, passengers, suitcases, buses | Two identical pickups |
| Wisła boulevards | Running, cycling, umbrellas, performers | Outdoor filming |
| Praga and Targowa | Trams, local markets, vans, repairs | Slow weekend motorcycle group |

A suitable first weighting model is ×3 for strongly local families, ×1 for ordinary citywide families and zero where there is no appropriate site.

### Time and seasons

The real opening is **Friday 11:00**, confirmed by `time_of_day.gd:41`. Some older comments and documents still say 14:00.

That opening needs to be interesting immediately.

| Game hour | Favoured activity |
|---|---|
| 04–07 | Cleaners, sweepers, supplies, early commuters |
| 07–10 | School cars, rushing passengers, offices, dogs, deliveries |
| **10–12** | **Restocking, films, tourists, parcels, moving, maintenance, setup for lunch** |
| 12–15 | Food couriers, restaurant queues, office groups, markets |
| 15–18 | Students, commutes, busy stops, lane filtering |
| 18–22 | Restaurant pickups, dates, dogs, celebrations, sports |
| 22–02 | Taxis, takeaway mopeds, nightlife, street washing |
| 02–04 | Night buses, cleaning, occasional taxi confusion |

| Season/weather | Changes to the same families |
|---|---|
| Spring | Flower deliveries, reopened terraces, bicycles returning, maintenance |
| Summer | Jagodzianki, fruit crates, tourists, river runners, wedding shoots, outdoor filming |
| Autumn | Deliveries in the rain, university projects, leaves, umbrellas, bulky furniture |
| December | Trees on roofs, Christmas purchases, parcels, lights, hot-drink trays, market queues |
| Snow | Snowploughs, snow clearing, cautious braking, slower couriers, snow-covered cargo |
| Rain | Umbrellas, shelter crowd compression, more taxis and food deliveries |
| Dry warm evenings | Longer terrace performances, runners, outdoor celebrations |

Keep hours and weekdays on the game clock. Use the established holiday and season source for actual calendar-based content.

### Sample two-minute drive

Friday, approximately 11:00. Hoża towards Marszałkowska. Radio off.

| Moving time | What the player sees |
|---:|---|
| 0–8 s | Ordinary pedestrians ahead, a rider near a shop, an approaching taxi. |
| 12 s | Two movers rotate a large sofa outside an entrance. |
| 34 s | A courier loses three cartons. One rolls into the gutter. |
| 57 s | A queue outside Frogs divides between two tills. |
| 80 s | An Elka stalls briefly at a green light. The van behind gives one short beep. |
| 103 s | A motorcycle filters through the queue beside the player. |
| 119 s | The next situation becomes visible ahead, a yellow roadworks board and a flagger. |

Six different families are visible or beginning an action. Only one needs a deliberate road obstruction.

---

## The first 15 encounters to build

Ranked by expected visible variety per incremental agent-day, taking into account frequency, map coverage, movement, novelty and reuse.

These estimates assume the planned shared work on route placement, reactions, traffic and loose objects. They are content estimates, not a replacement for those foundations.

| Rank | Encounter | Why it earns its place | Incremental days |
|---:|---|---|---:|
| **1** | **A1 · Lawina paczek** | Strong moving silhouette, player interaction, reusable cargo, works on both avenues and narrow pavements. | 0.8 |
| **2** | **B1 · Kanapa nie przejdzie** | Instantly understandable at phone scale. Funny even with no text or sound. Fits ordinary residential streets. | 0.7 |
| **3** | **N1 · Druga kasa!** | Makes existing queues visibly alive throughout the map. | 0.4 |
| **4** | **K1 · Pies kontra kurier** | Two existing actors responding to each other creates a convincing unscripted-looking story. | 0.5 |
| **5** | **R1 · Elka zgasła** | Familiar Polish driving moment, enjoyable anticipation, almost entirely existing assets. | 0.4 |
| **6** | **A2 · Dostawa do Frogs** | Gives the numerous established stores an additional purpose and recurring visual identity. | 0.6 |
| **7** | **F2 · Wpuszczasz?** | Gives everyday driving a meaningful courtesy decision and makes buses feel heavier and more purposeful. | 0.8 |
| **8** | **J1 · Pędzik na skuterze** | Distinctive new silhouette and movement. Connects restaurants with ordinary traffic. | 0.6* |
| **9** | **I1 · Między pasami** | A completely new use of road space, visible during ordinary traffic and queues. | 0.8* |
| **10** | **L1 · Za parasolką!** | Cheap group choreography with a clear visual leader. | 0.5 |
| **11** | **H1 · Pan z chorągiewką** | Uses existing roadworks geometry. Immediately changes the visual rhythm of a road. | 0.7 |
| **12** | **M2 · Cisza na planie** | Strong, locally plausible spectacle with several possible cast and frontage variations. | 0.9 |
| **13** | **Q1 · Las parasoli** | Makes rain visibly change the city's inhabitants. Reuses L1's umbrella work. | 0.5 |
| **14** | **E2 · To mój Łuber!** | Frequent restaurant and station comedy using existing taxi and pedestrian assets. | 0.5 |
| **15** | **C1 · Śmieciarka** | Distinctive silhouette, authentic road friction, morning atmosphere, foundation for more service vehicles. | 1.5 |
| | **Total incremental content** | | **10.2** |

\* Motorcycle foundation shared with S16.

The initial 15 cover 14 families. The single shared delivery family is intentional because it serves both narrow streets and established convenience shops.

### Additional priorities requested by F

I would treat the following as foundational features, with their own acceptance criteria and budget.

| Foundation | Expected impact | Estimate |
|---|---|---:|
| PR 0 street fixes | Restores invisible reactions and reliable delivery eligibility | Part of existing PR 0 |
| S2–S4 measurement, daytime baseline, forward walkers | More visible life immediately | 2.5 d |
| C1/T2 traffic seam | Enables traffic changes safely | 1–2 d |
| S5 driver manners | Changes almost every drive | 3–4 d |
| S6 group reactions | Changes existing populated streets | 1.5–2 d |
| S7 route-ahead placement | Makes encountered content reliable | 2–2.5 d |
| S10 loose objects | Shared cartons, crates, cones and trolley behaviour | 1–1.5 d |
| S15 random repair closure | Genuine changing street network | 3–4 d |
| S16 motorcycles and mopeds | New continuously visible traffic category | 3–4 d |

Some of these estimates overlap the content rows above, particularly S5, S8, S10 and S16. They should be decomposed before summing a delivery commitment.

**My suggested delivery order**

1. Fix exposure bugs, measure the existing city and move activity ahead.
2. Make groups react and traffic show personality.
3. Build cartons, moving day, second till, dog versus courier and learner stalls.
4. Add motorcycles, mopeds, proper bus departures and shoulder works.
5. Add genuine closures, filmed scenes and service vehicles.
6. Expand time, weather, seasonal and landmark-specific variants.

This preserves the architectural sequence in the existing build plan.

---
