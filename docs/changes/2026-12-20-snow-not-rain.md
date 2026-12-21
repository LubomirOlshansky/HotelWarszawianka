- When it snows in winter, people no longer walk under umbrellas and the streets no longer get rain puddles, ripples or long lamp streaks; the rain sound is gone too, only snow falls.

## Backlog
- fixed: winter showers (drawn as snow) still raised the rain state and street wetness (umbrellas, puddles, wet streaks, rain loop, Łuber rain surge)
- found: bench and trap headers and office-talk still say "Rain" for snow; roads may look pale without wet darkening (needs a winter shot); no winter clothes yet (hoods, hats)

## Roadmap
- ticked: "Winter look: snow is not rain"

## Evidence
Owner: weather.gd (`raining()`, `rain_amount()`; `wet` is 0 all winter). Readers moved to it: pedestrians, crowds, rides, sfx rain loop, egg state. Guard: check_showers `_no_liquid` (forced Rain, every snow step, Lato/Zima switches). Shader globals unchanged (overcast light stays). Phone check only: winter road looks at night.
