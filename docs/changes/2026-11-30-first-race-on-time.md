- On a new game, Pani Halina's first race now starts on time: no friend's call cuts in while she rolls up behind your car, and Kuba's padel call waits until the first-minutes guide is over.

## Backlog
- fixed: the nightly first10 replay failed on main (first race at 565 s, window 60-330 s): the "Na czasie" call rang as the guide let the offers go, Halina gave up 3 s into her roll-up, and START RACE then did nothing
- fixed: the same replay's rescue, helicopter, cassette and ride beats came late: Kuba's padel call, pulled early by the story since 28 Nov (#1190), rang inside the guide and the three-point match took five minutes
- fixed: the rescue call the guide let through waited behind trend-job offers taken in the seconds before it rang (it rang 280 s after its intro): the guide holds new offers until it rings
- fixed: the first10 replay pressed REMATCH on the lose card (The Six put it before OK) and raced Halina again; it presses OK now
- fixed: the guide could end in the same moment as its last intro even when that intro (the ride request) had to wait for a card's quiet time, so the ride intro never came
