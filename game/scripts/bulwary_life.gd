extends "res://scripts/place.gd"
## Fixtures and summer gatherings on the left-bank boulevards. The four survey frames are
## in metres along the bank and inland. The rebuild sets the levels, so only plan positions
## and dimensions live here.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")

const FRAMES := {
	"A": [Vector2(-300.0, -1575.0), Vector2(0.6947, 0.7193)],
	"B": [Vector2(0.0, -1265.0), Vector2(0.7660, 0.6428)],
	"C": [Vector2(265.0, -1041.0), Vector2(0.7133, 0.7009)],
	"E": [Vector2(797.0, -455.0), Vector2(0.5592, 0.8290)],
}

## Rows are [frame, u, v, yaw from u in degrees, kind]. Bench and lamp intervals break at
## flights, bridge feet and pavilion ramps. Lamp rows fill gaps read from the baked map's
## lamps and styled fixtures. The phone's index leaves those lists with the sector meshes.
const PERMANENT := [
	## Plan A.
	["A", 74.0, 17.0, -34.0, &"mast"],
	["A", 79.0, 16.6, 12.0, &"mast"],
	["A", 92.0, 18.0, -17.0, &"mast"],
	["A", 248.0, 23.0, -25.0, &"mast"],
	["A", 259.0, 25.0, 14.0, &"mast"],
	["A", 276.0, 24.0, -22.0, &"mast"],
	["A", 397.0, 17.0, -12.0, &"mast"],
	["A", 405.0, 16.4, 22.0, &"mast"],
	["A", 419.0, 7.8, -19.0, &"mast"],
	["A", 279.0, 20.0, 14.0, &"white_pole"],
	["A", 282.0, 21.8, -22.0, &"white_pole"],
	["A", 284.0, 20.4, 8.0, &"white_pole"],
	["A", 286.0, 23.2, -5.0, &"white_pole"],
	["A", 288.6, 21.0, 27.0, &"white_pole"],
	["A", 282.2, 25.0, -16.0, &"white_pole"],
	["A", 71.5, 16.9, 15.0, &"rock"],
	["A", 75.4, 16.6, 51.0, &"rock"],
	["A", 77.3, 17.8, -17.0, &"rock"],
	["A", 90.1, 17.4, 24.0, &"rock"],
	["A", 93.6, 17.1, 65.0, &"rock"],
	["A", 246.7, 26.2, 18.0, &"rock"],
	["A", 248.3, 25.7, 64.0, &"rock"],
	["A", 250.4, 25.7, 8.0, &"rock"],
	["A", 252.0, 26.6, 44.0, &"rock"],
	["A", 274.7, 26.8, 56.0, &"rock"],
	["A", 277.8, 27.1, 100.0, &"rock"],
	["A", 280.0, 27.0, 13.0, &"rock"],
	["A", 397.7, 19.5, 16.0, &"rock"],
	["A", 399.6, 20.5, 94.0, &"rock"],
	["A", 402.2, 20.1, 49.0, &"rock"],
	["A", 419.9, 25.4, -12.0, &"rock"],
	["A", 422.1, 26.3, 42.0, &"rock"],
	["A", 43.0, 20.9, 4.0, &"dock6"],
	["A", 87.8, 28.1, -9.0, &"dock6"],
	["A", 260.3, 22.4, 12.0, &"dock6"],
	["A", 405.5, 25.0, 4.0, &"dock6"],
	["A", -11.7, 8.45, 6.0, &"buoy"],
	["A", 49.0, 15.33, 5.0, &"buoy"],
	["A", 111.0, 13.85, 3.0, &"buoy"],
	["A", 167.0, 16.0, 2.0, &"buoy"],
	["A", 232.0, 18.7, 3.0, &"buoy"],
	["A", 286.0, 11.3, -7.0, &"buoy"],
	["A", 346.0, 8.6, -3.0, &"buoy"],
	["A", 406.0, 5.1, 0.0, &"buoy"],
	["A", 127.0, 23.2, 2.0, &"recycling"],
	["A", 174.0, 24.3, 2.0, &"recycling"],
	["A", 233.0, 26.7, 2.0, &"recycling"],
	["A", 306.0, 27.3, -4.0, &"recycling"],
	["A", 343.0, 24.5, -3.0, &"recycling"],
	["A", 377.0, 23.2, -3.0, &"recycling"],
	["A", 20.0, 29.7, 0.0, &"bollard"],
	["A", 23.0, 30.1, 0.0, &"bollard"],
	["A", 26.0, 30.2, 0.0, &"bollard"],
	["A", 392.0, 30.1, 0.0, &"bollard"],
	["A", 395.0, 30.1, 0.0, &"bollard"],
	["A", 398.0, 30.0, 0.0, &"bollard"],
	["A", 407.0, 24.92, 0.0, &"bollard"],
	["A", 410.0, 26.0, 0.0, &"bollard"],
	["A", 413.0, 27.5, 0.0, &"bollard"],
	["A", 416.0, 27.0, 0.0, &"bollard"],
	["A", 55.0, 15.7, 2.0, &"board"],
	["A", 251.0, 22.6, 10.0, &"board"],
	["A", 401.0, 15.5, -15.0, &"board"],
	["A", 44.0, 22.4, 0.0, &"bin"],
	["A", 90.0, 15.3, 0.0, &"bin"],
	["A", 151.0, 16.3, 0.0, &"bin"],
	["A", 215.0, 17.95, 0.0, &"bin"],
	["A", 274.0, 11.1, 0.0, &"bin"],
	["A", 328.0, 9.4, 0.0, &"bin"],
	["A", 374.0, 16.1, 0.0, &"bin"],
	["A", 424.0, 7.9, 0.0, &"bin"],
	["A", 30.0, 13.6, 0.0, &"tree"],
	["A", 59.0, 15.7, 0.0, &"tree"],
	["A", 253.0, 22.9, 0.0, &"tree"],
	["A", 403.0, 16.9, 0.0, &"tree"],
	["A", 425.0, 24.7, 0.0, &"tree"],
	["A", 96.0, 17.2, -5.0, &"planter"],
	["A", 191.0, 17.9, -11.0, &"planter"],
	["A", 253.0, 20.8, 13.0, &"planter"],
	["A", 321.5, 20.1, -5.0, &"planter"],
	["A", 358.4, 21.8, -9.0, &"planter"],
	["A", -84.0, 5.86, 9.7, &"hedge"],
	["A", -79.7, 6.59, 9.7, &"hedge"],
	["A", -75.4, 7.33, 9.7, &"hedge"],
	["A", -71.1, 8.06, 9.7, &"hedge"],
	["A", -66.8, 8.80, 9.7, &"hedge"],
	["A", -62.5, 9.53, 9.7, &"hedge"],
	["A", -58.2, 10.27, 9.7, &"hedge"],
	["A", -53.9, 11.00, 9.7, &"hedge"],
	["A", -49.6, 11.74, 9.7, &"hedge"],
	["A", -45.3, 12.47, 9.7, &"hedge"],
	["A", -41.0, 13.21, 9.7, &"hedge"],
	["A", 29.0, 22.9, 9.0, &"hedge"],
	["A", 39.0, 22.8, 8.0, &"hedge"],
	["A", 49.0, 24.0, 8.0, &"hedge"],
	["A", 59.0, 25.6, 8.0, &"hedge"],
	["A", 78.0, 28.9, 13.0, &"hedge"],
	["A", 96.0, 31.5, -12.0, &"hedge"],
	["A", 147.0, 32.0, 3.0, &"hedge"],
	["A", 164.0, 32.5, 4.0, &"hedge"],
	["A", 183.0, 33.0, 4.0, &"hedge"],
	["A", 202.0, 33.6, 2.0, &"hedge"],
	["A", 275.0, 34.1, -3.0, &"hedge"],
	["A", 336.0, 32.1, -4.0, &"hedge"],
	["A", 346.0, 32.4, -4.0, &"hedge"],
	["A", 362.0, 31.7, -2.0, &"hedge"],
	["A", 379.0, 30.8, -8.0, &"hedge"],
	["A", -12.0, 13.9, 180.0, &"lamp"],
	["A", 88.0, 25.6, 180.0, &"lamp"],
	["A", 128.0, 28.9, 180.0, &"lamp"],
	["A", 148.0, 29.7, 180.0, &"lamp"],
	["A", 168.0, 30.5, 180.0, &"lamp"],
	["A", 188.0, 31.3, 180.0, &"lamp"],
	["A", 208.0, 32.2, 180.0, &"lamp"],
	["A", 228.0, 33.0, 180.0, &"lamp"],
	["A", 248.0, 33.3, 180.0, &"lamp"],
	["A", 288.0, 33.8, 180.0, &"lamp"],
	["A", 308.0, 32.6, 180.0, &"lamp"],
	["A", 328.0, 31.7, 180.0, &"lamp"],
	["A", 348.0, 30.8, 180.0, &"lamp"],
	["A", 368.0, 29.8, 180.0, &"lamp"],
	["A", 388.0, 28.7, 180.0, &"lamp"],
	["A", 428.0, 22.9, 180.0, &"lamp"],
	["A", 107.0, 13.55, 2.0, &"string"],
	["A", 157.8, 15.8, 2.0, &"string"],
	["A", 198.0, 17.7, 2.0, &"string"],
	["A", 288.0, 19.65, 0.0, &"string"],
	["A", 357.8, 16.8, -3.0, &"string"],
	["A", 365.2, 16.85, -2.0, &"string"],
	["A", -13.0, 8.25, 0.0, &"bench"],
	["A", 2.0, 10.27, 0.0, &"bench_round"],
	["A", 27.5, 13.53, 0.0, &"bench_pair"],
	["A", 44.0, 15.17, 0.0, &"bench_round"],
	["A", 62.0, 16.56, 0.0, &"bench"],
	["A", 120.5, 29.0, 0.0, &"bench_pair"],
	["A", 134.0, 30.0, 0.0, &"bench_round"],
	["A", 149.0, 31.0, 0.0, &"bench"],
	["A", 164.0, 32.4, 0.0, &"bench"],
	["A", 179.0, 32.35, 0.0, &"bench_round"],
	["A", 194.0, 32.9, 0.0, &"bench"],
	["A", 300.5, 8.19, 0.0, &"bench"],
	["A", 312.5, 7.3, 0.0, &"bench_round"],
	["A", 330.5, 9.14, 0.0, &"bench"],
	["A", 416.0, 23.99, 0.0, &"bench_pair"],
	["A", 210.5, 33.15, 2.0, &"bench"],
	["A", 224.0, 34.05, 2.0, &"bench_round"],
	["A", 241.0, 27.25, 0.0, &"bench"],
	["A", 261.0, 27.0, 0.0, &"bench_round"],
	["A", 272.5, 26.2, 0.0, &"bench"],
	["A", 287.0, 27.6, 0.0, &"bench"],
	## Plan B.
	["B", 76.0, 21.3, 8.0, &"dock8"],
	["B", 268.0, 20.9, 0.0, &"dock8"],
	["B", 335.0, 23.1, 2.0, &"dock8"],
	["B", 32.0, 3.6, 0.0, &"buoy"],
	["B", 92.0, 3.6, 0.0, &"buoy"],
	["B", 152.0, 3.5, 0.0, &"buoy"],
	["B", 212.0, 3.4, 0.0, &"buoy"],
	["B", 272.0, 3.2, -1.0, &"buoy"],
	["B", 331.0, 4.8, 4.0, &"buoy"],
	["B", 254.0, 31.0, -1.0, &"recycling"],
	["B", 289.7, 28.4, -3.0, &"recycling"],
	["B", 297.5, 29.0, -3.0, &"recycling"],
	["B", 314.6, 28.0, -3.0, &"recycling"],
	["B", 335.7, 26.0, -3.0, &"recycling"],
	["B", 117.0, 20.4, 5.0, &"board"],
	["B", 275.0, 21.4, -19.0, &"board"],
	["B", 348.0, 22.8, 0.0, &"board"],
	["B", 20.0, 11.3, 0.0, &"bin"],
	["B", 83.0, 10.8, 0.0, &"bin"],
	["B", 123.0, 19.8, 0.0, &"bin"],
	["B", 172.0, 20.4, 0.0, &"bin"],
	["B", 223.0, 10.7, 0.0, &"bin"],
	["B", 287.0, 21.0, 0.0, &"bin"],
	["B", 351.0, 13.9, 0.0, &"bin"],
	["B", 36.0, 20.6, 0.0, &"tree"],
	["B", 110.0, 22.8, 0.0, &"tree"],
	["B", 159.0, 23.7, 0.0, &"tree"],
	["B", 280.0, 23.2, 0.0, &"tree"],
	["B", 342.0, 24.8, 0.0, &"tree"],
	["B", 228.0, 20.7, 0.0, &"planter"],
	["B", 264.0, 20.8, 3.0, &"planter"],
	["B", 280.0, 21.7, 5.0, &"planter"],
	["B", 341.3, 22.9, 5.0, &"planter"],
	["B", 8.0, 20.92, 1.0, &"hedge"],
	["B", 12.3, 20.94, 1.0, &"hedge"],
	["B", 16.6, 20.96, 1.0, &"hedge"],
	["B", 20.9, 20.98, 1.0, &"hedge"],
	["B", 29.5, 21.01, 1.0, &"hedge"],
	["B", 33.8, 21.03, 1.0, &"hedge"],
	["B", 38.1, 21.05, 1.0, &"hedge"],
	["B", 42.4, 21.07, 1.0, &"hedge"],
	["B", 51.0, 21.11, 1.0, &"hedge"],
	["B", 55.3, 21.13, 1.0, &"hedge"],
	["B", 59.6, 21.15, 1.0, &"hedge"],
	["B", 63.9, 21.17, 1.0, &"hedge"],
	["B", 26.3, 21.0, 1.0, &"hedge"],
	["B", 47.5, 21.0, 1.0, &"hedge"],
	["B", 70.4, 21.2, 1.0, &"hedge"],
	["B", 91.0, 27.1, 3.0, &"hedge"],
	["B", 113.0, 26.9, 2.0, &"hedge"],
	["B", 133.0, 27.5, 1.0, &"hedge"],
	["B", 151.0, 27.9, 1.0, &"hedge"],
	["B", 169.0, 28.4, 1.0, &"hedge"],
	["B", 184.0, 28.5, 1.0, &"hedge"],
	["B", 200.0, 29.0, 2.0, &"hedge"],
	["B", 212.0, 30.0, 2.0, &"hedge"],
	["B", 15.0, 22.2, 0.0, &"lamp"],
	["B", 75.0, 25.0, 0.0, &"lamp"],
	["B", 112.0, 27.6, 0.0, &"lamp"],
	["B", 172.0, 29.0, 0.0, &"lamp"],
	["B", 272.0, 30.4, 0.0, &"lamp"],
	["B", 228.0, 21.25, 1.0, &"string"],
	["B", 247.0, 21.25, 1.0, &"string"],
	["B", 264.0, 21.65, 1.0, &"string"],
	["B", 286.6, 22.8, 1.0, &"string"],
	["B", 296.5, 23.1, 1.0, &"string"],
	["B", 301.9, 22.6, 1.0, &"string"],
	["B", 308.6, 22.8, 1.0, &"string"],
	["B", 316.8, 24.0, 1.0, &"string"],
	["B", 329.1, 24.0, 1.0, &"string"],
	["B", 16.0, 11.3, 0.0, &"bench_pair"],
	["B", 31.0, 10.32, 0.0, &"bench_round"],
	["B", 46.0, 11.13, 0.0, &"bench"],
	["B", 61.0, 11.05, 0.0, &"bench"],
	["B", 76.0, 10.96, 0.0, &"bench_round"],
	["B", 91.0, 10.9, 0.0, &"bench"],
	["B", 109.0, 20.29, 0.0, &"bench_pair"],
	["B", 121.0, 21.61, 0.0, &"bench_round"],
	["B", 136.0, 20.23, 0.0, &"bench"],
	["B", 151.0, 20.21, 0.0, &"bench"],
	["B", 166.0, 20.18, 0.0, &"bench_round"],
	["B", 181.0, 20.15, 0.0, &"bench"],
	["B", 196.0, 20.13, 0.0, &"bench"],
	["B", 211.0, 20.1, 0.0, &"bench_round"],
	["B", 226.0, 10.9, 0.0, &"bench"],
	["B", 241.0, 10.9, 0.0, &"bench"],
	["B", 256.0, 10.9, 0.0, &"bench_round"],
	["B", 271.0, 10.9, 0.0, &"bench"],
	["B", 286.0, 22.7, 0.0, &"bench"],
	["B", 301.0, 11.87, 0.0, &"bench_round"],
	["B", 316.0, 12.27, 0.0, &"bench"],
	["B", 331.0, 12.68, 0.0, &"bench"],
	["B", 349.0, 12.18, 0.0, &"bench_round"],
	## Plan C.
	["C", 111.0, 16.0, -18.0, &"mast"],
	["C", 123.0, 4.5, 15.0, &"mast"],
	["C", 151.0, 4.4, -30.0, &"mast"],
	["C", 112.8, 17.8, 15.0, &"rock"],
	["C", 113.6, 16.5, 35.0, &"rock"],
	["C", 119.7, 4.5, 75.0, &"rock"],
	["C", 122.0, 4.5, 0.0, &"rock"],
	["C", 169.2, 16.4, 18.0, &"rock"],
	["C", 171.5, 17.8, 51.0, &"rock"],
	["C", 173.8, 17.2, 80.0, &"rock"],
	["C", 179.1, 17.1, 9.0, &"rock"],
	["C", 181.8, 17.5, 49.0, &"rock"],
	["C", 253.6, 17.5, 82.0, &"rock"],
	["C", 256.1, 16.4, 6.0, &"rock"],
	["C", 257.9, 17.2, 19.0, &"rock"],
	["C", 263.0, 18.0, 36.0, &"rock"],
	["C", 265.5, 17.4, 60.0, &"rock"],
	["C", 302.5, 17.9, 88.0, &"rock"],
	["C", 305.0, 18.2, 24.0, &"rock"],
	["C", 307.0, 17.5, 4.0, &"rock"],
	["C", 311.0, 18.5, 60.0, &"rock"],
	["C", 112.0, 19.8, 0.0, &"dock8"],
	["C", 189.0, 17.0, 2.0, &"dock8"],
	["C", 115.0, -1.8, -4.0, &"buoy"],
	["C", 176.0, -1.0, 2.0, &"buoy"],
	["C", 236.0, -2.8, -2.0, &"buoy"],
	["C", 297.0, -2.0, 1.0, &"buoy"],
	["C", 108.0, 18.2, 2.0, &"board"],
	["C", 203.0, 15.8, 15.0, &"board"],
	["C", 318.0, 16.2, 0.0, &"board"],
	["C", 101.0, 5.9, 0.0, &"bin"],
	["C", 134.0, 4.5, 0.0, &"bin"],
	["C", 197.0, 15.0, 0.0, &"bin"],
	["C", 249.0, 15.5, 0.0, &"bin"],
	["C", 283.0, 16.1, 0.0, &"bin"],
	["C", 333.0, 16.3, 0.0, &"bin"],
	["C", 168.0, 16.3, 0.0, &"tree_seat"],
	["C", 186.0, 18.4, 0.0, &"tree_seat"],
	["C", 197.0, 18.0, 0.0, &"tree_seat"],
	["C", 271.0, 17.9, 0.0, &"tree_seat"],
	["C", 322.0, 19.2, 0.0, &"tree_seat"],
	["C", 105.0, 16.5, 11.0, &"planter"],
	["C", 113.3, 4.6, -5.0, &"planter"],
	["C", 230.0, 17.0, 5.0, &"planter"],
	["C", 251.0, 19.0, 0.0, &"planter"],
	["C", 207.0, 19.1, 0.0, &"hedge"],
	["C", 223.0, 18.5, 1.0, &"hedge"],
	["C", 258.0, 20.3, 2.0, &"hedge"],
	["C", 277.0, 20.0, 1.0, &"hedge"],
	["C", 317.0, 20.8, 1.0, &"hedge"],
	["C", 88.0, 20.6, 0.0, &"lamp"],
	["C", 108.0, 20.6, 0.0, &"lamp"],
	["C", 248.0, 21.2, 0.0, &"lamp"],
	["C", 89.0, 17.3, 0.0, &"bench_pair"],
	["C", 104.0, 14.79, 0.0, &"bench_round"],
	["C", 116.0, 4.67, 0.0, &"bench"],
	["C", 131.0, 4.61, 0.0, &"bench"],
	["C", 164.0, 4.5, 0.0, &"bench"],
	["C", 179.0, 14.9, 0.0, &"bench"],
	["C", 194.0, 14.96, 0.0, &"bench_round"],
	["C", 209.0, 15.01, 0.0, &"bench"],
	["C", 224.0, 15.06, 0.0, &"bench"],
	["C", 236.0, 15.1, 0.0, &"bench_round"],
	["C", 254.0, 14.66, 0.0, &"bench"],
	["C", 269.0, 15.44, 0.0, &"bench"],
	["C", 285.5, 15.77, 0.0, &"bench_round_pair"],
	["C", 299.0, 16.1, 0.0, &"bench"],
	["C", 314.0, 16.43, 0.0, &"bench"],
	["C", 329.0, 16.76, 0.0, &"bench_round"],
	## Plan E.
	["E", 215.0, 24.0, 0.0, &"dock6"],
	["E", 271.0, 23.0, 6.0, &"dock6"],
	["E", 51.0, 8.4, 2.0, &"buoy"],
	["E", 111.0, 7.5, -1.0, &"buoy"],
	["E", 171.0, 5.7, 2.0, &"buoy"],
	["E", 231.0, 5.15, 0.0, &"buoy"],
	["E", 291.0, 6.86, 2.0, &"buoy"],
	["E", 41.0, 24.3, 0.0, &"board"],
	["E", 174.0, 21.3, -7.0, &"board"],
	["E", 316.0, 15.0, 3.0, &"board"],
	["E", 32.0, 23.5, 0.0, &"bin"],
	["E", 78.0, 22.9, 0.0, &"bin"],
	["E", 119.0, 21.4, 0.0, &"bin"],
	["E", 179.0, 20.1, 0.0, &"bin"],
	["E", 220.0, 21.7, 0.0, &"bin"],
	["E", 283.0, 21.5, 0.0, &"bin"],
	["E", 317.0, 16.6, 0.0, &"bin"],
	["E", 36.5, 24.8, 0.0, &"hedge"],
	["E", 59.5, 23.9, -2.0, &"hedge"],
	["E", 93.5, 22.8, -2.0, &"hedge"],
	["E", 134.0, 21.3, 1.0, &"hedge"],
	["E", 149.0, 21.5, 1.0, &"hedge"],
	["E", 212.0, 23.8, 0.0, &"hedge"],
	["E", 232.0, 24.6, 0.0, &"hedge"],
	["E", 256.0, 24.3, -3.0, &"hedge"],
	["E", 23.0, 31.0, 0.0, &"lamp"],
	["E", 203.0, 27.0, 0.0, &"lamp"],
	["E", 223.0, 27.1, 0.0, &"lamp"],
	["E", 243.0, 26.9, 0.0, &"lamp"],
	["E", 263.0, 25.4, 0.0, &"lamp"],
	["E", 311.0, 27.0, 0.0, &"lamp"],
	["E", 22.0, 16.8, 0.0, &"bench_pair"],
	["E", 37.0, 16.35, 0.0, &"bench_round"],
	["E", 52.0, 15.9, 0.0, &"bench_pair"],
	["E", 67.0, 15.48, 0.0, &"bench"],
	["E", 82.0, 15.14, 0.0, &"bench_round"],
	["E", 95.5, 14.79, 0.0, &"bench"],
	["E", 112.0, 14.44, 0.0, &"bench"],
	["E", 127.0, 14.09, 0.0, &"bench_round"],
	["E", 142.0, 13.74, 0.0, &"bench"],
	["E", 157.0, 13.39, 0.0, &"bench"],
	["E", 172.0, 13.07, 0.0, &"bench_round"],
	["E", 187.0, 12.75, 0.0, &"bench"],
	["E", 202.0, 12.43, 0.0, &"bench_pair"],
	["E", 217.0, 12.12, 0.0, &"bench_round"],
	["E", 232.0, 11.8, 0.0, &"bench"],
	["E", 247.0, 12.01, 0.0, &"bench"],
	["E", 262.0, 12.23, 0.0, &"bench_round"],
	["E", 277.0, 12.64, 0.0, &"bench"],
	["E", 292.0, 13.86, 0.0, &"bench"],
	["E", 307.0, 15.07, 0.0, &"bench_round"],
]

