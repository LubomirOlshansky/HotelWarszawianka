"""The three scenes of the flying cow (cow_lift.gd): the drawn pictures to finished frames for pack.py.

usage: python3 cow.py WORK FRAMES.npz   (WORK/wait, WORK/beach, WORK/clip: what run.sh drew: cow_roof.gd parts wait and
clip, cow_beach.gd)
The stage for the roof:  "-1354,856,60;-1308,697,60;-1230,245,170;-1460,186,90;-1477,318,70;-1330,480,120;-1600,580,60"
and for the beach: "1240,-331,30;1000,-280,60;750,-220,60;500,-160,60;250,-100,60;0,-40,60;-250,20,60;-500,80,60;-1230,245,170"
"""

import pathlib
import sys

import numpy as np
from PIL import ImageFont

from pixels import art, bubble, join, pop, scene, text

P = {
    "k": "#1b1822",
    "w": "#fffaf0",
    "W": "#ffffff",
    "p": "#ee9a94",
    "d": "#b9635f",
    "y": "#ffc83a",
    "b": "#2b2a33",
    "s": "#8fd6ff",
    "r": "#e2483d",
    "t": "#2fa8c9",
    "n": "#d9b77a",
    "g": "#4fae54",
    "G": "#2f7f3c",
    "B": "#3a6fd1",
    "o": "#e9e0d2",
}
COW = art(
    [
        "..n............n..",
        "..n............n..",
        "..nn..bbbbbb..nn..",
        ".pp.bbbwwwwbb.pp..",
        "ppppbbwwwwwbbppppp".replace("ppppp", "pppp"),
        "....bbwwwwwbb.....",
        "...kkkkkkkkkkk....",
        "...kskkkkkskkk....",
        "....kkkwwkkk......",
        "....wwwwwwwww.....",
        "...ppppppppppp....",
        "...ppdpppppdpp....",
        "...ppppppppppp....",
        "....ppppppppp.....",
    ],
    P,
)
ASK = art([".rrrr.", "rr..rr", "....rr", "...rr.", "..rr..", "..rr..", "......", "..rr..", "..rr.."], P)
SEA = art(
    [
        ".........WWW..........",
        "......rrrWWWrrr.......",
        "....rrrrWWWWWrrrr.....",
        "...rrrrWWWWWWWrrrr....",
        "..rrrrrWWWWWWWrrrrr...",
        ".rrrrrrWWWWWWWrrrrrr..",
        ".rr..rrWW.b.WWrr..rr..",
        "..........b...........",
        "..........b......yyy..",
        "..........b.....yyyyy.",
        "..........b.....yyyyy.",
        "ttttttttttbttttttyyytt",
        "tWWttttWWtttttWWttttWW",
        "tttWWttttttWWttttWWttt",
        "nnnnnnnnnnnnnnnnnnnnnn",
        "nnnnnnnnnnnnnnnnnnnnnn",
    ],
    P,
)

SKY = ["#4fa3d8", "#7cc3e4", "#b3deea", "#fbe6c4"]
F = str(pathlib.Path(__file__).resolve().parents[2] / "game/fonts/ui/IBMPlexSans-SemiBold.ttf")
BIG = ImageFont.truetype(F, 30)
SMALL = ImageFont.truetype(F, 19)


def main():
    work, out = sys.argv[1:3]
    roof = [(472, 44, 72), (660, 80, 52)]
    wait = scene(work + "/wait", SKY, 216, roof)
    for i, im in enumerate(wait):
        if 17 <= i < 36:
            pop(im, bubble(join(COW, ASK), "left"), 108, 72, i - 17)
        if i >= 36:
            pop(im, bubble(SEA, "right"), 318, 76, i - 36)
    beach = scene(work + "/beach", SKY, 132, [(140, 48, 92), (600, 32, 72)])
    clip = scene(work + "/clip", SKY, 216, roof)
    for i, im in enumerate(clip):
        if i % 10 < 7:
            im[20:32, 18:30][np.hypot(*np.mgrid[-5.5:6, -5.5:6]) < 6] = (226, 72, 61)
        text(im, (32, 8), "REC", SMALL, "#ffffff")
        who, feat = ("MŁODY PYZA", "feat. Mućka") if i < 44 else ("MUĆKA", "feat. Młody Pyza")
        if i != 44:
            text(im, (470, 8), who, BIG, "#ffc72e")
            text(im, (470, 42), feat, SMALL, "#ffffff")
    np.savez(out, cow_roof=np.array(wait), cow_beach=np.array(beach), cow_clip=np.array(clip))


if __name__ == "__main__":
    main()
