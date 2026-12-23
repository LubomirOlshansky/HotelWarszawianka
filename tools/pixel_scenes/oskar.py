"""The two scenes of the late striker (striker_lift.gd): the drawn pictures to finished frames for pack.py.

usage: python3 oskar.py WORK FRAMES.npz   (WORK/club, land, shot, flag: what run.sh drew of scenes/oskar.gd)
The stage: "1139,1499,60;-1677,-87,40;-1230,245,170;-1460,80,120;-1400,250,80"
"""

import sys

import numpy as np
from PIL import ImageFont

from cow import F, P
from pixels import art, bubble, join, pop, scene, text

DUSK = ["#5b63b5", "#a07cc0", "#ee9a8e", "#ffd49a"]
CLOUD = [(500, 52, 84), (690, 96, 60)]
BALL = art(
    [
        "...kkkkk...",
        ".kkWWWWWkk.",
        ".kWWkkkWWk.",
        "kWWkkkkkWWk",
        "kWWkkkkkWWk",
        "kWWWkkkWWWk",
        "kkWWWWWWWkk",
        "kkkWWWWWkkk",
        ".kkWWWWWkk.",
        ".kkkWWWkkk.",
        "...kkkkk...",
    ],
    P,
)
BANG = art([".rr.", "rrrr", "rrrr", ".rr.", ".rr.", ".rr.", "....", ".rr.", ".rr."], P)
HUGE = ImageFont.truetype(F, 46)


def main():
    work, out = sys.argv[1:3]
    club = scene(work + "/club", DUSK, 170, CLOUD)
    for i, im in enumerate(club):
        if 3 <= i < 19:
            pop(im, bubble(join(BALL, BANG), "right"), 92, 58, i - 3)
    land = scene(work + "/land", DUSK, 200, [])
    shot = scene(work + "/shot", DUSK, 200, [])
    for i, im in enumerate(shot):
        if i >= 14:
            text(im, (318 + (3 if i % 4 == 0 else 0), 14 - (6 if i == 14 else 0)), "GOOOL!", HUGE, "#ffc72e" if i % 4 else "#ffffff")
    flag = scene(work + "/flag", DUSK, 200, [])
    np.savez(out, oskar_club=np.array(club), oskar_goal=np.array(land + shot + flag))


main()