## The café wings leave a through route beside the existing terraces. Each group, including
## the guests of the occupied permanent benches, is drawn in the summer surface.
const SUMMER := [
	## Plan A.
	["A", 107.0, 13.55, 2.0, &"cafe_compact"],
	["A", 156.9, 15.8, 2.0, &"cafe_compact"],
	["A", 197.2, 17.75, 2.0, &"cafe_compact"],
	["A", 287.6, 19.7, 2.0, &"cafe_compact"],
	["A", 357.5, 16.7, -3.0, &"cafe_compact"],
	["A", 364.6, 16.6, -3.0, &"cafe_compact"],
	["A", 190.0, 18.6, 0.0, &"cafe"],
	["A", 249.7, 20.35, 0.0, &"cafe"],
	["A", 325.1, 19.6, -3.0, &"cafe"],
	["A", 360.8, 19.4, -3.0, &"cafe"],
	["A", 89.4, 19.1, 12.0, &"deckchairs"],
	["A", 259.2, 20.1, 14.0, &"deckchairs"],
	["A", 287.0, 25.4, -24.0, &"deckchairs"],
	["A", 410.5, 24.0, -18.0, &"deckchairs"],
	["A", 77.8, 25.8, 18.0, &"friends"],
	["A", 265.2, 25.1, 30.0, &"friends"],
	["A", 411.8, 27.0, 25.0, &"friends"],
	["A", 78.0, 4.8, -16.0, &"photos"],
	["A", 275.3, 10.1, 12.0, &"photos"],
	["A", 424.0, 8.1, -11.0, &"photos"],
	["A", 250.7, 24.1, 25.0, &"ice_cream"],
	## Plan B.
	["B", 228.0, 20.85, 1.0, &"cafe"],
	["B", 241.1, 20.95, 1.0, &"cafe"],
	["B", 253.8, 21.12, 1.0, &"cafe"],
	["B", 292.0, 22.13, 1.0, &"cafe"],
	["B", 318.0, 23.01, 1.0, &"cafe"],
	["B", 330.6, 22.95, 1.0, &"cafe"],
	["B", 204.8, 23.2, 3.0, &"shade"],
	["B", 215.6, 23.7, -8.0, &"shade"],
	["B", 67.1, 10.9, 24.0, &"friends"],
	["B", 197.0, 10.2, -10.0, &"friends"],
	["B", 345.2, 12.6, 0.0, &"friends"],
	["B", 64.0, 10.5, 4.0, &"photos"],
	["B", 320.0, 11.9, 12.0, &"photos"],
	["B", 209.8, 25.5, -18.0, &"guitar"],
	## Plan C.
	["C", 146.0, 4.5, 5.0, &"deckchairs"],
	["C", 221.0, 16.3, -12.0, &"deckchairs"],
	["C", 262.0, 15.7, -4.0, &"deckchairs"],
	["C", 111.7, 4.6, 17.0, &"friends"],
	["C", 282.8, 17.8, 28.0, &"friends"],
	["C", 147.0, 3.3, 8.0, &"photos"],
	["C", 203.0, 4.4, 12.0, &"photos"],
	["C", 183.0, 16.7, 12.0, &"with_bike"],
	["C", 318.3, 18.5, -14.0, &"with_bike"],
	["C", 231.8, 17.2, -21.0, &"dog"],
	## Plan E.
	["E", 145.0, 13.6, 11.0, &"photos"],
	["E", 36.0, 10.00, 18.0, &"angler_deck"],
	["E", 98.0, 13.25, 70.0, &"angler_deck"],
	["E", 167.8, 12.45, -4.0, &"angler_deck"],
	["E", 228.8, 10.5, -1.0, &"angler"],
	["E", 251.9, 11.5, 2.0, &"angler"],
]

