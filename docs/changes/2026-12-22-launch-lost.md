## Backlog
- fixed: a launch that crashed or was closed before the city appeared left no trace in the statistics; the next launch now reports the loading stage it stopped at (`launch_lost`), and says `left`, not `lost`, when the player put the game away
- fixed: a session that ended without its end line now carries Android's own reason (crash, full memory, the player's swipe) on Android 11 and newer
- fixed: NEW GAME's reload of the city ended in one script error (`_paused_frame` ran once after main.gd had left the tree)
- found: /privacy/ needs its deploy before the first build with `launch_lost` reaches players
- found: iOS gives no such reason to the game; its crashes are read in Xcode's Organizer in the weekly crash look (docs/WORKFLOW.md)
- found: before build 23 goes to a store, tick Crash Data in App Store Connect and Crash logs in Play's Data safety (docs/store/)
