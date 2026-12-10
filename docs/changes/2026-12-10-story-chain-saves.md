- A padel match interrupted when the phone closes the game now comes back at the games you had, not at 0:0.
- Picking Mati up at his block now plays Lekti's password on MORDOR FM, so the door never asks one you couldn't have heard.
- When Bartek's call can't find a place to meet, he rings again a minute later instead of the story stalling.

## Backlog
- fixed: Astra hunt 2026-12-10 A03, a story payout and its chapter result were separate saves (a crash between them left a paid wallet with the chapter open); now one write (activity.gd `pay_and_bank`, wallet.gd `hold_save`)
- fixed: Astra hunt A14, a cold resume restarted the padel match at 0:0 (games kept in [keep] padel_games after each open game)
- fixed: Astra hunt A19, the next chapter's owed call was spent when the phone rang even if the offer had nothing to give (activity.gd `offer_empty`)
- fixed: Astra hunt A20, a walk-up rave asked a password never aired