const STONE := Color("#c9c2b5")
const WOOD := Color("#a6744d")
const METAL := Color("#353a40")
const RUST := Color("#864a36")
const CREAM := Color("#f2e6cc")
const WHITE := Color("#faf4e6")
const GREEN := Color("#607949")
const LEAF := Color("#859957")
const SEAT_Y := 0.48
## Plan E's timber platforms, surveyed from the same deck centres as the river landmark.
const FISHING_DECKS := [Vector2(38.4, 11.7), Vector2(95.3, 11.9), Vector2(167.9, 12.5)]
const TOP_SHIRTS := [
	Color("#d86f62"), Color("#e8b85c"), Color("#518f98"), Color("#9e88ac"),
	Color("#f0e8d4"), Color("#619478"), Color("#b85a73"), Color("#799ac1"),
	Color("#ce8b64"), Color("#c9d289"), Color("#48748a"),
]
const BOTTOMS := [Color("#454f65"), Color("#625958"), Color("#d4bd93"), Color("#809683"), Color("#456172")]
const SKIN := [Color("#f2c59d"), Color("#d99b73"), Color("#a56b50"), Color("#784b3b"), Color("#edb48e")]
const HAIR := [Color("#34282a"), Color("#70503b"), Color("#ae885b"), Color("#4a3532"), Color("#d0c3a4")]
const STRIPES := [Color("#be6254"), Color("#6f889a"), Color("#889771"), Color("#b9985f")]

