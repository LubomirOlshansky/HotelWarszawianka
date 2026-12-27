#!/usr/bin/env python3
"""The ground of western Wola: Okopowa and Chłodna, the Uprising Museum, 19. Dzielnica, Rondo Daszyńskiego, Towarowa 22.

    python3 -I tools/wola_west_ground.py [game/map/centrum.json] [--dry]   (rewrites the map in place)
    python3 -I tools/wola_west_ground.py --check [game/map/centrum.json]   (exit 1 unless applied and sound)

Evidence (the 3D view from above, dated street photos of 2023 to 2026; local refs only): the streets
and yards between the towers are full of parked cars, coaches' bays by the museum included, the
yards of the blocks are lawns under trees, and the estate's squares have beds and rows of young
trees; the game had bare grey ground and a few cars.

What this does on the finished map data (bake_osm.py calls `apply(out)`; also a command line tool
for a baked map), every surface tagged TAG so a second run first takes out its own:
- FIELDS: lawns, beds and paved fields, each with its kind and tone;
- ROWS: parked cars (CARS_KEY keeps them), nose-in or along, wherever the 3D view shows a row;
- TREES: the trees the 2018 scan lacks (TREES_KEY), a row's own spacing kept;
- GONE: the scan's trees inside the new stepped houses (GONE_KEY keeps them);
- BINS, LAMPS: the estate's litter bins and lamps (BINS_KEY, LAMPS_KEY);
- WIDER: the scan's crowns widened to today's (GROWN_KEY keeps the scan's sizes).
Standard library only, deterministic. Then run bake_lights.py, bake_lots.py, bake_sectors.py and bake_city.gd.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
MAP = os.path.join(os.path.dirname(HERE), "game", "map", "centrum.json")
STAMP = "wola_west_ground"
VERSION = 1
TAG = "wola_west"
CARS_KEY = "wola_west_cars"
TREES_KEY = "wola_west_trees"
GROWN_KEY = "wola_west_grown"
GONE_KEY = "wola_west_gone"
BINS_KEY = "wola_west_bins"
LAMPS_KEY = "wola_west_lamps"
BOX = (-3136.0, -420.0, -2320.0, 960.0)

NOSE, ALONG = 0, 1
# Lawns, beds and paved fields: kind, tone, outline.
LAWN = "#8fbd58"
FIELDS = [
    # under the trees round the three point blocks on Chłodna
    ("garden", LAWN, [(-3130.0, -145.6), (-3044.0, -152.4), (-3047.5, -142.2), (-3075.7, -133.2), (-3110.8, -125.3), (-3130.0, -122.0)]),
    ("garden", LAWN, [(-3074.6, -131.0), (-3047.5, -137.7), (-3043.0, -112.8), (-3070.8, -105.0)]),
    # beside the white block on Przyokopowa
    ("garden", LAWN, [(-3044.0, 27.0), (-3035.6, 25.0), (-3027.0, 62.4), (-3037.5, 64.3)]),
    ("garden", LAWN, [(-3070.0, 41.3), (-3065.3, 39.4), (-3057.6, 72.0), (-3065.0, 74.0)]),
    # the yards of Ogrodowa and of the corner house on Grzybowska
    ("garden", LAWN, [(-2861.0, -271.0), (-2838.0, -271.0), (-2833.0, -235.0), (-2855.0, -233.0)]),
    ("garden", LAWN, [(-2942.0, 56.6), (-2929.5, 55.7), (-2925.7, 73.8), (-2944.8, 79.6)]),
    # the stepped houses by NOHO: a lawn in each open court and a strip along the north side
    ("garden", LAWN, [(-2953.5, 721.0), (-2927.5, 712.0), (-2923.0, 725.0), (-2949.0, 734.0)]),
    ("garden", LAWN, [(-2864.0, 689.5), (-2836.5, 680.0), (-2832.5, 691.0), (-2860.0, 700.5)]),
    ("garden", LAWN, [(-3019.5, 752.5), (-3005.0, 742.0), (-2999.0, 749.5), (-3010.0, 763.0), (-3020.5, 764.5)]),
    ("garden", LAWN, [(-2981.5, 700.0), (-2916.5, 677.2), (-2915.8, 679.2), (-2980.8, 702.0)]),
    # the thicket on the corner of Przyokopowa and Grzybowska
    ("garden", "#6d9443", [(-2999.0, 71.0), (-2975.0, 71.0), (-2973.0, 97.0), (-2999.0, 98.0)]),
]

# Rows of parked cars: nose-in or along the row, the middles of its first and last car.
ROWS = [
    # Jaktorowska and the yards west of the museum
    (NOSE, (-3134.0, -8.8), (-3092.0, -18.9)), (ALONG, (-3115.0, -22.7), (-3088.0, -28.5)),
    (NOSE, (-3006.0, -45.7), (-2952.5, -51.4)), (NOSE, (-2977.3, -23.7), (-2974.4, -4.6)),
    (NOSE, (-2963.0, -23.7), (-2963.9, -14.0)), (NOSE, (-2994.5, -24.6), (-2988.8, -4.6)),
    (NOSE, (-2937.0, 18.4), (-2923.8, 16.5)), (NOSE, (-2931.5, 37.5), (-2920.0, 41.3)),
    (NOSE, (-2901.8, 42.3), (-2894.1, 72.0)),
    # Grzybowska and Przyokopowa by the museum: cars on one side, the coaches' side on the other
    (NOSE, (-2953.4, 100.6), (-2901.8, 86.3)), (ALONG, (-2947.7, 109.2), (-2899.0, 98.7)),
    (ALONG, (-3055.7, 137.0), (-3002.0, 125.5)),
    (ALONG, (-2969.7, 52.8), (-2972.5, 106.3)), (ALONG, (-2961.0, 53.0), (-2963.0, 93.0)),
    (ALONG, (-2970.0, 138.8), (-2967.7, 198.0)), (ALONG, (-2967.6, 210.0), (-2965.5, 277.7)),
    (ALONG, (-2960.5, 158.0), (-2956.7, 255.7)),
    (ALONG, (-2952.5, 318.0), (-2947.0, 401.0)), (ALONG, (-2960.0, 417.8), (-2957.0, 436.0)),
    # Karolkowa, Hrubieszowska and the streets behind them
    (ALONG, (-3096.3, 222.0), (-3089.6, 255.7)), (ALONG, (-3074.4, 284.4), (-3069.3, 321.5)),
    (NOSE, (-3039.8, 335.0), (-2992.5, 327.4)), (NOSE, (-3028.0, 344.0), (-2987.5, 338.4)),
    (ALONG, (-3078.6, 252.3), (-3038.0, 247.3)), (ALONG, (-3126.7, 362.0), (-3115.0, 436.0)),
    (ALONG, (-3102.0, 444.0), (-3065.0, 434.6)),
    # 19. Dzielnica: the inner streets between the tree beds, Siedmiogrodzka, Kolejowa
    (NOSE, (-3044.7, 830.0), (-2993.0, 792.5)), (NOSE, (-3038.0, 838.8), (-2983.0, 801.8)),
    (NOSE, (-2954.0, 774.5), (-2897.0, 754.3)), (NOSE, (-2951.6, 785.5), (-2893.5, 765.2)),
    (NOSE, (-2849.0, 737.0), (-2806.3, 722.2)), (NOSE, (-2846.0, 747.2), (-2802.7, 732.2)),
    (NOSE, (-2776.0, 711.2), (-2737.6, 698.0)), (NOSE, (-2772.4, 722.1), (-2737.6, 709.6)),
    (NOSE, (-2833.7, 855.0), (-2829.5, 870.3)),
    (ALONG, (-2892.9, 546.0), (-2884.5, 593.9)),
    (ALONG, (-2981.8, 928.2), (-2924.9, 909.4)),
    (ALONG, (-2871.3, 890.1), (-2854.5, 885.9)),
    # the yard west of Rondo Daszyńskiego and the lane east of it
    (NOSE, (-2820.7, 296.0), (-2818.0, 326.5)), (NOSE, (-2817.0, 326.5), (-2812.6, 375.0)),
    (NOSE, (-2585.0, 448.8), (-2540.0, 427.2)),
    # Karolkowa, its car park and the lot behind the new blocks
    (NOSE, (-3072.7, 732.0), (-3073.3, 743.0)), (NOSE, (-3062.4, 723.7), (-3058.5, 740.5)),
    (NOSE, (-3071.4, 751.5), (-3059.8, 750.2)), (NOSE, (-3079.8, 766.4), (-3062.4, 761.2)),
    (ALONG, (-3110.8, 572.6), (-3106.0, 601.0)), (ALONG, (-3101.0, 572.0), (-3099.8, 587.0)),
    # the west end of Wolska, nose-in on both sides
    (NOSE, (-3130.0, -164.6), (-3000.0, -177.6)), (NOSE, (-3130.0, -151.4), (-3052.0, -159.4)),
    # Chłodna, Ogrodowa and the car park on the corner of Okopowa
    (NOSE, (-2876.8, -200.0), (-2838.3, -209.0)), (NOSE, (-2812.3, -215.7), (-2754.7, -229.3)),
    (NOSE, (-2732.0, -220.0), (-2705.0, -226.0)), (NOSE, (-2915.2, -176.0), (-2890.3, -181.8)),
    (NOSE, (-2870.0, -187.5), (-2804.4, -203.3)),
    (NOSE, (-2933.3, -255.3), (-2931.0, -226.0)), (NOSE, (-2909.6, -244.0), (-2900.5, -223.6)),
    (NOSE, (-2851.9, -349.0), (-2790.9, -362.7)), (ALONG, (-2885.8, -334.4), (-2849.6, -341.0)),
    (NOSE, (-3055.4, -370.6), (-3046.4, -339.0)), (ALONG, (-2962.7, -153.6), (-2956.0, -99.3)),
    # before the tower on Chłodna, and the works' yard
    (NOSE, (-2866.6, -176.0), (-2864.3, -165.0)), (NOSE, (-2917.5, -151.3), (-2881.0, -152.4)),
    (NOSE, (-2911.0, -140.0), (-2890.0, -140.0)), (NOSE, (-2829.3, -85.7), (-2781.8, -97.0)),
]

# (x, z, height, crown radius, crown base, kind): the estate's beds first, then the yards, squares and verges
TREES = [
    (-2949.0, 727.0, 5.5, 1.6, 1.8, 0), (-2941.0, 723.5, 5.0, 1.5, 1.6, 0), (-2932.0, 716.5, 5.6, 1.6, 1.8, 0),
    (-2859.0, 694.0, 5.2, 1.5, 1.7, 0), (-2850.0, 690.5, 5.6, 1.6, 1.8, 0), (-2840.0, 683.5, 5.0, 1.5, 1.6, 0),
    (-3014.0, 754.0, 5.4, 1.6, 1.7, 0), (-3006.5, 748.0, 5.0, 1.5, 1.6, 0),
    (-2740.6, 750.6, 4.0, 1.2, 1.3, 0), (-2766.9, 729.7, 4.7, 1.4, 1.5, 0),
    (-2760.2, 730.3, 4.5, 1.3, 1.4, 0), (-2782.6, 735.1, 5.7, 1.7, 1.8, 0),
    (-2761.9, 755.4, 4.1, 1.2, 1.3, 0), (-2772.9, 753.1, 5.3, 1.5, 1.7, 0),
    (-2936.1, 900.7, 5.8, 1.7, 1.9, 0), (-2939.4, 892.0, 4.7, 1.4, 1.5, 0),
    (-2943.5, 877.3, 4.0, 1.2, 1.3, 0), (-2938.0, 895.9, 5.1, 1.5, 1.6, 0),
    (-2942.0, 883.9, 4.1, 1.2, 1.3, 0), (-2945.5, 871.2, 5.2, 1.5, 1.7, 0),
    (-2752.9, 863.7, 3.8, 1.1, 1.2, 0), (-2785.0, 878.1, 5.1, 1.5, 1.6, 0),
    (-2759.1, 868.6, 4.9, 1.4, 1.6, 0), (-2768.5, 896.6, 4.3, 1.2, 1.4, 0),
    (-2795.1, 888.2, 5.4, 1.6, 1.7, 0), (-2780.1, 891.8, 5.9, 1.7, 1.9, 0),
    (-2805.9, 701.4, 6.2, 1.8, 2.0, 0), (-2802.7, 708.6, 5.4, 1.6, 1.7, 0),
    (-2801.9, 699.1, 3.8, 1.1, 1.2, 0), (-2799.6, 705.8, 4.2, 1.2, 1.3, 0),
    (-2789.9, 701.3, 4.8, 1.4, 1.5, 0), (-2795.5, 687.3, 5.6, 1.6, 1.8, 0),
    (-2793.8, 695.4, 5.4, 1.6, 1.7, 0), (-2793.9, 684.0, 5.2, 1.5, 1.7, 0),
    (-2789.6, 695.7, 5.5, 1.6, 1.8, 0), (-2817.5, 900.6, 4.5, 1.3, 1.4, 0),
    (-2812.2, 903.2, 4.5, 1.3, 1.4, 0), (-2814.2, 893.9, 4.3, 1.2, 1.4, 0),
    (-2815.0, 906.3, 5.1, 1.5, 1.6, 0), (-2810.7, 898.6, 5.8, 1.7, 1.9, 0),
    (-2846.6, 882.7, 4.9, 1.4, 1.6, 0), (-2729.0, 821.8, 6.0, 1.7, 1.9, 0),
    (-2723.0, 801.8, 6.3, 1.8, 2.0, 0), (-2740.3, 809.1, 5.9, 1.7, 1.9, 0),
    (-2738.6, 825.4, 4.3, 1.2, 1.4, 0), (-2734.9, 803.5, 3.9, 1.1, 1.2, 0),
    (-2724.1, 836.5, 4.4, 1.3, 1.4, 0), (-2725.1, 790.1, 4.5, 1.3, 1.4, 0),
    (-2719.3, 786.8, 4.3, 1.2, 1.4, 0), (-2781.6, 798.0, 4.7, 1.4, 1.5, 0),
    (-2771.9, 795.4, 4.8, 1.4, 1.5, 0), (-2758.5, 790.9, 4.8, 1.4, 1.5, 0),
    (-2791.1, 801.0, 5.0, 1.4, 1.6, 0), (-2794.9, 806.0, 4.0, 1.2, 1.3, 0),
    (-2803.8, 805.9, 3.9, 1.1, 1.2, 0), (-2800.4, 804.5, 5.6, 1.6, 1.8, 0),
    (-2814.9, 814.2, 6.2, 1.8, 2.0, 0), (-2823.2, 812.5, 5.0, 1.4, 1.6, 0),
    (-2833.0, 819.6, 6.2, 1.8, 2.0, 0), (-2821.9, 823.9, 4.8, 1.4, 1.5, 0),
    (-2815.9, 821.5, 6.1, 1.8, 2.0, 0), (-2799.8, 816.4, 4.9, 1.4, 1.6, 0),
    (-2804.6, 817.9, 5.1, 1.5, 1.6, 0), (-2739.6, 843.7, 4.6, 1.3, 1.5, 0),
    (-2852.1, 811.1, 4.3, 1.2, 1.4, 0), (-2845.8, 824.2, 4.8, 1.4, 1.5, 0),
    (-2839.1, 840.2, 5.9, 1.7, 1.9, 0), (-2841.0, 831.3, 5.2, 1.5, 1.7, 0),
    (-2838.5, 849.3, 6.4, 1.9, 2.0, 0), (-2828.1, 868.2, 5.8, 1.7, 1.9, 0),
    (-2834.6, 850.9, 6.2, 1.8, 2.0, 0), (-2822.2, 874.5, 6.3, 1.8, 2.0, 0),
    (-2781.6, 858.6, 6.1, 1.8, 2.0, 0), (-2787.1, 860.6, 6.1, 1.8, 2.0, 0),
    (-2799.7, 865.0, 6.4, 1.9, 2.0, 0), (-2812.9, 869.6, 4.5, 1.3, 1.4, 0),
    (-2760.0, 851.1, 4.7, 1.4, 1.5, 0), (-2815.7, 802.6, 5.9, 1.7, 1.9, 0),
    (-2819.3, 802.8, 4.7, 1.4, 1.5, 0), (-2858.1, 766.5, 5.2, 1.5, 1.7, 0),
    (-2856.0, 772.5, 5.6, 1.6, 1.8, 0), (-2865.3, 776.4, 5.5, 1.6, 1.8, 0),
    (-2866.2, 770.8, 4.2, 1.2, 1.3, 0), (-2849.7, 791.6, 5.0, 1.4, 1.6, 0),
    (-2859.1, 792.4, 5.6, 1.6, 1.8, 0), (-2855.3, 791.5, 5.8, 1.7, 1.9, 0),
    (-2846.4, 800.8, 6.1, 1.8, 2.0, 0), (-2855.5, 801.7, 5.4, 1.6, 1.7, 0),
    (-2855.0, 805.7, 4.0, 1.2, 1.3, 0), (-2853.7, 872.1, 4.8, 1.4, 1.5, 0),
    (-2850.5, 875.4, 5.3, 1.5, 1.7, 0), (-2856.2, 863.2, 5.7, 1.7, 1.8, 0),
    (-2850.5, 865.3, 5.4, 1.6, 1.7, 0), (-2845.3, 874.9, 6.4, 1.9, 2.0, 0),
    (-2848.5, 858.6, 5.1, 1.5, 1.6, 0), (-2847.3, 863.1, 6.1, 1.8, 2.0, 0),
    (-2860.2, 852.2, 5.2, 1.5, 1.7, 0), (-2853.8, 851.8, 5.3, 1.5, 1.7, 0),
    (-2849.9, 850.3, 5.1, 1.5, 1.6, 0), (-2864.2, 841.6, 4.0, 1.2, 1.3, 0),
    (-2859.4, 836.3, 4.1, 1.2, 1.3, 0), (-2856.1, 834.1, 6.0, 1.7, 1.9, 0),
    (-2859.0, 829.6, 6.4, 1.9, 2.0, 0), (-2867.2, 816.0, 6.2, 1.8, 2.0, 0),
    (-2866.8, 832.3, 5.8, 1.7, 1.9, 0), (-2871.6, 800.9, 4.1, 1.2, 1.3, 0),
    (-2865.1, 809.9, 6.2, 1.8, 2.0, 0), (-2870.6, 806.7, 3.9, 1.1, 1.2, 0),
    (-2880.9, 775.3, 4.2, 1.2, 1.3, 0), (-2880.1, 769.9, 5.4, 1.6, 1.7, 0),
    (-2878.1, 783.7, 4.6, 1.3, 1.5, 0), (-2897.3, 818.1, 5.7, 1.7, 1.8, 0),
    (-2912.3, 831.6, 3.8, 1.1, 1.2, 0), (-2892.9, 828.1, 5.7, 1.7, 1.8, 0),
    (-2886.7, 821.8, 6.4, 1.9, 2.0, 0), (-2915.7, 835.7, 5.8, 1.7, 1.9, 0),
    (-2927.8, 840.1, 5.4, 1.6, 1.7, 0), (-2875.9, 823.4, 5.1, 1.5, 1.6, 0),
    (-2907.3, 842.7, 3.8, 1.1, 1.2, 0), (-2891.4, 818.3, 5.1, 1.5, 1.6, 0),
    (-2912.9, 844.2, 5.6, 1.6, 1.8, 0), (-2938.4, 878.6, 5.0, 1.4, 1.6, 0),
    (-2928.3, 895.5, 4.2, 1.2, 1.3, 0), (-2945.3, 859.6, 5.1, 1.5, 1.6, 0),
    (-2924.8, 890.3, 6.0, 1.7, 1.9, 0), (-2932.0, 891.1, 5.0, 1.4, 1.6, 0),
    (-2931.8, 876.2, 4.6, 1.3, 1.5, 0), (-2938.1, 844.6, 6.4, 1.9, 2.0, 0),
    (-2934.0, 844.1, 4.7, 1.4, 1.5, 0), (-2956.2, 841.8, 5.4, 1.6, 1.7, 0),
    (-2954.7, 847.2, 4.4, 1.3, 1.4, 0), (-2959.8, 833.1, 5.8, 1.7, 1.9, 0),
    (-2963.0, 824.3, 5.2, 1.5, 1.7, 0), (-2967.9, 811.6, 4.2, 1.2, 1.3, 0),
    (-2966.2, 815.2, 5.9, 1.7, 1.9, 0), (-2953.9, 805.6, 5.6, 1.6, 1.8, 0),
    (-2949.5, 811.1, 6.2, 1.8, 2.0, 0), (-2945.3, 810.4, 4.0, 1.2, 1.3, 0),
    (-2951.8, 799.3, 4.0, 1.2, 1.3, 0), (-2955.3, 893.5, 6.2, 1.8, 2.0, 0),
    (-2955.7, 886.8, 5.8, 1.7, 1.9, 0), (-2951.4, 887.6, 3.9, 1.1, 1.2, 0),
    (-2949.2, 884.2, 4.2, 1.2, 1.3, 0), (-2958.2, 897.4, 4.6, 1.3, 1.5, 0),
    (-2892.3, 898.7, 4.0, 1.2, 1.3, 0), (-2897.9, 900.3, 4.3, 1.2, 1.4, 0),
    (-2974.6, 807.9, 5.6, 1.6, 1.8, 0), (-2978.2, 807.4, 6.1, 1.8, 2.0, 0),
    (-2981.9, 815.9, 4.5, 1.3, 1.4, 0), (-2971.7, 816.5, 4.6, 1.3, 1.5, 0),
    (-2991.3, 817.5, 6.1, 1.8, 2.0, 0), (-2996.2, 820.1, 5.0, 1.4, 1.6, 0),
    (-3005.0, 814.1, 5.8, 1.7, 1.9, 0), (-2979.5, 798.7, 4.6, 1.3, 1.5, 0),
    (-2993.7, 826.8, 5.5, 1.6, 1.8, 0), (-3007.1, 831.9, 5.6, 1.6, 1.8, 0),
    (-2877.0, 730.8, 4.4, 1.3, 1.4, 0), (-2883.1, 726.9, 4.6, 1.3, 1.5, 0),
    (-2881.2, 732.2, 5.5, 1.6, 1.8, 0), (-2878.5, 727.0, 5.2, 1.5, 1.7, 0),
    (-2838.6, 699.6, 4.6, 1.3, 1.5, 0), (-2829.7, 697.7, 6.3, 1.8, 2.0, 0),
    (-2856.6, 709.6, 4.6, 1.3, 1.5, 0), (-2848.2, 704.6, 5.4, 1.6, 1.7, 0),
    (-2824.8, 695.5, 4.0, 1.2, 1.3, 0), (-2861.1, 710.6, 5.0, 1.4, 1.6, 0),
    (-2824.6, 894.8, 6.1, 1.8, 2.0, 0), (-2838.7, 905.5, 6.1, 1.8, 2.0, 0),
    (-2968.9, 763.9, 6.4, 1.9, 2.0, 0), (-2966.0, 766.5, 5.4, 1.6, 1.7, 0),
    (-2980.1, 774.4, 4.0, 1.2, 1.3, 0), (-2981.6, 766.4, 5.4, 1.6, 1.7, 0),
    (-2893.6, 735.6, 5.6, 1.6, 1.8, 0), (-2891.9, 743.6, 5.8, 1.7, 1.9, 0),
    (-2893.3, 731.8, 5.9, 1.7, 1.9, 0), (-2897.2, 729.1, 4.9, 1.4, 1.6, 0), (-2846.0, 584.0, 5, 1.5, 1.6, 0),
    (-2852.0, 592.0, 5.5, 1.6, 1.8, 0), (-2845.0, 599.0, 5, 1.5, 1.6, 0), (-2842.0, 589.0, 4.5, 1.3, 1.4, 0),
    (-3029.5, -48.0, 16, 2.4, 5.1, 0), (-2962.0, 24.0, 9, 3, 2.9, 0), (-2958.0, -39.0, 9, 2.6, 2.9, 0),
    (-2992.0, 78.0, 8, 2.6, 2.6, 0), (-2985.0, 88.0, 8, 2.8, 2.6, 0), (-2979.0, 80.0, 9, 2.8, 2.9, 0),
    (-2995.0, 92.0, 8, 2.6, 2.6, 0), (-2988.0, 72.0, 7, 2.4, 2.2, 0), (-2997.0, 84.0, 7, 2.4, 2.2, 0),
    (-2975.0, 92.0, 8, 2.6, 2.6, 0), (-2978.0, 294.0, 10, 4, 3.2, 0), (-2976.5, 311.0, 8, 2.8, 2.6, 0),
    (-3062.0, 326.0, 6, 2, 1.9, 0), (-3042.0, 330.0, 5, 1.5, 1.6, 0), (-3095.0, 255.0, 5, 1.6, 1.6, 0),
    (-3100.0, 263.0, 5, 1.6, 1.6, 0), (-3082.5, 262.0, 5, 1.4, 1.6, 0), (-3080.5, 272.0, 5, 1.4, 1.6, 0),
    (-3101.0, 295.0, 6, 2, 1.9, 0), (-2996.0, 466.0, 8, 2.7, 2.6, 0), (-2985.0, 463.5, 8, 2.6, 2.6, 0),
    (-3004.0, 468.0, 7, 2.4, 2.2, 0), (-3030.0, 474.0, 7, 2.2, 2.2, 0), (-3018.0, 471.0, 7, 2.2, 2.2, 0),
    (-3080.0, 472.0, 8, 2.6, 2.6, 0), (-2925.0, 446.0, 7, 2.3, 2.2, 0), (-2841.0, 412.0, 7, 2.4, 2.2, 0),
    (-2834.0, 406.0, 8, 2.6, 2.6, 0), (-2829.0, 400.0, 7, 2.3, 2.2, 0), (-2590.0, 470.0, 6, 2, 1.9, 0),
]
# the scan's trees that stood where the stepped houses by NOHO stand now
GONE = [
    (-2868.6, 679.6), (-2937.8, 693.7), (-2847.4, 672.2), (-2962.0, 698.9), (-2959.7, 723.9),
    (-2855.5, 674.9), (-2820.7, 680.9), (-2970.1, 701.7),
]
# (x, z, yaw) of the estate's litter bins, beside its benches; (x, z) of its lamps, in the beds and along the kerbs
BINS = [
    (-2782.48, 803.1, 1.92), (-2758.9, 802.97, -2.8), (-2767.28, 824.3, 1.92), (-2744.27, 821.1, 1.91),
    (-2811.33, 806.92, 1.95), (-2834.67, 818.3, 1.91), (-2857.98, 771.1, 1.92), (-2852.73, 867.3, -1.23),
    (-2863.18, 824.6, 1.92), (-2888.17, 821.3, 1.91), (-2914.53, 830.49, 1.89), (-2963.43, 809.3, -1.23),
    (-2942.68, 819.2, 1.92), (-2955.88, 837.9, 1.92), (-2934.12, 845.4, 1.92), (-3009.6, 832.67, -2.8),
    (-2989.83, 820.9, -1.23), (-2879.17, 723.3, -1.23), (-2807.77, 697.9, 1.91), (-2785.52, 705.7, -1.22),
]
LAMPS = [
    (-2866.0, 763.0), (-2860.4, 779.0), (-2854.8, 795.0), (-2849.2, 811.0), (-2843.6, 827.0),
    (-2838.0, 843.0), (-2852.0, 757.0), (-2833.0, 813.1), (-2820.0, 871.5), (-2802.0, 865.6),
    (-2784.0, 859.8), (-2766.0, 853.9), (-2748.0, 848.0), (-2928.0, 908.5), (-2910.0, 902.5),
    (-2892.0, 896.5), (-2874.0, 890.5), (-2856.0, 884.5), (-2953.0, 798.0), (-2947.3, 813.7),
    (-2941.7, 829.3), (-2936.0, 845.0), (-2964.0, 803.0), (-2959.3, 818.7), (-2954.7, 834.3),
    (-2950.0, 850.0), (-2858.0, 742.0), (-2841.3, 736.2), (-2824.7, 730.3), (-2782.0, 714.0),
    (-2763.4, 707.7), (-2748.7, 702.7), (-2732.0, 697.0), (-2778.0, 786.0), (-2772.5, 802.0),
    (-2767.0, 818.0), (-2761.5, 834.0), (-2757.0, 847.2), (-2993.0, 823.0), (-2982.5, 814.5),
    (-2972.8, 806.6), (-2895.0, 740.0), (-2883.0, 722.0), (-2805.0, 712.0), (-2800.6, 700.3),
    (-2793.6, 682.1), (-2850.0, 560.0), (-2849.3, 573.3), (-2848.7, 586.7), (-2848.0, 600.0),
]
# (x0, z0, x1, z1), how much wider and taller the scan's crowns stand today
WIDER = ((-3136.0, -420.0, -2320.0, 960.0), 1.0, 1.0)
WIDER_FROM = 2.0
WIDEST = 4.6
LEAST = 60   # cars that must stand once the lanes, zebras and mouths have taken theirs
STEP = {NOSE: 2.9, ALONG: 5.9}
SLIDES = 9   # steps of 0.3 m a car may slide off a lane
CLEAR = {NOSE: 1.8, ALONG: 1.05}   # metres a car's middle keeps from the lane's edge
GAPS = {4, 9, 17, 23, 32, 38, 45, 57, 63, 74, 86, 99, 111, 124, 137, 149, 163, 178, 190, 207, 223, 236, 251, 266, 282, 299,
        313, 328, 341, 357, 372, 389, 403, 418, 431, 446, 460, 477, 491}   # empty places, by number


def _here(x, z):
    return BOX[0] < x < BOX[2] and BOX[1] < z < BOX[3]


def _present(out):
    return any(r.get("name") == "Przyokopowa" and _here(*r["p"][:2]) for r in out.get("roads", []))


def _others(out):
    p = out.get("parked", [])
    own = {tuple(c) for c in out.get(CARS_KEY, [])}
    return [p[i:i + 4] for i in range(0, len(p) - 3, 4) if _here(p[i], p[i + 1]) and (p[i], p[i + 1]) not in own]


# on a car park with every painted bay near them taken: the lot bake (bake_lots.py) would drop them
NO_BAY = {(-2781.18, -94.37), (-2994.5, -24.6)}
# A lying e-scooter or a parcel locker of the street pois stands here (check_pois.py Q4): the place stays empty.
POI_HERE = {(-2865.07, -168.67), (-2864.3, -165.0)}


def car_rows(out):
    """[[x, z, yaw, paint], ...] of every row; a place in a lane, a house, a zebra or another car stays empty."""
    from florian_ground import yaw_along
    from object_audit import World
    from deska_ground import _boxes_meet
    from polin_ground import _by_junction, _crossed
    import parked_thin
    world = World(out)
    lanes = parked_thin.Lanes(out)
    others = _others(out)
    trees = out["trees3d"]
    trunks = [(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6) if _here(trees[i], trees[i + 1])]
    cars = []
    number = 0

    def stands(x, z, yaw, how):
        car = (x, z, yaw)
        return not (world.lane_gap((x, z))[0] < CLEAR[how] or _in_lane(lanes, car) or world.in_building((x, z), 1.3)
                    or _crossed(out, car) or any(math.dist((x, z), t) < 1.6 for t in trunks)
                    or any(math.dist((x, z), c[:2]) < 6.0 and _boxes_meet(car, c[:3]) for c in others + cars)
                    or _by_junction(lanes, car))
    for how, a, b in ROWS:
        length = math.dist(a, b)
        n = max(1, int(length // STEP[how]))
        ux, uz = (b[0] - a[0]) / length, (b[1] - a[1]) / length
        for k in range(n + 1):
            number += 1
            if number in GAPS:
                continue
            px, pz = a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n
            ax, az = (-uz, ux) if how == NOSE else (ux, uz)
            if number % 4 == 0:
                ax, az = -ax, -az
            yaw = yaw_along(ax, az)
            # the map's lanes are a little wider than the street in places: the car slides off the lane, to its own side
            out_side = 1.0 if world.lane_gap((px - uz, pz + ux))[0] > world.lane_gap((px + uz, pz - ux))[0] else -1.0
            for step in range(SLIDES + 1):
                x, z = round(px - uz * out_side * step * 0.3, 2), round(pz + ux * out_side * step * 0.3, 2)
                if stands(x, z, yaw, how):
                    cars.append([x, z, yaw, (number * 7) % 10])
                    break
    return _unpinched(out, others, [c for c in cars if (c[0], c[1]) not in NO_BAY | POI_HERE])


def _in_lane(lanes, car):
    """True where parked_thin counts any part of the car's box as standing in a lane."""
    import parked_thin
    gaps = parked_thin.lane_gaps(lanes, car)
    return bool(gaps) and min(g[0] for g in gaps) < 0.3


