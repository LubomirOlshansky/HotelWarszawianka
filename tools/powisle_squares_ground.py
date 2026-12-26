#!/usr/bin/env python3
"""The ground of lower Powiśle, square by square: parked cars, garden yards and trees.

    python3 -I tools/powisle_squares_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/powisle_squares_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Evidence (the 3D view from above, dated street photos; local refs only): Browarna, Lipowa, Dobra,
Topiel, Zajęcza, Solec and the streets between them are lined with parked cars on both sides, and
the yards behind the houses are gardens under old trees. The game had a car here and there and
bare grey yards.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map):
- ROWS: parked cars (CARS_KEY keeps them) on straight rows read from the view, each moved a little
  off its row when the game's lane lies nearer than the real one;
- LAWNS: yards as `garden` surfaces (TAG marks them);
- courts(): the school courts of Lipowa and Smulikowskiego in their real colours, with their running tracks;
- WOODS: the park slopes and wooded yards filled up to a closed canopy (TREES_KEY keeps the new trees);
- BEDS and the first LINES: the nuns' garden (ploughed strips, vegetable beds, hedges), which was one bare lawn;
- LINES: trees in a row (Dobra's east pavement, round the dug-up plot on Topiel);
- PLOT: the map's 30 m block on that plot goes down to the ground (PLOT_KEY keeps its height), as its
  baked shadow lay there with no house to throw it;
- WIDER: the scan's crowns widened (GROWN_KEY keeps the scan's sizes).
Standard library only, deterministic. Then run bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "powisle_squares_ground"
VERSION = 2
TAG = "pwsq"
CARS_KEY = "powisle_squares_cars"
GROWN_KEY = "powisle_squares_grown"
BOX = (-280.0, -1190.0, 650.0, 95.0)

# Rows of parked cars: the first and the last car's middle, nose-in (square to the row) or along it.
ROWS = [
    # browarna
    ((1.2, -944.7), (45.4, -900.5), True),
    ((-84.0, -819.6), (-40.9, -839.0), True),
    ((-81.8, -808.8), (-2.1, -843.3), False),
    ((-121.7, -800.9), (-103.4, -809.9), True),
    ((-6.4, -855.2), (1.2, -859.1), True),
    ((-137.9, -868.6), (-47.3, -908.0), False),
    ((-133.6, -862.7), (-51.7, -900.9), False),
    ((-114.2, -926.3), (-68.9, -946.8), False),
    ((-98.0, -712.9), (-70.0, -681.6), False),
    ((-88.3, -778.6), (-71.1, -786.2), True),
    # lipowa
    ((-32.5, -667.6), (-14.9, -677.0), True),
    ((-1.4, -722.5), (40.0, -741.2), False),
    ((-3.5, -684.2), (33.8, -699.7), True),
    ((37.9, -705.9), (79.3, -720.4), True),
    ((89.7, -730.8), (104.2, -739.1), False),
    ((-99.8, -717.3), (-69.8, -682.1), False),
    ((0.7, -595.1), (19.3, -580.7), False),
    ((-1.4, -591.0), (11.0, -576.5), False),
    ((100.1, -602.4), (172.5, -634.5), False),
    ((75.2, -580.7), (151.8, -616.9), False),
    ((56.6, -582.7), (91.8, -598.3), False),
    ((-78.0, -585.8), (-38.7, -537.2), False),
    ((-67.7, -593.1), (-59.4, -580.7), False),
    ((-40.8, -572.4), (-30.4, -545.4), False),
    ((37.9, -543.4), (48.3, -532.0), False),
    ((71.1, -527.8), (77.3, -518.5), False),
    # topiel
    ((19.8, -439.9), (31.8, -416.1), True),
    ((32.8, -410.2), (63.5, -344.7), True),
    ((19.8, -414.1), (45.7, -368.5), False),
    ((50.6, -354.6), (59.5, -339.7), True),
    ((31.8, -457.8), (73.4, -471.7), False),
    ((7.9, -446.9), (21.8, -451.8), True),
    ((-85.3, -403.2), (-67.5, -368.5), True),
    ((-65.5, -363.5), (-47.6, -360.5), True),
    ((-63.5, -347.6), (-47.6, -350.6), True),
    ((-133.0, -431.0), (-105.2, -419.1), True),
    ((-146.9, -447.9), (-133.0, -429.0), True),
    ((-194.5, -418.1), (-119.1, -410.2), True),
    ((-148.9, -532.2), (-101.2, -473.7), False),
    ((-66.5, -437.9), (-52.6, -425.0), False),
    ((-47.6, -410.2), (-35.7, -406.2), True),
    ((158.8, -310.9), (188.6, -283.1), False),
    # tamka
    ((483.0, -577.0), (539.1, -506.3), False),
    ((552.6, -488.3), (561.5, -480.5), False),
    ((373.1, -509.6), (417.9, -469.3), False),
    ((429.2, -461.4), (487.5, -405.3), False),
    ((391.0, -490.6), (415.7, -465.9), False),
    ((319.2, -450.2), (366.3, -403.1), True),
    ((350.6, -396.3), (444.9, -308.8), False),
    ((386.5, -373.9), (391.0, -364.9), False),
    ((227.2, -400.8), (310.3, -331.3), False),
    ((247.4, -443.5), (274.4, -465.9), False),
    ((254.2, -550.0), (265.4, -528.7), False),
    # kruczk
    ((514.5, -17.4), (599.7, -43.7), True),
    ((554.4, -98.1), (574.3, -69.1), True),
    ((583.4, -90.8), (590.6, -70.9), False),
    ((578.8, -53.7), (590.6, -57.3), True),
    ((416.5, -132.5), (430.1, -116.2), True),
    ((304.1, -185.1), (340.4, -159.7), False),
    ((400.2, -155.2), (454.6, -192.4), False),
    ((592.4, -143.4), (616.0, -125.3), False),
    ((567.0, -152.5), (594.2, -130.7), False),
    ((547.1, -161.6), (556.2, -154.3), False),
    ((512.6, 26.1), (534.4, 19.8), False),
    ((532.6, 12.5), (567.0, 2.6), True),
    ((356.7, 38.8), (396.6, 25.2), True),
    ((534.4, -118.0), (536.2, -110.8), False),
    # zajecza
    ((113.8, -406.2), (118.7, -393.3), True),
    ((250.7, -550.1), (257.7, -538.2), True),
    ((240.8, -441.9), (272.6, -465.7), False),
    ((217.0, -464.7), (226.9, -451.8), True),
    ((250.7, -393.3), (280.5, -362.5), True),
    ((221.0, -370.5), (238.8, -350.6), True),
    ((310.3, -336.7), (322.2, -322.8), True),
    ((334.1, -312.9), (353.9, -293.0), True),
    ((189.2, -560.0), (193.2, -549.1), False),
    ((310.3, -462.8), (326.2, -439.9), False),
    ((310.3, -561.0), (326.2, -567.0), True),
    ((127.7, -475.7), (143.5, -481.6), True),
    # smulik
    ((167.3, -305.5), (216.9, -251.6), False),
    ((223.4, -244.0), (313.9, -163.2), False),
    ((311.8, -331.3), (320.4, -322.7), True),
    ((334.4, -311.9), (359.2, -288.2), True),
    ((361.4, -283.9), (387.2, -266.7), True),
    ((389.4, -264.5), (417.4, -251.6), False),
    ((421.7, -248.3), (456.2, -232.2), False),
    ((354.9, -275.3), (387.2, -253.7), False),
    ((408.8, -242.9), (460.6, -219.2), False),
    ((262.2, -385.2), (303.2, -344.3), False),
    ((456.2, -288.2), (467.0, -279.6), True),
    ((456.2, -320.6), (490.7, -368.0), True),
    ((510.1, -271.0), (561.9, -331.3), False),
    ((520.9, -271.0), (564.0, -322.7), False),
    ((415.3, -173.9), (454.1, -199.8), False),
    ((382.9, -143.8), (473.5, -202.0), False),
    ((501.5, -186.9), (518.8, -178.3), True),
    ((370.0, -202.0), (395.9, -212.8), False),
    # kopernika
    ((-245.3, -579.4), (-202.2, -482.3), False),
    ((-228.0, -544.9), (-190.3, -452.2), False),
    ((-221.6, -436.0), (-197.8, -432.8), True),
    ((-191.4, -424.1), (-150.4, -426.3), False),
    ((-236.7, -416.6), (-193.5, -417.7), False),
    ((-191.4, -414.4), (-105.1, -411.2), False),
    ((-273.3, -417.7), (-247.4, -432.8), True),
    ((-277.6, -432.8), (-260.4, -441.4), True),
    ((-221.6, -317.4), (-178.4, -321.7), True),
    ((-244.2, -353.0), (-232.3, -324.9), True),
    ((-234.5, -393.9), (-221.6, -387.5), False),
    ((-212.9, -598.8), (-208.6, -579.4), False),
    ((-167.7, -376.7), (-152.6, -357.3), False),
]
STEP = {True: 2.75, False: 5.7}
EMPTY = 7            # one place in EMPTY stays free
SHIFTS = (0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5, 2.0, -2.0, 2.5, -2.5, 3.0, -3.0)   # metres off the row, tried in this order
LANE_ROOM = {True: 2.2, False: 0.95}   # from the carriageway's edge to a car's middle
LEAST = 450          # cars that must stand once the mouths, zebras and lanes have taken theirs

# Yards that are gardens.
LAWNS = [
    [(15.2, -786.2), (69.1, -801.3), (75.6, -792.7), (71.2, -781.9), (79.9, -753.9), (71.2, -732.3), (47.5, -732.3), (43.2, -758.2), (36.7, -779.7), (23.8, -773.3)],
    [(-71.1, -728.0), (-30.1, -753.9), (-23.6, -749.5), (-27.9, -736.6), (-43.0, -721.5), (-47.3, -730.1)],
    [(4.8, -646.9), (21.4, -644.9), (31.7, -632.4), (40.0, -617.9), (50.4, -605.5), (81.4, -613.8), (100.1, -626.2), (100.1, -609.6), (37.9, -582.7), (31.7, -576.5), (-5.6, -617.9), (-30.4, -642.8), (-22.1, -657.3), (-9.7, -651.1)],
    [(151.8, -591.0), (185.0, -599.3), (205.7, -591.0), (203.6, -555.8), (189.1, -551.7), (176.7, -568.2), (156.0, -572.4)],
    [(-10.9, -402.2), (2.0, -406.2), (31.8, -342.7), (11.9, -340.7), (7.9, -360.5)],
    [(269.9, -421.0), (296.8, -432.2), (319.2, -400.8), (301.3, -389.6), (287.8, -387.4)],
    [(209.3, -362.7), (236.2, -338.0), (265.4, -331.3), (274.4, -322.3), (269.9, -308.8), (249.7, -306.6), (211.5, -313.3), (186.9, -335.8)],
    [(355.1, -492.8), (370.8, -488.3), (391.0, -459.2), (422.4, -432.2), (440.4, -418.8), (433.7, -409.8), (400.0, -427.8), (384.3, -441.2), (368.6, -465.9), (355.1, -481.6)],
    [(440.4, -418.8), (460.6, -396.3), (451.6, -382.9), (424.7, -382.9), (420.2, -396.3)],
    [(480.8, -331.3), (498.7, -335.8), (501.0, -320.1), (489.7, -308.8), (478.5, -317.8)],
    [(133.6, -449.8), (143.5, -451.8), (163.4, -414.1), (153.5, -410.2)],
    [(211.0, -509.4), (226.9, -523.3), (234.8, -511.4), (238.8, -505.4), (215.0, -502.4)],
    [(292.4, -372.4), (308.3, -370.5), (306.3, -358.5), (294.4, -358.5)],
    [(326.2, -344.7), (342.0, -348.6), (359.9, -332.7), (361.9, -322.8), (350.0, -322.8)],
    [(303.2, -199.8), (326.9, -212.8), (335.5, -197.7), (322.6, -189.0), (311.8, -186.9)],
    [(372.2, -232.2), (387.2, -227.8), (408.8, -217.1), (434.7, -206.3), (441.1, -202.0), (423.9, -191.2), (402.3, -199.8), (395.9, -199.8), (387.2, -214.9), (370.0, -225.7)],
    [(208.3, -279.6), (240.6, -299.0), (257.9, -294.7), (275.1, -264.5), (255.7, -253.7), (225.5, -264.5)],
    [(402.3, -292.5), (419.6, -286.1), (432.5, -275.3), (426.1, -264.5), (408.8, -277.4)],
    [(531.7, -240.8), (559.7, -275.3), (581.3, -271.0), (577.0, -253.7), (542.5, -212.8), (529.5, -219.2)],
    [(-191.4, -370.2), (-180.6, -376.7), (-174.1, -368.1), (-187.1, -359.4)],
    # the yard behind Browarna's towers, mapped as one big playground
    [(-98.0, -922.8), (-84.2, -895.6), (-56.9, -909.3), (-62.9, -920.1), (-67.1, -927.7), (-71.9, -936.5)],
]
LAWN_TONE = "#5c7f3f"

# The nuns' garden between Tamka and Kruczkowskiego: ploughed strips and vegetable beds.
BEDS = [
    ("#8a7a68", [(192.5, -190.6), (205.6, -198.1), (225.2, -169.6), (215.2, -162.6)]),
    ("#8a7a68", [(178.6, -182.7), (183.8, -184.4), (203.9, -152.1), (197.8, -148.7)]),
    ("#83745f", [(170.4, -176.6), (174.2, -179.2), (196.0, -146.0), (190.8, -140.8)]),
    ("#8a7a68", [(224.0, -163.5), (228.3, -165.6), (255.4, -119.0), (250.2, -117.7)]),
    ("#7d7f56", [(217.0, -158.3), (220.5, -160.0), (240.6, -125.1), (237.1, -122.5)]),
    ("#83745f", [(189.6, -131.7), (196.2, -133.1), (211.7, -107.6), (205.6, -105.9)]),
    ("#93a04c", [(197.3, -135.2), (204.8, -137.3), (217.9, -109.4), (212.3, -106.9)]),
    ("#74853f", [(204.8, -145.7), (210.9, -147.8), (237.1, -104.1), (230.1, -99.8)]),
]

# School sports courts, from the top view: the court's outline as the map has it, then what lies round it.
LIPOWA_COURT = [(78.2, -693.9), (115.2, -713.2), (125.4, -694.0), (88.4, -674.6)]
SMULIKOWSKIEGO_FIELD = [(308.4, -267.9), (322.4, -281.6), (350.5, -253.6), (336.3, -239.7)]
TARTAN = "#a5483f"

# Where the view shows one closed canopy: the scan's trees are filled up on a loose grid.
WOODS = [
    [(-83.4, -426.0), (-59.5, -428.0), (-39.7, -410.2), (-15.9, -368.5), (-9.9, -346.6), (-21.8, -322.8), (-39.7, -340.7), (-47.6, -364.5), (-61.5, -388.3), (-81.4, -414.1)],
    [(-135.0, -475.7), (-119.1, -475.7), (-87.3, -447.9), (-81.4, -432.0), (-99.2, -432.0), (-121.1, -432.0), (-131.0, -449.8)],
    [(-172.7, -553.1), (-160.8, -553.1), (-140.9, -505.4), (-148.9, -461.8), (-164.7, -463.7), (-168.7, -509.4)],
    [(57.6, -420.1), (79.4, -408.2), (99.2, -420.1), (107.2, -400.2), (119.1, -370.5), (99.2, -372.4), (59.5, -380.4), (53.6, -400.2)],
    [(-105.2, -495.5), (-75.4, -491.5), (-71.5, -467.7), (-87.3, -479.6)],
    [(209.3, -362.7), (236.2, -338.0), (265.4, -331.3), (274.4, -322.3), (269.9, -308.8), (249.7, -306.6), (211.5, -313.3), (186.9, -335.8)],
    [(-194.0, -947.9), (-135.7, -973.8), (-101.2, -958.7), (-109.9, -924.2), (-146.5, -906.9), (-168.1, -900.5), (-187.5, -932.8)],
    [(36.7, -779.7), (69.1, -797.0), (75.6, -779.7), (77.7, -753.9), (69.1, -734.4), (49.7, -734.4)],
    [(208.3, -279.6), (240.6, -299.0), (257.9, -294.7), (275.1, -264.5), (255.7, -253.7), (225.5, -264.5)],
    [(-182.8, -564.3), (-161.2, -555.6), (-146.1, -508.2), (-137.5, -447.8), (-150.4, -460.8), (-167.7, -473.7), (-178.4, -508.2), (-187.1, -540.6)],
    # the nuns' garden: the belt inside its wall along Kruczkowskiego, and the groves between the beds
    [(189.9, -264.8), (212.6, -241.2), (230.1, -232.5), (252.8, -211.5), (275.5, -193.2), (294.7, -172.2), (314.8, -156.5), (308.6, -149.5), (287.7, -156.5), (266.7, -172.2), (252.8, -191.4), (237.1, -217.6), (214.4, -229.8), (195.2, -250.8)],
    [(207.4, -226.3), (224.8, -217.6), (240.6, -212.4), (241.4, -189.7), (228.3, -179.2), (216.1, -200.2), (205.6, -215.9)],
    [(243.2, -186.2), (252.8, -193.2), (270.2, -187.9), (286.0, -168.7), (280.7, -137.3), (270.2, -140.8), (266.7, -161.7), (249.3, -172.2)],
    [(238.8, -125.1), (266.7, -137.3), (270.2, -125.1), (238.8, -102.4)],
]
WOOD_STEP = 7.0
WOOD_ROOM = 4.6      # from a tree that stands there
TREES_KEY = "powisle_squares_trees"

# Trees in a line: (the line, metres between two, height, crown radius, least metres to another tree).
LINES = [
    # the hedges and fruit trees between the beds of the nuns' garden
    ([(184.3, -187.9), (202.1, -158.3)], 3.6, 4.2, 1.75, 2.6),
    ([(189.9, -191.4), (212.6, -163.1)], 3.6, 4.2, 1.75, 2.6),
    ([(207.4, -202.8), (225.2, -174.8)], 3.6, 4.2, 1.75, 2.6),
    ([(196.0, -224.3), (206.0, -206.8)], 3.6, 4.2, 1.75, 2.6),
    ([(221.7, -161.4), (242.3, -128.2)], 3.6, 4.2, 1.75, 2.6),
    ([(213.5, -156.5), (237.1, -107.6)], 3.6, 4.2, 1.75, 2.6),
    ([(201.8, -141.1), (223.1, -101.5)], 3.6, 4.2, 1.75, 2.6),
    ([(181.2, -166.6), (186.8, -157.4)], 3.6, 4.2, 1.75, 2.6),
    ([(164.6, -228.4), (182.1, -202.8)], 3.6, 4.2, 1.75, 2.6),
    ([(183.8, -198.8), (206.0, -205.0)], 3.6, 4.2, 1.75, 2.6),
    ([(185.6, -125.1), (195.5, -98.9)], 3.6, 4.2, 1.75, 2.6),
    ([(212.6, -205.4), (226.6, -179.2)], 3.6, 4.2, 1.75, 2.6),
    ([(160.2, -172.2), (165.5, -158.3), (181.2, -128.6)], 3.6, 4.2, 1.75, 2.6),
    ([(163.4, -158.3), (171.6, -137.3)], 3.6, 4.2, 1.75, 2.6),
    ([(240.6, -165.2), (252.8, -132.1)], 3.6, 4.2, 1.75, 2.6),
    # Dobra's east pavement, from Lipowa to Tamka, and the plot on Topiel and Leszczyńska
    ([(54.0, -873.0), (112.5, -776.5)], 7.5, 9.0, 3.6, 5.0),
    ([(138.0, -733.0), (153.0, -708.0)], 7.5, 9.0, 3.6, 5.0),
    ([(184.0, -654.0), (206.0, -614.0)], 7.5, 9.0, 3.6, 5.0),
    ([(-31.0, -639.5), (-3.5, -664.0)], 6.5, 8.0, 3.0, 4.5),
    ([(-18.0, -622.0), (-5.0, -609.0), (18.0, -625.0)], 6.5, 8.0, 3.0, 4.5),
]

# The plot on Topiel and Leszczyńska is dug up: the map's block there has no walls, but it threw a shadow.
# "none" (small_buildings.json's word for nothing there) leaves it out of the drawing: a slab 1 m high with
# no collider was a wall the car drove through (check_colliders.gd, kind T).
PLOT, PLOT_H, PLOT_KEY = (-8.9, -637.1), 1.0, "powisle_squares_plot"

WIDER, WIDER_FROM, WIDEST = 1.25, 2.0, 4.4
TALLER = 1.06


def _here(x, z):
    return BOX[0] < x < BOX[2] and BOX[1] < z < BOX[3]


def _present(out):
    return any(r.get("name") == "Browarna" for r in out.get("roads", []))


def _round_out(quad, by, steps=4):
    """The four corners (in ring order) moved out by `by` metres, round at the corners: a running track's outline."""
    cx, cz = sum(q[0] for q in quad) / 4, sum(q[1] for q in quad) / 4
    out = []
    for i, (x, z) in enumerate(quad):
        ends = []
        for (ax, az), (bx, bz) in ((quad[i - 1], (x, z)), ((x, z), quad[(i + 1) % 4])):
            nx, nz = bz - az, ax - bx
            size = math.hypot(nx, nz) * (1 if nx * (x - cx) + nz * (z - cz) > 0 else -1)
            ends.append((nx / size, nz / size))
        for k in range(steps + 1):
            nx = ends[0][0] + (ends[1][0] - ends[0][0]) * k / steps
            nz = ends[0][1] + (ends[1][1] - ends[0][1]) * k / steps
            size = math.hypot(nx, nz)
            out.append((round(x + nx / size * by, 2), round(z + nz / size * by, 2)))
    return out