var _st: SurfaceTool
var _pose: Transform3D
var _figure_index: int


## The owner's cells are the same ones used by the other poured places. Anchor on the
## surveyed row so a long bench or a diagonal sail can't reassign the rest of the cell.
func build() -> void:
	_figure_index = 0
	var fixed := {}
	var summer := {}
	for row: Array in PERMANENT:
		_set_row(row)
		_st = _batch(fixed)
		var kind: StringName = row[4]
		_fixture(kind)
		if kind == &"bench_pair" or kind == &"bench_round_pair":
			_st = _batch(summer)
			for x: float in [-0.51, 0.49]:
				_figure(_pose * Vector3(x, 0.0, -0.03), _pose.basis.rotated(Vector3.UP, x * 0.24), SEAT_Y, &"sit")
	for row: Array in SUMMER:
		_set_row(row)
		_st = _batch(summer)
		_summer_piece(row[4])
	for cell: Vector2i in fixed:
		pour(fixed[cell], true, "BulwaryFixtures", _anchor(cell))
	for cell: Vector2i in summer:
		pour_summer(summer[cell], true, "BulwarySummer", _anchor(cell))
	_st = null


func _batch(batches: Dictionary) -> SurfaceTool:
	var cell := Vector2i((Vector2(_pose.origin.x, _pose.origin.z) / MapBuilder.INSTANCE_CELL).floor())
	if not batches.has(cell):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[cell] = st
	return batches[cell]