def _unpinched(out, others, cars):
    """`cars` without every second one of a row beside a narrow lane, by parked_thin's own rule: two cars
    in neighbouring places leave less than its FREE_MIN to drive through."""
    import parked_thin
    for _round in range(6):
        there = dict(out, parked=[v for c in others + cars for v in c])
        _count, _drop, pairs = parked_thin.census(there)
        first = {(round(x, 2), round(z, 2)) for x, z in pairs}
        if not first:
            break
        cars = [c for c in cars if (round(c[0], 2), round(c[1], 2)) not in first]
    return cars




def _flat(pts):
    return [round(c, 2) for p in pts for c in p]


def _undo(out):
    """The map without this pass's surfaces, trees, wider crowns and cars."""
    from polin_ground import _take_out
    out["surfaces"] = [s for s in out.get("surfaces", []) if s.get(TAG) != 1]
    trees, gone = _take_out(out.get("trees3d", []), 6, out.pop(TREES_KEY, []))
    out["trees3d"] = trees
    out["trees3d_crown"] = [c for i, c in enumerate(out.get("trees3d_crown", [])) if i not in gone]
    was = {(x, z): (h, r) for x, z, h, r in out.pop(GROWN_KEY, [])}
    for i in range(0, len(trees) - 5, 6):
        if (trees[i], trees[i + 1]) in was:
            trees[i + 2], trees[i + 3] = was[(trees[i], trees[i + 1])]
    for row in out.pop(GONE_KEY, []):   # back at the list's end; the pass takes them out again
        out["trees3d"] += row[:6]
        out["trees3d_crown"].append(row[6])
    out["parked"], _gone = _take_out(out.get("parked", []), 4, out.pop(CARS_KEY, []))
    out["bins"], _gone = _take_out(out.get("bins", []), 3, out.pop(BINS_KEY, []))
    out["lamps"], _gone = _take_out(out.get("lamps", []), 2, out.pop(LAMPS_KEY, []))