def _court(quad, deep=5.2, half=2.6):
    """(the court's outline without the four places under the baskets, those four) along its two long sides."""
    a, b, c, d = quad
    out, keys = [], []
    for p, q, r in ((a, b, c), (c, d, a)):
        along, across = math.dist(p, q), math.dist(q, r)
        ux, uz = (q[0] - p[0]) / along, (q[1] - p[1]) / along
        vx, vz = (r[0] - q[0]) / across, (r[1] - q[1]) / across
        out.append(p)
        for share in (0.3, 0.7):
            key = []
            for u, v in ((-half, 0.0), (-half, deep), (half, deep), (half, 0.0)):
                t = along * share + u
                key.append((round(p[0] + ux * t + vx * v, 2), round(p[1] + uz * t + vz * v, 2)))
            out += key
            keys.append(key)
    return out, keys


def courts():
    """[kind, tone, outline]. `parking` and `garden` are the kinds drawn in one plain colour (a `playground`
    is a mosaic), and a garden lies 5 mm over a parking (map_builder SURFACE_LIFT)."""
    court, keys = _court(LIPOWA_COURT)
    return [
        ["parking", "#86a04c", _round_out(LIPOWA_COURT, 5.0)],
        ["garden", "#6da5a2", court],
        *(["garden", "#3c78b4", key] for key in keys),
        ["parking", TARTAN, [(92.0, -668.5), (99.3, -671.0), (107.9, -650.3), (99.0, -646.0)]],
        ["parking", TARTAN, _round_out(SMULIKOWSKIEGO_FIELD, 4.6)],
        ["garden", "#8fa763", SMULIKOWSKIEGO_FIELD],
        ["parking", TARTAN, [(322.6, -245.5), (332.4, -237.1), (316.1, -218.4), (306.1, -226.8)]],
        ["parking", TARTAN, [(297.4, -247.9), (310.9, -236.5), (304.0, -228.6), (290.8, -240.6)]],
    ]