func _anchor(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * MapBuilder.INSTANCE_CELL


func _set_row(row: Array) -> void:
	var frame: Array = FRAMES[row[0]]
	var axis := (frame[1] as Vector2).normalized()
	var inland := Vector2(-axis.y, axis.x)
	var p: Vector2 = frame[0] + axis * float(row[1]) + inland * float(row[2])
	var along := axis.rotated(deg_to_rad(row[3]))
	var side := Vector2(-along.y, along.x)
	var basis := Basis(Vector3(along.x, 0.0, along.y), Vector3.UP, Vector3(side.x, 0.0, side.y))
	_pose = Transform3D(basis, _on_ground(Vector3(p.x, 0.0, p.y)))


## As at the existing river terraces, use the city's terrain height below overhead decks.
## Paired feet, people and poles are each sampled at the point where they stand.
func _on_ground(p: Vector3) -> Vector3:
	return Vector3(p.x, map.terrain_height(p.x, p.z), p.z)


func _at(x: float, z: float) -> Vector3:
	return _on_ground(_pose * Vector3(x, 0.0, z))


func _fixture(kind: StringName) -> void:
	match kind:
		&"mast":
			_mast()
		&"white_pole":
			var h := 5.3 + 0.055 * absf(_pose.basis.x.z) * 30.0
			_beam(Vector3(0, -0.08, 0), Vector3(0.85, h, 0.23), 0.115, WHITE)
		&"rock":
			_rock()
		&"bench", &"bench_pair", &"bench_round", &"bench_round_pair":
			_bench(kind == &"bench_round" or kind == &"bench_round_pair")
		&"lamp":
			_open_box(Vector3(0, 2.43, 0), Vector3(0.10, 4.98, 0.10), METAL, false)
			_open_box(Vector3(0, 4.92, -0.19), Vector3(0.36, 0.16, 0.81), METAL, true)
			var c := _pose * Vector3(0, 4.856, -0.18)
			_st.set_color(Color("#fff1d0"))
			_st.set_uv(Vector2(Models.LIT_SIGN, 0.0))
			Models.box_face(_st, c, _pose.basis.x * 0.15, -_pose.basis.z * 0.34, Vector3.DOWN)
			Models.box_face(_st, c - _pose.basis.z * 0.407 + Vector3.UP * 0.023,
				_pose.basis.x * 0.15, Vector3.UP * 0.035, -_pose.basis.z)
		&"dock6", &"dock8":
			_dock(6 if kind == &"dock6" else 8)
		&"buoy":
			_buoy()
		&"bin":
			_bin()
		&"recycling":
			_recycling()
		&"bollard":
			_box(Vector3(0, 0.41, 0), Vector3(0.18, 0.88, 0.18), METAL.darkened(0.35))
			_box(Vector3(0, 0.78, 0), Vector3(0.186, 0.07, 0.186), Color("#b1ae9f"))
		&"board":
			_board()
		&"tree", &"tree_seat":
			_tree(kind == &"tree_seat")
		&"planter":
			_planter()
		&"hedge":
			_hedge()
		&"string":
			_string()


## A triangle resolves its own winding and flat normal. Clockwise fronts and emission use
## the same UV part convention as the food carts. Backs are supplied where cloth is open.
func _face(a: Vector3, b: Vector3, c: Vector3, color: Color, part := Models.FIXED) -> void:
	var normal := (c - a).cross(b - a).normalized()
	Props.tri(_st, a, b, c, normal, color, part)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color, part := Models.FIXED) -> void:
	_face(a, b, c, color, part)
	_face(a, c, d, color, part)


func _box(c: Vector3, size: Vector3, color: Color, part := Models.FIXED) -> void:
	Props.obox(_st, _pose * c, _pose.basis, size, color, part)


## Open undersides save faces where a prop meets paving or another solid.
func _open_box(c: Vector3, size: Vector3, color: Color, top: bool) -> void:
	var h := size * 0.5
	_st.set_color(color)
	_st.set_uv(Vector2(Models.FIXED, 0.0))
	for sign_value: float in [-1.0, 1.0]:
		Models.box_face(_st, _pose * (c + Vector3(h.x * sign_value, 0, 0)),
			_pose.basis.y * h.y, _pose.basis.z * h.z, _pose.basis.x * sign_value)
		Models.box_face(_st, _pose * (c + Vector3(0, 0, h.z * sign_value)),
			_pose.basis.x * h.x, _pose.basis.y * h.y, _pose.basis.z * sign_value)
	if top:
		Models.box_face(_st, _pose * (c + Vector3.UP * h.y),
			_pose.basis.x * h.x, _pose.basis.z * h.z, Vector3.UP)


func _beam(a: Vector3, b: Vector3, size: float, color: Color) -> void:
	Props.beam(_st, _pose * a, _pose * b, size, size, color, _pose.basis.y)


## An open-bottom faceted solid with a top fan. The sides use a dark edge to separate
## granite, timber and leaves in the overhead view without extra lines or textures.
func _loft(low: PackedVector3Array, high: PackedVector3Array, color: Color, cap := true) -> void:
	for i in low.size():
		var k := (i + 1) % low.size()
		_quad(low[i], low[k], high[k], high[i], color.darkened(0.06 + 0.035 * (i % 3)))
	if cap:
		for i in range(1, high.size() - 1):
			_face(high[0], high[i], high[i + 1], color)


func _ring(xf: Transform3D, c: Vector3, r: Vector2, sides: int) -> PackedVector3Array:
	var points := PackedVector3Array()
	for i in sides:
		var angle := TAU * i / sides
		points.append(xf * (c + Vector3(cos(angle) * r.x, 0, sin(angle) * r.y)))
	return points


## Each sail is set off its mast on a short fork. The inner face uses a muted emissive
## colour under the daylight cloth, with thickness at the edge to read at phone scale.
func _mast() -> void:
	var foot := Vector3(0, -0.08, 0)
	var head := Vector3(0.62, 11.0, -0.25)
	_beam(foot, head, 0.19, RUST)
	var tip := Vector3(2.65, 10.35, 0.46)
	var throat := Vector3(0.48, 7.4, -0.1)
	_beam(head, tip, 0.09, METAL)
	_beam(Vector3(0.49, 7.28, -0.17), throat, 0.08, RUST)
	var a := _pose * (head + Vector3(0.03, -0.13, 0.08))
	var b := _pose * (tip + Vector3(-0.12, -0.04, 0.0))
	var c := _pose * throat
	var d := _pose.basis.z * 0.074
	_face(a, b, c, Color("#e6dfce"), Models.LIT_SIGN)
	_face(c + d, b + d, a + d, WHITE, Models.LIT_SIGN)
	_quad(a, a + d, b + d, b, CREAM)
	_quad(b, b + d, c + d, c, CREAM)
	_quad(c, c + d, a + d, a, CREAM)


func _rock() -> void:
	var t := fposmod(_pose.origin.x * 0.267 + _pose.origin.z * 0.491, 1.0)
	var width := lerpf(0.8, 1.6, t)
	var radius := Vector2(width * 0.5, width * 0.38)
	var low := _ring(_pose, Vector3(0, -0.12, 0), radius * 0.89, 6)
	var mid := _ring(_pose, Vector3(0.07, width * 0.26, 0.03), radius, 6)
	var high := _ring(_pose, Vector3(0.12, width * 0.43, -0.05), radius * 0.58, 6)
	var color := Color("#b49b94") if t > 0.46 else Color("#aaa9ad")
	_loft(low, mid, color.darkened(0.1), false)
	_loft(mid, high, color)


## Timber floats visibly over the two pale footings. Sink the bottoms into each footing's
## own ground sample and carry the top across the two so it stays straight on a slope.
func _bench(rounded: bool) -> void:
	for x: float in [-0.88, 0.88]:
		var g := minf(_at(x, 0.0).y - _pose.origin.y - 0.06, 0.12)
		_open_box(Vector3(x, (g + 0.39) * 0.5, 0), Vector3(0.36, 0.39 - g, 0.52), STONE, false)
	if rounded:
		var outline := PackedVector2Array([
			Vector2(1.36, 0), Vector2(1.22, 0.31), Vector2(-1.22, 0.31), Vector2(-1.36, 0),
			Vector2(-1.22, -0.31), Vector2(1.22, -0.31),
		])
		var low := PackedVector3Array()
		var high := PackedVector3Array()
		for p in outline:
			low.append(_pose * Vector3(p.x, 0.38, p.y))
			high.append(_pose * Vector3(p.x, SEAT_Y, p.y))
		_loft(low, high, WOOD)
	else:
		_open_box(Vector3(0, 0.425, 0), Vector3(2.72, 0.11, 0.61), WOOD, true)


func _dock(n: int) -> void:
	var basis := _pose.basis
	for i in n:
		var x := (i - (n - 1) * 0.5) * 0.89
		var xf := Transform3D(basis, _at(x, 0.0))
		var lo := [_at(x, -0.33), xf * Vector3(0, 0.69, -0.33), xf * Vector3(0, 0.82, -0.20),
			xf * Vector3(0, 0.82, 0.20), xf * Vector3(0, 0.69, 0.33), _at(x, 0.33)]
		var hi := [_at(x, -0.252), xf * Vector3(0, 0.66, -0.252), xf * Vector3(0, 0.74, -0.17),
			xf * Vector3(0, 0.74, 0.17), xf * Vector3(0, 0.66, 0.252), _at(x, 0.252)]
		var d := basis.x * 0.037
		for k in lo.size() - 1:
			_quad(lo[k] + d, lo[k + 1] + d, hi[k + 1] + d, hi[k] + d, METAL)
			_quad(lo[k + 1] - d, lo[k] - d, hi[k] - d, hi[k + 1] - d, METAL)
			if k > 0 and k < 4:
				_quad(lo[k] - d, lo[k + 1] - d, lo[k + 1] + d, lo[k] + d, METAL)
		if i % 2 == 0:
			_bike(_at(x + 0.21, 0.0), basis.rotated(Vector3.UP, PI * 0.5 + (i % 3 - 1) * 0.12), i)


