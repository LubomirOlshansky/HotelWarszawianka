## Backlog
- fixed: about 1,200 lines nothing used any more are gone (the Christmas market's second set of rides and stands, old card and settings helpers, unused colours), one street block that never loaded and two one-off tools
- found: about 100 functions in game/scripts are called only by the checks (`python3 -I tools/dead_code.py --kind=test-only`)

## Evidence
`python3 -I tools/dead_code.py --open=lubomirolshansky/hotelwarszawianka` before and after: const 146 to 24, func 65 to 6, var 16 to 2. What is left is in open pull requests, newer than 14 days, or in the padel and Smolna club games that are being rebuilt.
