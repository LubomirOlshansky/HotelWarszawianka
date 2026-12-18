# Kebabulo’s call and the first receipt

- Incoming calls start their countdown when the HUD lays out a visible card. A cover pauses the timer and ringtone. If Kebabulo’s first-win ring is displaced before it appears, the pending invitation can ring again when the call gate reopens. The wallet records the presentation and clears the pending invitation together.
- The first delivery receipt measures its text at the 330-point ticket width. The payout and the NICE! button keep their rows, and the body scrolls when the available height is too short.

`check_call_cards` covers a dismissed optional card at 1266×585, a hidden Kebabulo ring past its nominal timeout, automatic retry after displacement, and a miss after a full ring of visible time. `check_hud` exercises the real first-delivery receipt in Polish and English at 1266×585 and 1280×720, at both text sizes, and with reduced safe height to exercise scrolling.