## Two sides of the octagonal rescue ring show the orange body and cream bands.
func _annulus(xf: Transform3D, c: Vector3, radius: float, band: float, depth: float, color: Color, sides := 8) -> void:
	for i in sides:
		var a := TAU * i / sides
		var b := TAU * (i + 1) / sides
		var p := Vector3(cos(a), sin(a), 0)
		var q := Vector3(cos(b), sin(b), 0)
		var outer_a := xf * (c + p * radius)
		var outer_b := xf * (c + q * radius)
		var inner_a := xf * (c + p * (radius - band))
		var inner_b := xf * (c + q * (radius - band))
		var d := xf.basis.z * (depth * 0.5)
		var tint := CREAM if i % 2 == 0 else color
		_quad(outer_a + d, inner_a + d, inner_b + d, outer_b + d, tint)
		_quad(outer_b - d, inner_b - d, inner_a - d, outer_a - d, tint)


## Two dark polygonal tyres with lighter hubs, and a folded frame between them.
func _bike(at: Vector3, basis: Basis, style: int) -> void:
	var xf := Transform3D(basis, at)
	for x: float in [-0.57, 0.57]:
		var axle := xf * Vector3(x, 0.33, 0)
		var right := basis.x * 0.324
		var up := Vector3.UP * 0.334
		var tread := [axle + up, axle + right * 0.90 + up * 0.45,
			axle + right * 0.90 - up * 0.55, axle - up, axle - right * 0.90 - up * 0.55,
			axle - right * 0.90 + up * 0.45]
		var tire := METAL.darkened(0.38)
		_face(tread[0], tread[2], tread[4], tire)
		_face(tread[4], tread[2], tread[0], tire)
		for i: int in [0, 2, 4]:
			_face(tread[i], tread[i + 1], tread[(i + 2) % 6], tire)
			_face(tread[(i + 2) % 6], tread[i + 1], tread[i], tire)
		var d := basis.z * 0.039
		_face(axle + d + up * 0.65, axle + d + right * 0.51 - up * 0.4,
			axle + d - right * 0.52 - up * 0.4, METAL.lightened(0.48))
		_face(axle - d + up * 0.65, axle - d - right * 0.52 - up * 0.4,
			axle - d + right * 0.51 - up * 0.4, METAL.lightened(0.48))
	var frame: Color = TOP_SHIRTS[posmod(style * 3 + 2, TOP_SHIRTS.size())].darkened(0.14)
	var joints := [Vector3(-0.57, 0.33, 0), Vector3(-0.23, 0.77, 0), Vector3(0.38, 0.74, 0),
		Vector3(0.57, 0.33, 0), Vector3(-0.05, 0.33, 0)]
	for edge: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(2, 4), Vector2i(4, 0)]:
		var a := xf * (joints[edge.x] as Vector3)
		var b := xf * (joints[edge.y] as Vector3)
		var band := (b - a).normalized().cross(basis.z) * 0.049
		_quad(a - band, a + band, b + band, b - band, frame)
		_quad(a + band, a - band, b - band, b + band, frame)
	_st.set_color(METAL)
	_st.set_uv(Vector2(Models.FIXED, 0))
	Models.box_face(_st, xf * Vector3(-0.24, 0.8, 0), basis.x * 0.15, basis.z * 0.09, Vector3.UP)
	Props.beam(_st, xf * Vector3(0.4, 0.74, 0), xf * Vector3(0.45, 0.94, 0), 0.068, 0.068, METAL)
	Models.box_face(_st, xf * Vector3(0.45, 0.94, 0), basis.x * 0.068, basis.z * 0.22, Vector3.UP)


func _buoy() -> void:
	_box(Vector3(0, 0.69, 0.07), Vector3(0.13, 1.49, 0.14), METAL)
	_annulus(_pose, Vector3(0, 1.08, -0.09), 0.39, 0.126, 0.13, Color("#e77c32"))


func _bin() -> void:
	var low := _ring(_pose, Vector3(0, -0.04, 0), Vector2(0.24, 0.24), 6)
	var high := _ring(_pose, Vector3(0, 0.76, 0), Vector2(0.25, 0.25), 6)
	_loft(low, high, Color("#59615d"))
	_box(Vector3(0, 0.78, -0.04), Vector3(0.31, 0.08, 0.21), METAL)
	_box(Vector3(0, 0.87, 0.07), Vector3(0.45, 0.105, 0.33), STONE.darkened(0.27))


func _recycling() -> void:
	var colors := [Color("#4a7955"), Color("#487cac"), Color("#d4ae49")]
	for i in 3:
		var x := (i - 1) * 0.75
		var g := _at(x, 0.0).y - _pose.origin.y
		_box(Vector3(x, g + 0.47, 0), Vector3(0.64, 1.0, 0.69), colors[i].darkened(0.17))
		_box(Vector3(x, g + 1.01, -0.016), Vector3(0.70, 0.105, 0.73), colors[i])


func _board() -> void:
	for x: float in [-0.4, 0.4]:
		var foot := _at(x, 0)
		Props.beam(_st, foot, _pose * Vector3(x, 1.78, 0), 0.09, 0.09, METAL)
	_box(Vector3(0, 1.47, 0), Vector3(1.08, 0.71, 0.135), METAL)
	_box(Vector3(0, 1.47, -0.079), Vector3(0.95, 0.58, 0.066), Color("#d4d2bd"))
	_box(Vector3(-0.24, 1.46, -0.118), Vector3(0.25, 0.36, 0.064), Color("#adc2ae"))


func _tree(seat: bool) -> void:
	_box(Vector3(0, -0.035, 0), Vector3(1.18, 0.14, 1.18), METAL.lightened(0.1))
	for i in 4:
		_box(Vector3((i - 1.5) * 0.24, 0.037, 0), Vector3(0.09, 0.064, 1.11), STONE.darkened(0.24))
	_beam(Vector3(0, -0.05, 0), Vector3(0.17, 2.95, 0.11), 0.21, WOOD.darkened(0.44))
	var low := _ring(_pose, Vector3(0.11, 2.33, 0.07), Vector2(0.64, 0.61), 7)
	var middle := _ring(_pose, Vector3(0.16, 3.22, 0.09), Vector2(1.43, 1.37), 7)
	var high := _ring(_pose, Vector3(0.32, 4.02, 0.11), Vector2(0.87, 0.8), 7)
	_loft(low, middle, GREEN, false)
	_loft(middle, high, LEAF)
	if not seat:
		return
	_loft(_ring(_pose, Vector3(0, -0.05, 0), Vector2(0.86, 0.86), 10),
		_ring(_pose, Vector3(0, 0.41, 0), Vector2(0.88, 0.88), 10), STONE, false)
	var rim := _ring(_pose, Vector3(0, SEAT_Y, 0), Vector2(1.09, 1.09), 10)
	var inner := _ring(_pose, Vector3(0, SEAT_Y, 0), Vector2(0.68, 0.68), 10)
	_loft(_ring(_pose, Vector3(0, 0.37, 0), Vector2(1.09, 1.09), 10), rim, WOOD, false)
	for i in rim.size():
		var j := (i + 1) % rim.size()
		_quad(rim[i], rim[j], inner[j], inner[i], WOOD.darkened(0.037 * (i % 3)))


func _planter() -> void:
	_loft(_ring(_pose, Vector3(0, -0.06, 0), Vector2(0.39, 0.36), 6),
		_ring(_pose, Vector3(0, 0.85, 0), Vector2(0.52, 0.49), 6), STONE.darkened(0.19))
	_loft(_ring(_pose, Vector3(0, 0.84, 0), Vector2(0.48, 0.45), 6),
		_ring(_pose, Vector3(0.07, 1.43, -0.03), Vector2(0.32, 0.34), 6), GREEN)


func _hedge() -> void:
	_loft(_ring(_pose, Vector3(0, -0.12, 0), Vector2(2.03, 0.45), 6),
		_ring(_pose, Vector3(0.08, 0.66, 0), Vector2(1.78, 0.41), 6),
		GREEN.darkened(0.08))


