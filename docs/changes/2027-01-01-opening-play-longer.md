## Backlog

- fixed: the opening touch test stopped before the clean-drive dare, quest results and return to free driving

## Evidence

- `opening-play` now follows the story choice through the visible 300 m clean-drive meter, Kemal's counter, the Palm, the flight home and the story receipt. It takes the boar handoff, sounds the horn, sees the result, taps AGAIN and plays through the second result. After OK it checks 20 m of free driving with the player's Behind view.
- The parallel boars-first run plays one round and takes Kebabulo's invitation after OK. The full story plays once. Both routes use the existing touch player and its isolated `--nosave` launch.
- The story-first run adds two 60-second boar clocks and the rest of Kebabulo's story. The parallel run adds one boar clock and the handoff. Each run prints wall time and in-game milestone times so CI can measure the increase on the prebuilt city.
- Passed the opening route self-test and the headless Tajny klient, boar round-up and playtest route checks.
- Left for Claude. Bake the prebuilt city and run `tools/verify.sh --only=opening-play` to confirm the touch routes and measure the wall-time increase.
