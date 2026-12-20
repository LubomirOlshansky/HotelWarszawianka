# Circle Back floor 38 layout and type

The lift lobby, Procurement, Promotion List, Form 38A and the race HUD use the dark ticket palette. Layout measures the safe area in points and snaps drawing and input to the same pixel rectangles. Ordinary sheet actions are 48 pt and primary actions are 52 pt. The Promotion List pages its 25 records at the available height. The legacy driving targets keep their viewport anchors for A04.

The employee table in `chair3d_ui.json` gives the lobby, Procurement, standing card, promotion and map the same names, colours and initials. It uses the existing race palette, including Arjun Mehta’s cyan. The map gives the player a square marker and the ghost an outline. The overtime meter uses the shared `OFFICE` mint. The promotion stamp keeps its own red ink.

IBM Plex Sans Medium and SemiBold cover 11 pt labels, 14 pt reading text and times, 15 pt actions, 17 pt tickers, 20 pt headings and 26 pt speed. IBM Plex Serif Bold is reserved for the 36 pt CIRCLE BACK wordmark. The controls warm the faces in Labels before drawing and round baselines in viewport pixels. Existing manager portraits use linear sampling with mipmaps at up to 56 pt tall.

The headless flow checks the iPhone, tablet and portrait reel geometries and two injected Android geometries in Polish and English at 1× and 1.25×, with both handedness and calm settings. Physical Android insets, LCD crops, Light hinting and mipmap comparisons require the device or renderer pass.

Lift down is a quiet action at the bottom of the HR file. A compact leaderboard shows one best lap or the first-record prompt. The 48 pt colleague arrows flank the employee’s name and role below the chair. The layout check projects the posed employee and chair into each fixture to check clearance from the three cards.

The Promotion List, Form 38A and Procurement use opaque cards over a full-screen 55% black scrim. Lobby cards that would be cut by a sheet are hidden while it is open. The empty Promotion List centres its prompt on one line in the sheet body.