## Warm bulbs are two small crossed quads per socket, one horizontal for the overhead view.
## The sag is physical geometry. Segment ends use the ground at their own post.
func _string() -> void:
	var a := _at(-2.4, 0) + Vector3.UP * 3.16
	var b := _at(2.4, 0) + Vector3.UP * 3.16
	for p: Vector3 in [a, b]:
		Props.beam(_st, p - Vector3.UP * 3.2, p, 0.085, 0.085, METAL)
	var prev := a
	var right := _pose.basis.x * 0.17
	var across := _pose.basis.z * 0.17
	var up := Vector3.UP * 0.17
	for k in range(1, 10):
		var t := k / 9.0
		var at := a.lerp(b, t) - Vector3.UP * (t * (1.0 - t) * 1.18)
		_quad(prev - across * 0.18, at - across * 0.18, at + across * 0.18, prev + across * 0.18, METAL)
		_quad(prev - up * 0.18, prev + up * 0.18, at + up * 0.18, at - up * 0.18, METAL)
		if k < 9:
			var c := at - Vector3.UP * 0.15
			var warm := Color("#ffd189") if k % 3 == 0 else Color("#ffe0a5")
			_quad(c - right - across, c + right - across, c + right + across, c - right + across, warm, Models.LIT_SIGN)
			_quad(c - right - up, c - right + up, c + right + up, c + right - up, warm, Models.LIT_SIGN)
		prev = at


func _summer_piece(kind: StringName) -> void:
	match kind:
		&"cafe", &"cafe_compact":
			_cafe(kind == &"cafe_compact")
		&"shade":
			_shade()
		&"deckchairs":
			for i in 3:
				_deckchair((i - 1) * 1.23, (i % 2) * 0.29, i)
		&"friends":
			_friends(false)
		&"guitar":
			_friends(true)
		&"photos":
			for x: float in [-0.47, 0.61]:
				_figure(_at(x, 0.15 * x), _pose.basis.rotated(Vector3.UP, x * 0.22), 0, &"camera" if x < 0.0 else &"stand")
		&"ice_cream":
			for x: float in [-0.64, 0.02, 0.75]:
				_figure(_at(x, 0.25 * x), _pose.basis.rotated(Vector3.UP, x * 0.46 - 0.3), 0, &"cone", 0.68 if absf(x) < 0.1 else 1.0)
		&"with_bike":
			_bike(_at(0.37, -0.44), _pose.basis, _figure_index)
			_figure(_at(0.0, 0.28), _pose.basis.rotated(Vector3.UP, -0.48), 0, &"hold")
		&"dog":
			_figure(_pose.origin, _pose.basis, 0, &"hold")
			_dog()
		&"angler", &"angler_deck":
			var at := _pose.origin
			if kind == &"angler_deck":
				at.y = maxf(at.y, _fishing_deck_top())
			_figure(at, _pose.basis, 0, &"fish")


## The deck is a quarter metre above the lowest corner. Its visible top can meet the
## bank on the inland edge, so the angler uses whichever surface is higher at their feet.
func _fishing_deck_top() -> float:
	var frame: Array = FRAMES["E"]
	var along := (frame[1] as Vector2).normalized()
	var bank := Vector2(-along.y, along.x)
	var centre_y := INF
	var nearest := INF
	for deck: Vector2 in FISHING_DECKS:
		var c: Vector2 = frame[0] + along * deck.x + bank * deck.y
		var distance := c.distance_squared_to(Vector2(_pose.origin.x, _pose.origin.z))
		if distance < nearest:
			nearest = distance
			centre_y = INF
			for x: float in [-5.0, 5.0]:
				for z: float in [-1.6, 1.6]:
					var p := c + along * x + bank * z
					centre_y = minf(centre_y, _on_ground(Vector3(p.x, 0, p.y)).y)
	return centre_y + 0.25


## The open sides of the café sets face along the quay, which keeps chair legs and seated
## guests within the narrow paved wings. Four panels meet at the raised peak of each parasol.
func _cafe(compact: bool) -> void:
	var r := 1.03 if compact else 1.38
	var depth := r
	var center_z := -0.18 if compact else 0.0
	var rim_y := 2.53
	var color := CREAM if _figure_index % 4 == 0 else WHITE
	var corners := [Vector3(-r, rim_y, center_z - depth), Vector3(r, rim_y, center_z - depth),
		Vector3(r, rim_y, center_z + depth), Vector3(-r, rim_y, center_z + depth)]
	var peak := _pose * Vector3(0, 2.84, 0)
	var drop := Vector3.DOWN * 0.1
	for i in 4:
		var a := _pose * (corners[i] as Vector3)
		var b := _pose * (corners[(i + 1) % 4] as Vector3)
		_face(a, b, peak, color.darkened(0.034 * (i % 3)))
		_face(peak + drop, b + drop, a + drop, CREAM.darkened(0.075))
		_quad(a, a + drop, b + drop, b, color.darkened(0.07))
	_box(Vector3(0, 1.36, 0), Vector3(0.095, 2.77, 0.095), METAL)
	var table_r := Vector2(0.43, 0.31) if compact else Vector2(0.49, 0.45)
	_loft(_ring(_pose, Vector3(0, 0.68, 0), table_r, 6),
		_ring(_pose, Vector3(0, 0.77, 0), table_r, 6), WOOD.lightened(0.22))
	for side: float in [-1, 1]:
		var x := side * (0.82 if compact else 0.93)
		var p := _at(x, 0.0)
		var basis := _pose.basis.rotated(Vector3.UP, side * PI * 0.5)
		var cloth: Color = STRIPES[posmod(_figure_index + 2, STRIPES.size())].darkened(0.18)
		Props.obox(_st, p + Vector3.UP * 0.25, basis, Vector3(0.43, 0.48, 0.39), cloth)
		var back := p + basis * Vector3(0, 0.65, 0.19)
		_st.set_color(cloth.darkened(0.1))
		_st.set_uv(Vector2(Models.FIXED, 0.0))
		Models.box_face(_st, back + basis.z * 0.032, basis.x * 0.215, Vector3.UP * 0.23, basis.z)
		Models.box_face(_st, back - basis.z * 0.032, basis.x * 0.215, Vector3.UP * 0.23, -basis.z)
		_figure(p, basis, SEAT_Y, &"sit")


## Three separate foot samples keep the twisted triangular cloth taut over the planting.
func _shade() -> void:
	var a := _at(-3.5, 1.4)
	var b := _at(3.5, 1.1)
	var c := _at(-0.7, -1.7)
	var peak_a := a + Vector3.UP * 3.9 - _pose.basis.x * 0.22
	var peak_b := b + Vector3.UP * 3.15 + _pose.basis.x * 0.24
	var peak_c := c + Vector3.UP * 2.95 - _pose.basis.z * 0.28
	for span: Array in [[a, peak_a], [b, peak_b], [c, peak_c]]:
		Props.beam(_st, span[0] - Vector3.UP * 0.08, span[1], 0.13, 0.13, METAL)
	## A staggered mid point gives the cloth a gentle sag in the middle.
	var middle := (peak_a + peak_b + peak_c) / 3.0 - Vector3.UP * 0.26
	var down := Vector3.DOWN * 0.07
	for edge: Array in [[peak_a, peak_b], [peak_b, peak_c], [peak_c, peak_a]]:
		var p: Vector3 = edge[0]
		var q: Vector3 = edge[1]
		_face(p, middle, q, CREAM)
		_face(q + down, middle + down, p + down, CREAM.darkened(0.08))


func _deckchair(x: float, z: float, style: int) -> void:
	var basis := _pose.basis.rotated(Vector3.UP, (style - 1) * 0.22)
	var xf := Transform3D(basis, _at(x, z))
	for side: float in [-0.34, 0.34]:
		_limb(xf, Vector3(side, 0.07, -0.70), Vector3(side, 0.94, 0.68), 0.088, WOOD)
		_limb(xf, Vector3(side, 0.02, 0.63), Vector3(side, 0.43, -0.40), 0.088, WOOD.darkened(0.1))
	for i in 5:
		var l := -0.34 + i * 0.136
		var r := l + 0.136
		var color: Color = WHITE if i % 2 == 0 else STRIPES[posmod(style + _figure_index, STRIPES.size())]
		var a := xf * Vector3(l, 0.19, -0.66)
		var b := xf * Vector3(r, 0.19, -0.66)
		var c := xf * Vector3(r, 0.31, 0.05)
		var d := xf * Vector3(l, 0.31, 0.05)
		_quad(a, b, c, d, color)
		_quad(d, c, xf * Vector3(r, 0.94, 0.68), xf * Vector3(l, 0.94, 0.68), color.darkened(0.05))


