## The rules both padel games share on top of plain padel (padel3d/match_sim.gd and padel_sim.gd):
## the bar a pair fills with well-timed returns, the PETARDA it buys, and the reward for a ball
## played off the back glass. Pure sums, no state: each simulation keeps its own bar, so a match is
## still decided by its seed and its inputs alone.
extends RefCounted

## A release this close to the best moment is sweet; one inside the game's own "clean" window is good.
const SWEET: float = 0.18
## What a return adds to the bar, which is full at 1. About two good points fill it.
const GAIN_SWEET: float = 0.17
const GAIN_CLEAN: float = 0.07
## On top, when the ball was let come off the glass first.
const GAIN_GLASS: float = 0.13
## On top, for a clean return of the other pair's PETARDA.
const GAIN_BLOCK: float = 0.30
## A computer pair has no timing to reward: every ball it returns adds this.
const GAIN_COMPUTER: float = 0.05
## How much faster the PETARDA flies than the same stroke at full power.
const PACE: float = 1.28
## A clean ball off the glass comes back this much faster.
const GLASS_PACE: float = 1.08


## The bar after a return. `timing` is 0 at the best moment and +-1 at the edge of the window.
static func fill(bar: float, timing: float, clean: float, off_glass: bool, blocked: bool) -> float:
	var off: float = absf(timing)
	if off >= clean:
		return bar
	var gain: float = GAIN_SWEET if off < SWEET else GAIN_CLEAN
	if off_glass:
		gain += GAIN_GLASS
	if blocked:
		gain += GAIN_BLOCK
	return minf(1.0, bar + gain)


## Whether the bar is full. A sum of tenths may stop a hair short of 1.
static func ready(bar: float) -> bool:
	return bar >= 0.999
