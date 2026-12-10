- The phone is now CO TERAZ? (WHAT NOW?): it suggests one next thing on top (the story's next chapter, or an upgrade you can afford at Mirek's), then a call you missed to call back, then the apps. A red number on the phone button counts the calls you missed.

## Backlog
- fixed (one offer model PR 5): missed calls went to an inbox nobody could open (Codex review of PR 1); the garage was never suggested once the player could pay for something there (F 10 Dec, Mirek's garage beat 3)
- added: phone_rules.gd `next_of`, `missed_of`; phone.gd story/garage/missed facts, `_next`, `_call_back`; phone_hub.gd rows and `next_pressed`, `missed_pressed`; garage.gd `best_buy`; activities.gd `inbox_changed`; hud.gd `set_phone_badge`
- found: the inbox lives for the session only (5 real minutes an entry), as planned; the button keeps its phone icon (a 44 pt round button has no room for the words: the phone's own title says CO TERAZ?)

## Roadmap
- added: "One way in: every job offered in one slot, one job at a time, CO TERAZ? phone" (PR 5 of 6)
