## Backlog
- fixed: a reel place's before and after did not show what is true; `tools/reel_frame.py --triple` puts the real place from the same camera beside them, and the still-reel skill makes that the only picture F is shown
- fixed: a reel place's houses had no names on the picture; `tools/reel_frame.py --numbered` puts the same numbers on F's screenshot and on the new frame, with a key
- fixed: a reel place was built in one go and never compared again; the still-reel skill now runs in passes, with two new skills: `place-match` (every house, then roads and small things, marked against the real place; `tools/reel_frame.py --match`) and `reel-life` (plan, rough video, what is boring, again; `tools/reel_motion.py`)
- found: Karowa's second look (houses' roofs too dark, Sociology's windows too large, 14/16 too yellow, road lines and lamps of the wrong type) is listed for its owners in the reel's ledger
- fixed: the reel skills cost too much and contradicted each other: still-reel is half as long and leads the passes, picture sheets take about half the tokens, `reel_frame.py --marked` fails on an unfilled table, and shoot-video says Max and full size first (its examples still said Experimental)
- found: `model-from-photos/reference.md` (~14,000 tokens) holds its steps twice (sections 1 to 7 and section 8); one copy could go