func _friends(guitar: bool) -> void:
	var n := 4 if guitar else 3
	for i in n:
		var angle := -1.2 + 2.55 * i / (n - 1)
		var p := _at(sin(angle) * 1.36, -cos(angle) * 1.17)
		var basis := _pose.basis.rotated(Vector3.UP, PI + angle)
		_figure(p, basis, 0.16, &"picnic")
	if guitar:
		_figure(_at(-0.09, 0.69), _pose.basis.rotated(Vector3.UP, 0.24), 0.16, &"guitar")


func _dog() -> void:
	var p := _at(0.78, -1.05)
	var basis := _pose.basis.rotated(Vector3.UP, -0.25)
	var xf := Transform3D(basis, p)
	var coat := Color("#b58154")
	Props.obox(_st, xf * Vector3(0, 0.34, 0), basis, Vector3(0.26, 0.28, 0.53), coat)
	Props.obox(_st, xf * Vector3(0, 0.45, -0.28), basis, Vector3(0.22, 0.23, 0.23), coat.darkened(0.18))
	for x: float in [-0.085, 0.085]:
		for z: float in [-0.16, 0.16]:
			Props.obox(_st, xf * Vector3(x, 0.12, z), basis, Vector3(0.078, 0.25, 0.09), coat)
	Props.beam(_st, xf * Vector3(0, 0.38, 0.23), xf * Vector3(0.04, 0.58, 0.45), 0.067, 0.067, coat)
	Props.beam(_st, xf * Vector3(0, 0.47, -0.18), _pose * Vector3(0.25, 0.92, -0.27), 0.06, 0.06, METAL)


## Each still figure has a distinct combination of clothing and complexion, with changes
## in height, headwear, arm pose and silhouette. Seats and props share its local frame.
func _figure(at: Vector3, basis: Basis, seat: float, action: StringName, scale := 1.0) -> void:
	var i := _figure_index
	_figure_index += 1
	var variant := i % 5
	var height := scale * (0.92 + 0.035 * (i % 6))
	var breadth := 0.9 + 0.055 * (i % 4)
	var xf := Transform3D(basis.scaled_local(Vector3(breadth * scale, height, scale)), at)
	var shirt: Color = TOP_SHIRTS[i % TOP_SHIRTS.size()]
	var trousers: Color = BOTTOMS[(i / TOP_SHIRTS.size() + 2 * i) % BOTTOMS.size()]
	var skin: Color = SKIN[(i / BOTTOMS.size() + i) % SKIN.size()]
	var hair: Color = HAIR[(i * 3 + i / 9) % HAIR.size()]
	var seated := seat > 0.0
	var low := action == &"picnic" or action == &"guitar"
	var hip := (seat + 0.10) / height if seated else 0.87
	var torso := Vector3(0, hip + 0.25, 0.025 if seated else 0)
	var head := Vector3(0.035 * (variant - 2), hip + 0.64, -0.025)
	_body_box(xf, torso, Vector3(0.39, 0.51, 0.252), shirt)
	_body_box(xf, head, Vector3(0.23, 0.245, 0.23), skin)
	if variant == 0 or variant == 3:
		_headwear(xf, head, Vector2(0.139, 0.179), shirt.lightened(0.13))
	else:
		_headwear(xf, head, Vector2(0.126, 0.12), hair)
	var shorts := i % 4 != 2
	for j: int in [-1, 1]:
		var x := j * 0.114
		var thigh := Vector3(x, hip, 0.024)
		var knee := Vector3(x * 1.21, hip - 0.11, -0.31) if seated else Vector3(x * 1.23, 0.47, j * 0.046)
		var heel := Vector3(x * 1.32, 0.03, -0.42 if seated else j * 0.09)
		if low:
			knee = Vector3(x * 1.93, 0.16, -0.27)
			heel = Vector3(-x * 0.4, 0.045, -0.48)
		_limb(xf, thigh, knee, 0.17, trousers)
		_limb(xf, knee.lerp(thigh, 0.055), heel, 0.14, skin if shorts else trousers)
		var shoulder := Vector3(j * 0.203, hip + 0.41, 0.0)
		var hand := Vector3(j * (0.245 + 0.038 * variant), hip - 0.03, -0.045 - 0.036 * j)
		if seated:
			hand = Vector3(j * 0.19, hip + 0.06, -0.28)
		if action == &"camera":
			hand = Vector3(j * 0.13, hip + 0.61, -0.29)
		elif action == &"guitar":
			hand = Vector3(0.15 + j * 0.29, hip + 0.23 + j * 0.06, -0.25)
		elif j > 0 and action != &"stand" and not seated:
			hand = Vector3(0.23, hip + (0.32 if action == &"cone" else 0.15), -0.29)
		var cuff := shoulder.lerp(hand, 0.78)
		_limb(xf, shoulder, cuff, 0.125, shirt.darkened(0.06))
		_limb(xf, cuff, hand, 0.095, skin)
	match action:
		&"camera":
			_body_box(xf, Vector3(0, hip + 0.62, -0.33), Vector3(0.19, 0.12, 0.12), METAL)
		&"cone":
			_body_box(xf, Vector3(0.23, hip + 0.42, -0.295), Vector3(0.095, 0.16, 0.095), Color("#b89056"))
			_body_box(xf, Vector3(0.23, hip + 0.54, -0.296), Vector3(0.134, 0.13, 0.13), WHITE if variant == 0 else Color("#ebaaa2"))
		&"fish":
			_limb(xf, Vector3(0.22, hip + 0.12, -0.3), Vector3(0.35, hip + 0.4, -2.27), 0.066, WOOD.darkened(0.25))
		&"guitar":
			_body_box(xf, Vector3(-0.13, hip + 0.24, -0.29), Vector3(0.36, 0.35, 0.105), Color("#be814c"))
			_body_box(xf, Vector3(-0.10, hip + 0.26, -0.351), Vector3(0.13, 0.12, 0.068), METAL)
			_limb(xf, Vector3(-0.05, hip + 0.26, -0.32), Vector3(0.54, hip + 0.41, -0.32), 0.091, WOOD.darkened(0.15))


func _headwear(xf: Transform3D, head: Vector3, radius: Vector2, tint: Color) -> void:
	var y := head.y + 0.139
	var a := xf * Vector3(head.x - radius.x, y, head.z - radius.y)
	var b := xf * Vector3(head.x + radius.x, y, head.z - radius.y)
	var c := xf * Vector3(head.x + radius.x, y, head.z + radius.y)
	var d := xf * Vector3(head.x - radius.x, y, head.z + radius.y)
	_quad(a, b, c, d, tint)
	var brim := xf.basis.y * 0.07
	_quad(a - brim, b - brim, b, a, tint.darkened(0.08))
	_quad(c - brim, d - brim, d, c, tint.darkened(0.16))



func _body_box(xf: Transform3D, center: Vector3, size: Vector3, color: Color) -> void:
	var r := size * 0.5
	var low := [Vector3(-r.x, -r.y, -r.z), Vector3(r.x, -r.y, -r.z),
		Vector3(r.x, -r.y, r.z), Vector3(-r.x, -r.y, r.z)]
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for p: Vector3 in low:
		bottom.append(xf * (center + p))
		top.append(xf * (center + p + Vector3.UP * size.y))
	_loft(bottom, top, color)


## The two long faces of a tapered limb share an outward ridge. The buried joint needs no cap.
func _limb(xf: Transform3D, a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var along := (b - a).normalized()
	var side := Vector3.FORWARD.cross(along)
	if side.length_squared() < 0.1:
		side = Vector3.UP.cross(along)
	side = side.normalized() * width * 0.63
	var bulge := along.cross(side) * 0.72
	var start := xf * (a + bulge)
	var end := xf * (b + bulge * 0.68)
	var left := xf * (a - side)
	var right := xf * (a + side)
	_quad(left, start, end, xf * (b - side * 0.7), color)
	_quad(start, right, xf * (b + side * 0.7), end, color.darkened(0.09))