def surfaces():
    return [{"k": "garden", "p": [v for q in lawn for v in q], "tone": LAWN_TONE, TAG: 1} for lawn in LAWNS] \
        + [{"k": "garden", "p": [v for q in bed for v in q], "tone": tone, TAG: 1} for tone, bed in BEDS] \
        + [{"k": kind, "p": [v for q in ring for v in q], "tone": tone, TAG: 1} for kind, tone, ring in courts()]


def _wood_rows(out):
    """[[x, z, height, crown radius, crown base, 0], ...]: the trees missing in WOODS."""
    from bake_osm import point_in_poly
    from object_audit import World
    world = World(out)
    t = out["trees3d"]
    have = [(t[i], t[i + 1]) for i in range(0, len(t) - 5, 6) if _here(t[i], t[i + 1])]
    walks = [list(zip(p["p"][::2], p["p"][1::2])) for p in out["paths"] if _here(p["p"][0], p["p"][1])]
    rows = []
    for wood in WOODS:
        x0, z0 = min(q[0] for q in wood), min(q[1] for q in wood)
        for i in range(int((max(q[0] for q in wood) - x0) / WOOD_STEP) + 1):
            for j in range(int((max(q[1] for q in wood) - z0) / WOOD_STEP) + 1):
                n = (i * 7 + j * 13) % 11
                x = round(x0 + (i + (j % 2) * 0.5) * WOOD_STEP + n * 0.27 - 1.4, 1)
                z = round(z0 + j * WOOD_STEP + (n * 5 % 11) * 0.27 - 1.4, 1)
                if not point_in_poly(x, z, wood) or world.lane_gap((x, z))[0] < 2.5 or world.in_building((x, z)) \
                        or world.in_water((x, z)) or any(math.dist((x, z), h) < WOOD_ROOM for h in have) \
                        or any(world.in_building((x + dx, z + dz)) for dx, dz in ((3, 0), (-3, 0), (0, 3), (0, -3))) \
                        or any(_off(walk, x, z) < 2.0 for walk in walks):
                    continue
                have.append((x, z))
                h = 9.0 + n * 0.6
                rows.append([x, z, round(h, 1), round(3.0 + n * 0.13, 2), round(h * 0.3, 1), 0])
    for line, step, tall, wide, room in LINES:
        for k, (x, z) in enumerate(_along(line, step)):
            if world.lane_gap((x, z))[0] < 2.2 or world.in_building((x, z), 1.5) or any(math.dist((x, z), h) < room for h in have) \
                    or any(_off(walk, x, z) < 0.9 for walk in walks):
                continue
            have.append((x, z))
            h = tall * (0.88 + (k * 5 % 7) * 0.04)
            rows.append([x, z, round(h, 1), round(wide * (0.9 + (k * 3 % 5) * 0.05), 2), round(h * 0.3, 1), 0])
    return rows