def apply(out):
    """Puts this pass in (its old items out first); returns a one-line summary. A map without the
    place (a test fixture, a scratch bake of another corner) is left as it is."""
    if not _present(out):
        return "wola_west_ground: the place is not in this map, nothing done"
    if out.get(STAMP) == VERSION and check(out) is None:
        return "wola_west_ground: already in place"
    _undo(out)
    import bake_osm
    from polin_ground import _take_out
    from varso_lot import LOTS
    trees = out["trees3d"]
    felled = {tuple(g) for g in GONE}
    out[GONE_KEY] = [trees[i:i + 6] + [out["trees3d_crown"][i // 6]] for i in range(0, len(trees) - 5, 6)
                     if (trees[i], trees[i + 1]) in felled]
    trees, gone = _take_out(trees, 6, GONE)
    out["trees3d"] = trees
    out["trees3d_crown"] = [c for i, c in enumerate(out["trees3d_crown"]) if i not in gone]
    if len(out["trees3d_crown"]) * 6 != len(trees):
        raise ValueError("wola_west_ground: trees3d and trees3d_crown are out of step")
    box, wide, tall = WIDER
    grown = []
    for i in range(0, len(trees) - 5, 6):
        x, z, h, r = trees[i:i + 4]
        if wide > 1.0 and box[0] < x < box[2] and box[1] < z < box[3] and WIDER_FROM <= r < WIDEST:
            grown.append([x, z, h, r])
            trees[i + 2], trees[i + 3] = round(h * tall, 2), round(min(r * wide, WIDEST), 2)
    out[GROWN_KEY] = grown
    rows = [v for t in TREES for v in t]
    # deska_ground takes its own trees out and puts them back last: these go before those
    last = {(round(x, 2), round(z, 2)) for x, z in out.get("deska_trees", [])}
    at = len(trees) // 6
    while at and (round(trees[at * 6 - 6], 2), round(trees[at * 6 - 5], 2)) in last:
        at -= 1
    out["trees3d"] = trees[:at * 6] + rows + trees[at * 6:]
    crowns = out["trees3d_crown"]
    out["trees3d_crown"] = crowns[:at] + bake_osm.crown_scales(rows, out.get("roads", [])) + crowns[at:]
    out[TREES_KEY] = [t[:2] for t in TREES]
    out["surfaces"] += [{"k": kind, "p": _flat(p), "tone": tone, TAG: 1} for kind, tone, p in FIELDS]
    out["bins"] = out.get("bins", []) + [v for b in BINS for v in b]
    out[BINS_KEY] = [list(b[:2]) for b in BINS]
    out["lamps"] = out.get("lamps", []) + [v for p in LAMPS for v in p]
    out[LAMPS_KEY] = [list(p) for p in LAMPS]
    cars = car_rows(out)
    parked = out["parked"]
    at = len(parked)   # before the cars varso_lot puts last, as florian_ground does (lots.json numbers the rows)
    while at and any(bake_osm.point_in_poly(parked[at - 4], parked[at - 3], poly) for poly in LOTS.values()):
        at -= 4
    out["parked"] = parked[:at] + [v for c in cars for v in c] + parked[at:]
    out[CARS_KEY] = [c[:2] for c in cars]
    out[STAMP] = VERSION
    return (f"wola_west_ground: {len(FIELDS)} lawns, beds and paved fields, {len(cars)} parked cars, {len(TREES)} trees, "
            f"{len(BINS)} bins, {len(LAMPS)} lamps, {len(out[GONE_KEY])} trees out, "
            f"{len(grown)} wider ones")


def check(out):
    """None when the pass is in the map and its layout holds, else what is wrong."""
    if not _present(out):
        return None
    if out.get(STAMP) != VERSION:
        return "the map lacks the pass (stamp)"
    if sum(1 for s in out["surfaces"] if s.get(TAG) == 1) != len(FIELDS):
        return "a surface is missing or doubled"
    from deska_ground import _boxes_meet
    from object_audit import World
    trees, parked = out["trees3d"], out["parked"]
    if len(out["trees3d_crown"]) * 6 != len(trees):
        return "trees3d and trees3d_crown are out of step"
    world = World(out)
    near = {(trees[i], trees[i + 1]) for i in range(0, len(trees) - 5, 6) if _here(trees[i], trees[i + 1])}
    for t in TREES:
        if (t[0], t[1]) not in near:
            return f"the tree at ({t[0]}, {t[1]}) is missing"
        if world.in_building((t[0], t[1]), 0.0) or world.lane_gap((t[0], t[1]))[0] < 1.0:
            return f"the tree at ({t[0]}, {t[1]}) stands in a building or a lane"
    if any(tuple(g) in near for g in GONE):
        return "a tree stands inside the stepped houses again"
    for key, stride, points in (("bins", 3, BINS), ("lamps", 2, LAMPS)):
        have = {(out[key][i], out[key][i + 1]) for i in range(0, len(out[key]) - stride + 1, stride)}
        for p in points:
            if p[:2] not in have or world.in_building(p[:2], 0.0) or world.lane_gap(p[:2])[0] < 0.3:
                return f"{key}: the one at ({p[0]}, {p[1]}) is missing, or stands in a building or a lane"
    cars = [tuple(parked[i:i + 3]) for i in range(0, len(parked) - 3, 4) if _here(parked[i], parked[i + 1])]
    mine = {tuple(c) for c in out.get(CARS_KEY, [])}
    if len(mine) < LEAST or not mine <= {c[:2] for c in cars}:
        return f"parked cars are missing ({len(mine)} of at least {LEAST})"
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
        print("wola_west_ground: " + (err or "OK"))
        return 1 if err else 0
    print(apply(out))
    err = check(out)
    if err:
        print("wola_west_ground: " + err)
        return 1
    if "--dry" not in argv:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