def _along(line, step):
    """Points every `step` metres along the polyline."""
    for (ax, az), (bx, bz) in zip(line, line[1:]):
        size = math.dist((ax, az), (bx, bz))
        for k in range(int(size / step) + 1):
            yield round(ax + (bx - ax) * k * step / size, 1), round(az + (bz - az) * k * step / size, 1)


def _plot(out):
    """The map's block on the dug-up plot."""
    return next((b for b in out["buildings"] if any(math.dist(PLOT, (b["p"][i], b["p"][i + 1])) < 0.3
                 for i in range(0, len(b["p"]), 2)) and len(b["p"]) == 38), None)


def _off(line, x, z):
    """Metres from (x, z) to the polyline."""
    best = 1e9
    for (ax, az), (bx, bz) in zip(line, line[1:]):
        dx, dz = bx - ax, bz - az
        k = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz or 1.0)))
        best = min(best, math.hypot(x - ax - dx * k, z - az - dz * k))
    return best


def _plant(out):
    """The missing trees, before the ones that other passes keep last (powstancow_square's, deska_ground's)."""
    import powstancow_square
    t, crowns = out["trees3d"], out["trees3d_crown"]
    rows = _wood_rows(out)
    last = {(round(x, 2), round(z, 2)) for key in (powstancow_square.TREES_KEY, "deska_trees")
            for x, z in out.get(key, [])}
    at = next((i // 6 for i in range(0, len(t), 6) if (round(t[i], 2), round(t[i + 1], 2)) in last), len(crowns))
    t[at * 6:at * 6] = [v for row in rows for v in row]
    crowns[at:at] = [100] * len(rows)
    out[TREES_KEY] = [r[:2] for r in rows]


def _others(out):
    p = out.get("parked", [])
    own = {tuple(c) for c in out.get(CARS_KEY, [])}
    return [tuple(p[i:i + 3]) for i in range(0, len(p) - 3, 4) if _here(p[i], p[i + 1]) and (p[i], p[i + 1]) not in own]


# A lying e-scooter or a parcel locker of the street pois stands here (check_pois.py Q4): the place stays empty.
POI_HERE = {(-140.01, -524.46), (386.5, -373.9), (487.5, -405.3)}


def car_rows(out):
    """[[x, z, yaw, paint], ...] of every row; a place in a lane, a house, a zebra or another car stays empty."""
    from florian_ground import yaw_along
    from object_audit import World
    from deska_ground import _boxes_meet
    from polin_ground import _by_junction, _crossed
    import parked_thin
    world = World(out)
    lanes = parked_thin.Lanes(out)
    near = {"paths": [p for p in out.get("paths", []) if _here(p["p"][0], p["p"][1])]}
    others = _others(out)
    trees = out["trees3d"]
    trunks = [(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6) if _here(trees[i], trees[i + 1])]
    cars = []
    number = 0

    def free(car, nose):
        spot = car[:2]
        return not (world.lane_gap(spot)[0] < LANE_ROOM[nose] or parked_thin.in_lane(lanes, car)
                    or world.in_building(spot, 0.5) or world.in_water(spot) or _crossed(near, car)
                    or any(math.dist(spot, t) < (1.9 if nose else 1.4) for t in trunks)
                    or any(math.dist(spot, c[:2]) < 2.3 or math.dist(spot, c[:2]) < 6.0 and _boxes_meet(car, c[:3])
                           for c in others + cars)
                    or _by_junction(lanes, car))

    for a, b, nose in ROWS:
        far = math.dist(a, b)
        ux, uz = (b[0] - a[0]) / far, (b[1] - a[1]) / far
        n = max(1, int(far // STEP[nose]))
        for k in range(n + 1):
            number += 1
            if number % EMPTY == 3:
                continue
            for shift in SHIFTS:
                x = round(a[0] + ux * far * k / n - uz * shift, 2)
                z = round(a[1] + uz * far * k / n + ux * shift, 2)
                turn = -1.0 if number % 4 == 1 else 1.0
                car = (x, z, yaw_along(-uz * turn, ux * turn) if nose else yaw_along(ux * turn, uz * turn))
                if free(car, nose):
                    cars.append([x, z, car[2], (number * 7 + number // 5) % 10])
                    break
    # A row that would pinch the lane goes by the city's own rule (parked_thin).
    parked = out["parked"]
    first = len(parked) // 4
    while True:
        drop = parked_thin.plan(dict(out, parked=parked + [v for c in cars for v in c]))[0]
        keep = [c for i, c in enumerate(cars) if first + i not in drop]
        if len(keep) == len(cars):
            return [c for c in cars if (c[0], c[1]) not in POI_HERE]
        cars = keep


def _undo(out):
    """The map without this pass's surfaces, cars and wider crowns."""
    from polin_ground import _take_out
    out["surfaces"] = [s for s in out.get("surfaces", []) if not s.get(TAG)]
    trees, gone = _take_out(out["trees3d"], 6, out.pop(TREES_KEY, []))
    out["trees3d"] = trees
    out["trees3d_crown"] = [c for i, c in enumerate(out["trees3d_crown"]) if i not in gone]
    was = {(x, z): (h, r) for x, z, h, r in out.pop(GROWN_KEY, [])}
    for i in range(0, len(trees) - 5, 6):
        if (trees[i], trees[i + 1]) in was:
            trees[i + 2], trees[i + 3] = was[(trees[i], trees[i + 1])]
    plot = _plot(out)
    if plot and PLOT_KEY in out:
        plot["h"] = out.pop(PLOT_KEY)
        plot.pop("u", None)
    out["parked"], _gone = _take_out(out.get("parked", []), 4, out.pop(CARS_KEY, []))


def apply(out):
    """Puts this pass in (its old items out first); returns a one-line summary. A map without the
    place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return STAMP + ": the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return STAMP + ": already in place"
    _undo(out)
    from bake_osm import point_in_poly
    from powisle_ground import TREE_BOX   # that pass sizes the trees by the viaduct itself
    from varso_lot import LOTS
    out["surfaces"] += surfaces()
    trees = out["trees3d"]
    bx0, bx1, bz0, bz1 = TREE_BOX
    grown = []
    for i in range(0, len(trees) - 5, 6):
        x, z, h, r = trees[i:i + 4]
        if _here(x, z) and not (bx0 < x < bx1 and bz0 < z < bz1) and WIDER_FROM <= r < WIDEST:
            grown.append([x, z, h, r])
            trees[i + 2], trees[i + 3] = round(h * TALLER, 2), round(min(r * WIDER, WIDEST), 2)
    out[GROWN_KEY] = grown
    plot = _plot(out)
    if plot:
        out[PLOT_KEY], plot["h"], plot["u"] = plot["h"], PLOT_H, "none"
    _plant(out)
    cars = car_rows(out)
    parked = out["parked"]
    at = len(parked)   # before the cars varso_lot puts last, as florian_ground does (lots.json numbers the rows)
    while at and any(point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    out["parked"] = parked[:at] + [v for c in cars for v in c] + parked[at:]
    out[CARS_KEY] = [c[:2] for c in cars]
    out[STAMP] = VERSION
    return f"{STAMP}: {len(cars)} parked cars, {len(LAWNS)} garden yards, {len(BEDS)} beds, {len(courts())} court surfaces, {len(out[TREES_KEY])} new trees, " \
        f"{len(grown)} wider ones"


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if [s for s in out["surfaces"] if s.get(TAG)] != surfaces():
        return "a garden yard is missing, doubled or changed"
    plot = _plot(out)
    if plot is None or plot["h"] != PLOT_H or plot.get("u") != "none":
        return "the dug-up plot on Topiel is a tower again"
    trees = out["trees3d"]
    if len(out["trees3d_crown"]) * 6 != len(trees):
        return "trees3d and trees3d_crown are out of step"
    stand = {(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6)}
    if any(tuple(t) not in stand for t in out.get(TREES_KEY, [])):
        return "a tree is missing"
    from deska_ground import _boxes_meet
    from object_audit import World
    parked = out["parked"]
    cars = [tuple(parked[i:i + 3]) for i in range(0, len(parked) - 3, 4) if _here(parked[i], parked[i + 1])]
    mine = {tuple(c) for c in out.get(CARS_KEY, [])}
    if len(mine) < LEAST or not mine <= {c[:2] for c in cars}:
        return f"parked cars are missing ({len(mine)} of at least {LEAST})"
    world = World(out)
    for i, a in enumerate(cars):
        if a[:2] not in mine:
            continue
        if world.in_building(a[:2], 0.5) or world.lane_gap(a[:2])[0] < 0.8:
            return f"the parked car at ({a[0]}, {a[1]}) stands in a building or a lane"
        for j, b in enumerate(cars):
            if i != j and math.dist(a[:2], b[:2]) < 5.0 and _boxes_meet(a, b):
                return f"the parked cars at ({a[0]}, {a[1]}) and ({b[0]}, {b[1]}) overlap"
    return None


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    path = args[0] if args else MAP
    with open(path, encoding="utf-8") as f:
        out = json.load(f)
    if "--check" in argv:
        err = check(out)
        print(f"{STAMP}: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    err = check(out)
    if err:
        print(f"{STAMP}: " + err)
        return 1
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
