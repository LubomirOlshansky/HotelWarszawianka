extends "res://scripts/landmarks/shared.gd"
## Praga, third part (the north-east area, 2026-12-05): the street fronts of Wileńska and
## Inżynierska, Kawęczyńska and Radzymińska, Jagiellońska and Białostocka, Stalowa, Konopacka and
## 11 Listopada, Ratuszowa south and Targowa west. Moved as it was from praga.gd (the 10,000-line
## area limit). One link of landmarks.gd's base chain (TD-10): it may use this file, praga2.gd,
## praga.gd, common.gd and the facade kit, never another area.
# --- Wileńska and Inżynierska (docs/landmarks/specs/{wilenska,inzynierska}_*.md) ------------

enum PragaNorthRoof { FLAT, GABLE, GABLE_TURN, HIP, MANSARD, MANSARD_TURN }

## Plaster, exposed brick and roof tones from the street and 3D views.
const PRAGA_NORTH_CREAM := Color("#c9bfa8")
const PRAGA_NORTH_WHITE := Color("#d9d5c9")
const PRAGA_NORTH_SAND := Color("#b4a08a")
const PRAGA_NORTH_OCHRE := Color("#b89d73")
const PRAGA_NORTH_BRICK := Color("#986c58")
const PRAGA_NORTH_DARK_BRICK := Color("#8b6253")
const PRAGA_NORTH_PUTTY := Color("#a89f91")
const PRAGA_NORTH_CEMENT := Color("#afaea2")
const PRAGA_NORTH_PASTEL := Color("#c5c7a2")
const PRAGA_NORTH_ROSE := Color("#b79480")
const PRAGA_NORTH_SHED := Color("#968479")
const PRAGA_NORTH_ROOF_FELT := Color("#454850")
const PRAGA_NORTH_ROOF_GREY := Color("#5f6369")
const PRAGA_NORTH_ROOF_ZINC := Color("#7f8892")
const PRAGA_NORTH_ROOF_CLAY := Color("#a0513d")
const PRAGA_NORTH_ROOF_GREEN := Color("#487d70")
const PRAGA_NORTH_ROOF_OLIVE := Color("#767966")
const PRAGA_NORTH_ROOF_BLUE := Color("#617e91")
const PRAGA_NORTH_ROOF_RED := Color("#793e43")
const PRAGA_NORTH_ROOF_LIGHT := Color("#a6adad")
const PRAGA_NORTH_ROOF_RUST := Color("#685653")

const WILENSKA_STREET_ORIGIN := Vector2(700.0, -2385.0)
const WILENSKA_STREET_AXIS := Vector2(0.814, -0.581)
const INZYNIERSKA_STREET_ORIGIN := Vector2(903.0, -2519.0)
const INZYNIERSKA_STREET_AXIS := Vector2(-0.697, -0.717)

## Anchors identify the exact OSM parcels on the north-east map. Each range gives
## its parcel index, eave, rise, roof shape, wall and roof colours, and its plan in
## street metres. The separate bars leave the real courtyard voids in the old blocks.
const PRAGA_NORTH_FRONTAGES := {
	"wilenska_north_targowa": {
		"anchors": [
			Vector2(709.65, -2414.52), Vector2(729.10, -2426.59), Vector2(744.22, -2447.59), Vector2(764.75, -2468.19)
		],
		"ranges": [
			# Targowa 76 corner
			[0, 19.7, 3.3, PragaNorthRoof.MANSARD_TURN, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_ZINC,
				[31.52, -24.04, 31.15, -34.78, 34.12, -34.63, 34.25, -40.61, 18.64, -41.35, 17.80, -24.04]],
			# Targowa corner, Wileńska return
			[0, 19.7, 3.3, PragaNorthRoof.MANSARD, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_ZINC,
				[17.39, -13.31, 19.54, -11.04, 37.40, -10.66, 37.41, -17.04, 40.00, -17.04, 40.15, -23.74, 34.62, -23.96,
				 34.33, -22.54, 32.53, -22.46, 31.91, -21.77, 31.18, -22.55, 31.51, -23.96, 17.80, -23.96]],
			# Wileńska 3 street house
			[1, 11.6, 1.6, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[58.06, -23.76, 40.22, -23.74, 40.06, -16.97, 37.49, -16.97, 37.75, -10.71, 57.44, -10.49]],
			# Wileńska 3 rear wing
			[1, 18.0, 2.5, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[58.69, -39.39, 51.84, -40.02, 51.64, -25.85, 53.76, -25.20, 53.77, -23.84, 58.06, -23.84]],
			# Wileńska 5 frontage
			[2, 18.4, 2.8, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[58.12, -23.36, 57.69, -10.24, 86.37, -10.24, 86.47, -23.36]],
			# Wileńska 5 west yard wing
			[2, 17.2, 2.5, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_DARK_BRICK, PRAGA_NORTH_ROOF_FELT,
				[59.29, -54.87, 58.12, -23.43, 66.77, -23.43, 66.77, -54.87]],
			# Wileńska 5 east yard wing
			[2, 15.0, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[86.82, -54.87, 79.53, -54.87, 79.53, -23.43, 86.47, -23.43]],
			# Wileńska 5 rear crosswing
			[2, 11.5, 1.6, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[86.91, -62.74, 83.50, -62.96, 83.55, -64.40, 59.65, -65.41, 59.29, -54.93, 86.82, -54.93]],
			# Wileńska 7 frontage
			[3, 19.0, 2.5, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[86.54, -23.96, 86.44, -10.24, 115.30, -9.98, 115.41, -23.96]],
			# Wileńska 7 west yard wing
			[3, 17.0, 2.7, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[86.54, -24.04, 94.47, -24.04, 94.47, -49.17, 86.83, -49.17]],
			# Wileńska 7 east yard wing
			[3, 17.8, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[115.61, -49.17, 107.94, -49.17, 107.94, -24.04, 115.41, -24.04]],
			# Wileńska 7 rear range
			[3, 17.2, 2.6, PragaNorthRoof.GABLE, PRAGA_NORTH_DARK_BRICK, PRAGA_NORTH_ROOF_FELT,
				[115.73, -63.18, 110.17, -63.38, 110.53, -56.55, 112.09, -55.80, 112.13, -54.24, 109.14, -54.62, 107.61,
				 -56.08, 95.05, -57.20, 93.86, -55.70, 92.31, -56.93, 93.75, -58.76, 94.00, -64.06, 87.00, -64.31, 86.83,
				 -49.23, 115.61, -49.23]],
		],
	},
	"wilenska_north_inzynierska": {
		"anchors": [
			Vector2(778.74, -2498.45), Vector2(807.30, -2508.25), Vector2(845.72, -2508.53), Vector2(818.87, -2522.56),
			Vector2(836.28, -2535.74), Vector2(819.81, -2539.81)
		],
		"ranges": [
			# Wileńska 9 frontage
			[0, 16.3, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[115.37, -9.98, 143.90, -9.59, 144.07, -24.07, 115.48, -24.07]],
			# Wileńska 9 west yard wing
			[0, 15.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[115.49, -24.14, 123.47, -24.14, 123.47, -51.87, 115.71, -51.87]],
			# Wileńska 9 east yard wing
			[0, 16.0, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[144.41, -51.87, 137.34, -51.87, 137.34, -24.14, 144.07, -24.14]],
			# Wileńska 9 rear crosswing
			[0, 14.9, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[144.41, -51.93, 144.50, -62.17, 115.80, -63.17, 115.71, -51.93]],
			# Wileńska 11 frontage
			[1, 18.4, 2.8, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[143.97, -9.59, 173.00, -9.22, 173.24, -24.16, 144.15, -24.16]],
			# Wileńska 11 west yard wing
			[1, 16.7, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[144.15, -24.23, 152.66, -24.23, 152.66, -44.37, 144.39, -44.37]],
			# Wileńska 11 east yard wing
			[1, 17.3, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[173.64, -44.37, 166.63, -44.37, 166.63, -24.23, 173.24, -24.23]],
			# Wileńska 11 rear crosswing
			[1, 15.3, 2.2, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[173.81, -52.80, 144.49, -52.77, 144.39, -44.43, 173.64, -44.43]],
			# Wileńska 13 street house
			[2, 17.8, 2.4, PragaNorthRoof.GABLE, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_FELT,
				[202.05, -22.32, 193.08, -22.47, 192.56, -23.46, 189.57, -23.52, 188.85, -22.69, 173.28, -22.88, 173.07,
				 -9.22, 201.95, -8.82]],
			# Wileńska 13 west court wing
			[3, 17.9, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[178.85, -52.64, 173.88, -52.80, 173.28, -22.95, 176.46, -22.85, 176.44, -25.07, 178.27, -25.01, 179.05,
				 -25.77, 179.05, -40.76, 179.79, -41.10, 179.92, -44.52, 179.19, -45.04]],
			# Wileńska 13 east court wing
			[4, 18.1, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[202.35, -52.34, 195.01, -52.46, 195.21, -25.59, 196.37, -24.52, 198.19, -24.46, 198.18, -22.38, 202.05,
				 -22.39]],
			# Wileńska 13 rear crosswing
			[5, 9.8, 1.8, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[202.50, -59.96, 174.08, -61.01, 173.88, -52.87, 178.85, -52.71, 179.05, -55.40, 181.91, -55.36, 182.43,
				 -52.29, 191.41, -52.23, 191.91, -54.82, 198.88, -54.68, 198.89, -52.46, 202.35, -52.41]],
		],
	},
	"wilenska_north_zaokopowa": {
		"anchors": [
			Vector2(906.20, -2550.63), Vector2(938.11, -2572.41), Vector2(961.29, -2589.31), Vector2(935.83, -2603.67)
		],
		"cuts": [Vector2(936.05, -2596.45)],
		"ranges": [
			# Wileńska 19 frontage
			[0, 16.1, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[287.56, -18.95, 284.90, -19.10, 284.26, -20.78, 268.71, -20.19, 268.94, -20.96, 255.93, -20.96, 257.87,
				 -10.11, 259.95, -8.25, 290.50, -7.91, 291.61, -20.96, 287.68, -20.96]],
			# Wileńska 19 Inżynierska return
			[0, 16.1, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[268.98, -21.17, 268.34, -22.46, 268.99, -23.36, 267.54, -31.60, 254.44, -29.34, 255.92, -21.04]],
			# Wileńska 19 east court wing
			[0, 15.5, 1.7, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[291.62, -21.04, 292.52, -31.34, 285.99, -31.38, 285.23, -23.14, 287.76, -22.56, 287.68, -21.04]],
			# Wileńska 21 frontage
			[1, 19.7, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_LIGHT,
				[291.63, -20.35, 290.57, -7.91, 319.22, -7.69, 320.59, -22.12, 316.97, -22.29, 316.73, -19.02, 313.42, -19.13,
				 313.50, -20.79, 309.64, -21.00, 309.16, -20.49, 303.95, -20.48, 303.78, -21.10, 300.01, -21.25, 299.87,
				 -20.37]],
			# Wileńska 23 frontage
			[2, 16.1, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[339.26, -21.16, 320.57, -20.96, 319.29, -7.69, 335.43, -7.31, 337.38, -9.20]],
			# Street gable at Wileńska 23, next to the corner.
			[2, 17.9, 1.5, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[332.9, -7.2, 335.1, -7.2, 335.1, -10.35, 332.9, -10.35], 15.9],
			# Wileńska 23 Zaokopowa wing
			[2, 16.3, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[339.27, -21.23, 342.36, -41.96, 322.80, -44.05, 322.15, -37.34, 331.08, -36.25, 328.71, -21.23]],
			# Wileńska 21–23 rear volume
			[3, 15.0, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[308.08, -45.46, 307.49, -38.84, 317.67, -37.96, 317.47, -36.07, 315.46, -35.66, 314.26, -23.19, 320.60,
				 -22.19, 322.73, -44.06]],
		],
	},
	"wilenska_north_konopacka": {
		"anchors": [
			Vector2(986.57, -2606.68), Vector2(1010.02, -2632.58), Vector2(1037.31, -2641.70), Vector2(1068.58,
			-2663.82), Vector2(1064.92, -2689.71)
		],
		"cuts": [Vector2(986.45, -2620.52), Vector2(987.42, -2617.71)],
		"ranges": [
			# Wileńska 25 corner
			[0, 16.1, 2.1, PragaNorthRoof.GABLE, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[354.22, -9.27, 355.99, -7.16, 379.26, -6.61, 380.90, -19.00, 355.91, -19.46]],
			# Wileńska 25 Zaokopowa wing
			[0, 16.1, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[366.68, -20.99, 368.19, -21.38, 368.96, -23.94, 368.96, -39.58, 359.85, -40.70, 355.92, -19.54, 366.41,
				 -19.54]],
			# Wileńska 25 court returns
			[0, 14.9, 1.5, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_FELT,
				[369.22, -24.49, 371.25, -36.53, 372.72, -36.25, 372.89, -32.70, 382.18, -31.19, 382.89, -37.98, 369.04,
				 -39.57]],
			# Wileńska 27 frontage
			[1, 19.6, 2.7, PragaNorthRoof.GABLE, PRAGA_NORTH_ROSE, PRAGA_NORTH_ROOF_RUST,
				[381.04, -19.66, 380.19, -6.61, 411.27, -6.36, 412.55, -19.66]],
			# The brick gables rise at both ends of the frontage of no. 27.
			[1, 20.4, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_RUST,
				[380.9, -6.43, 385.0, -6.43, 385.0, -11.2, 380.9, -11.2], 19.4],
			[1, 20.4, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_RUST,
				[406.7, -6.23, 410.8, -6.23, 410.8, -11.0, 406.7, -11.0], 19.4],
			# Wileńska 27 west wing
			[1, 18.6, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[382.00, -29.07, 381.05, -19.73, 388.56, -19.73, 388.56, -29.07]],
			# Wileńska 27 east wing
			[1, 18.9, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_LIGHT,
				[413.45, -29.07, 404.94, -29.07, 404.94, -19.73, 412.55, -19.73]],
			# Wileńska 27 rear crosswing
			[1, 18.3, 2.4, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_LIGHT,
				[413.93, -34.13, 382.96, -37.97, 382.01, -29.14, 413.45, -29.14]],
			# Wileńska 29 frontage
			[2, 17.5, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_GREY,
				[444.39, -19.46, 412.60, -19.46, 411.34, -6.36, 442.79, -6.11]],
			# Wileńska 29 court wings
			[2, 16.1, 1.9, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[416.16, -19.54, 416.29, -21.83, 418.41, -21.68, 419.82, -22.97, 420.79, -33.41, 414.00, -34.12, 412.60,
				 -19.54]],
			# Wileńska 29 court wings
			[2, 16.1, 1.9, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[440.18, -19.54, 444.40, -19.54, 445.69, -30.26, 438.94, -31.19, 437.90, -22.89, 438.60, -22.03, 440.08,
				 -21.84]],
			# Wileńska 31 frontage
			[3, 20.1, 3.1, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_RUST,
				[442.86, -6.11, 476.49, -5.78, 478.00, -6.88, 479.08, -19.16, 468.30, -19.16, 468.26, -17.88, 466.57, -17.82,
				 465.89, -19.16, 453.30, -19.16, 450.66, -18.53, 450.06, -16.49, 448.53, -16.68, 448.92, -19.16, 444.43,
				 -19.16]],
			# Wileńska 31 court returns
			[3, 18.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[479.71, -25.76, 467.37, -27.48, 466.86, -20.78, 468.33, -20.10, 468.30, -19.23, 479.08, -19.23]],
			# Wileńska 31 court returns
			[3, 18.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[444.44, -19.24, 450.09, -19.94, 451.06, -22.66, 451.77, -29.48, 445.76, -30.25]],
			# Wileńska 31 court returns
			[3, 18.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[464.61, -19.27, 463.23, -19.34, 462.84, -19.99, 454.14, -19.24]],
			# Konopacka return off Wileńska 31
			[4, 20.7, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[484.12, -71.87, 471.15, -73.56, 466.58, -27.63, 479.75, -26.05]],
		],
	},
	"wilenska_north_srodkowa": {
		"anchors": [
			Vector2(1103.97, -2706.71), Vector2(1128.80, -2718.19), Vector2(1164.63, -2748.15), Vector2(1124.83,
			-2757.39), Vector2(1141.24, -2758.56)
		],
		"ranges": [
			# Wileńska 33 corner
			[0, 18.6, 5.2, PragaNorthRoof.MANSARD, PRAGA_NORTH_PASTEL, PRAGA_NORTH_ROOF_GREEN,
				[507.04, -19.26, 529.98, -17.59, 530.91, -31.23, 522.57, -31.96, 507.90, -31.96]],
			# Wileńska 33 Konopacka return
			[0, 18.6, 4.4, PragaNorthRoof.MANSARD_TURN, PRAGA_NORTH_PASTEL, PRAGA_NORTH_ROOF_GREEN,
				[523.44, -45.89, 508.89, -46.74, 507.90, -32.03, 522.54, -32.03]],
			# Wileńska 35 infill
			[1, 22.1, 3.4, PragaNorthRoof.MANSARD, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_RED,
				[549.46, -27.94, 530.80, -28.90, 529.96, -16.42, 548.95, -15.60]],
			# Wileńska 37/39 frontage
			[2, 23.0, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_PASTEL, PRAGA_NORTH_ROOF_FELT,
				[553.34, -27.42, 549.53, -27.94, 549.23, -21.22, 594.80, -19.24, 594.96, -20.82, 596.88, -22.65, 597.19,
				 -31.47, 553.56, -33.41]],
			# Wileńska 37/39 rear wing
			[3, 22.7, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_PASTEL, PRAGA_NORTH_ROOF_FELT,
				[553.64, -33.43, 568.23, -32.80, 568.89, -43.80, 567.59, -43.87, 567.70, -51.85, 569.06, -51.86, 569.54,
				 -66.93, 556.03, -67.52, 555.75, -59.37, 554.42, -59.58, 554.18, -52.95, 555.62, -52.90, 555.30, -41.02,
				 553.82, -40.85]],
			# Wileńska 37/39 court deck
			[4, 3.4, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CEMENT, PRAGA_NORTH_ROOF_GREY,
				[569.30, -59.77, 569.13, -51.79, 567.77, -51.78, 567.66, -43.94, 568.96, -43.87, 568.30, -32.79, 583.47,
				 -32.12, 584.67, -59.20]],
		],
	},
	"wilenska_south_west": {
		"anchors": [
			Vector2(898.66, -2480.90), Vector2(963.20, -2502.85), Vector2(1005.35, -2510.84)
		],
		"ranges": [
			# Wileńska 2 railway-side house
			[0, 15.1, 3.5, PragaNorthRoof.HIP, PRAGA_NORTH_OCHRE, PRAGA_NORTH_ROOF_OLIVE,
				[207.95, 22.88, 207.90, 27.19, 210.78, 27.28, 210.72, 41.19, 207.78, 41.18, 207.81, 45.55, 224.06, 45.41,
				 224.11, 23.03]],
			# Wileńska 6 short-end flat block
			[1, 16.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[276.78, 80.78, 288.69, 80.85, 288.58, 29.61, 276.61, 29.62]],
			# Wileńska 6A parallel flat block
			[2, 16.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[315.71, 80.80, 327.57, 80.96, 327.40, 29.80, 315.87, 29.87]],
		],
	},
	"wilenska_south_east": {
		"anchors": [
			Vector2(1055.14, -2587.20), Vector2(1101.15, -2579.47), Vector2(1127.59, -2597.58), Vector2(1189.10,
			-2678.65), Vector2(1166.64, -2673.61), Vector2(1072.70, -2563.85)
		],
		"ranges": [
			# Wileńska 10/10A slab
			[0, 16.8, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_FELT,
				[413.79, 60.68, 413.99, 30.17, 401.27, 30.02, 401.21, 36.48, 397.96, 36.38, 397.89, 46.57, 400.97, 46.56,
				 400.94, 60.54]],
			# Wileńska 10/10A, southern end of the same slab
			[5, 16.4, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[400.94, 81.19, 413.44, 81.31, 413.48, 72.16, 413.57, 60.71, 401.08, 60.59, 401.05, 66.44]],
			# Wileńska 12 west slab
			[1, 16.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[445.80, 30.88, 433.72, 30.69, 433.43, 81.28, 445.51, 81.47]],
			# Wileńska 12 east slab
			[2, 16.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[465.47, 81.66, 477.47, 81.80, 477.75, 31.21, 465.76, 31.07]],
			# Wileńska 14 main range
			[3, 21.5, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_GREY,
				[518.87, 25.96, 580.05, 25.96, 580.18, 12.67, 574.30, 12.65, 574.40, 7.68, 546.46, 7.34, 546.47, 12.14,
				 518.98, 11.93]],
			# Wileńska 14 east wing
			[3, 19.0, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_GREY,
				[561.05, 26.04, 561.04, 56.70, 579.63, 56.92, 580.05, 26.04]],
			# Wileńska 14 west wing
			[3, 20.7, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_GREY,
				[518.87, 26.04, 518.90, 36.25, 535.69, 36.37, 535.47, 26.04]],
			# Wileńska 14 planted rear terrace
			[3, 6.3, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_CEMENT, PRAGA_NORTH_ROOF_OLIVE,
				[557.35, 35.63, 557.65, 56.66, 560.97, 56.70, 560.97, 35.60]],
			# Wileńska 14 lower podium
			[4, 3.7, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_ROSE, PRAGA_NORTH_ROOF_GREY,
				[518.83, 36.32, 518.79, 22.78, 513.64, 22.86, 513.57, 35.30, 518.84, 40.77, 539.17, 40.89, 539.14, 51.51,
				 518.82, 50.89, 518.73, 56.28, 557.58, 56.66, 557.28, 35.56, 561.36, 35.53, 560.97, 25.98, 535.54, 26.09,
				 535.76, 36.44]],
		],
	},
	"inzynierska_west_wilenska": {
		"anchors": [
			Vector2(868.91, -2525.42), Vector2(830.90, -2565.15), Vector2(811.14, -2586.38), Vector2(790.73, -2598.84)
		],
		"ranges": [
			# Inżynierska 1 long front
			[0, 19.0, 2.8, PragaNorthRoof.GABLE, PRAGA_NORTH_DARK_BRICK, PRAGA_NORTH_ROOF_FELT,
				[21.40, -25.16, 19.56, -14.50, 21.84, -12.01, 70.45, -12.28, 73.25, -25.16, 44.92, -25.16, 43.17, -23.84,
				 35.64, -24.02, 34.56, -25.16]],
			# Inżynierska 1 Wileńska return
			[0, 18.4, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[34.44, -25.23, 33.61, -25.70, 33.88, -27.31, 35.57, -27.76, 37.00, -35.78, 23.68, -37.92, 21.42, -25.23]],
			# Inżynierska 1 inside wing
			[0, 17.4, 2.4, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[73.26, -25.23, 74.15, -29.66, 65.57, -31.08, 64.85, -27.06, 62.16, -25.60, 47.71, -25.23]],
			# Inżynierska 3 tall house
			[1, 22.5, 4.0, PragaNorthRoof.HIP, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_CLAY,
				[93.71, -12.68, 96.46, -26.93, 87.56, -26.80, 87.61, -28.15, 85.70, -28.12, 85.72, -26.85, 73.62, -26.75,
				 70.94, -12.56]],
			# The two raised brick gables break the street slope at Inżynierska 3.
			[1, 24.25, 3.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_CLAY,
				[72.15, -12.35, 75.75, -12.35, 75.75, -17.3, 72.15, -17.3], 22.1],
			[1, 24.25, 3.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_CLAY,
				[88.2, -12.43, 91.8, -12.43, 91.8, -17.4, 88.2, -17.4], 22.1],
			# Inżynierska 5 brick front
			[2, 17.9, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[120.37, -12.70, 123.35, -25.33, 96.20, -25.44, 93.78, -12.68]],
			# Inżynierska 7 street range
			[3, 17.8, 2.6, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[123.43, -25.33, 120.44, -12.70, 146.10, -12.92, 147.61, -25.66]],
			# Inżynierska 7 south yard wing
			[3, 16.8, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[129.10, -49.97, 123.52, -25.73, 134.77, -25.73, 134.77, -49.97]],
			# Inżynierska 7 north yard wing
			[3, 17.1, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_GREY,
				[150.48, -49.97, 142.23, -49.97, 142.23, -25.73, 147.62, -25.73]],
			# Inżynierska 7 rear closing range
			[3, 16.8, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[150.52, -50.32, 151.78, -61.05, 151.37, -61.58, 130.82, -57.47, 129.12, -50.04]],
		],
	},
	"inzynierska_west_listopada": {
		"anchors": [
			Vector2(772.79, -2614.73), Vector2(763.27, -2635.18), Vector2(749.23, -2648.64)
		],
		"cuts": [Vector2(757.06, -2626.64), Vector2(761.35, -2627.82)],
		"ranges": [
			# Inżynierska 9 street house
			[0, 18.1, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_FELT,
				[146.17, -12.92, 170.42, -13.12, 170.89, -25.57, 147.67, -25.57]],
			# Inżynierska 9 southeast arm
			[0, 16.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[147.67, -25.64, 154.97, -25.64, 154.97, -44.77, 149.94, -44.77]],
			# Inżynierska 9 northwest arm
			[0, 17.2, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[171.60, -44.54, 164.03, -44.76, 164.03, -25.64, 170.89, -25.64]],
			# Inżynierska 9 rear crosswing
			[0, 15.5, 2.1, PragaNorthRoof.GABLE, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[171.61, -44.83, 171.70, -52.96, 166.74, -53.10, 166.64, -50.32, 168.09, -48.91, 167.29, -47.94, 161.32,
				 -49.55, 160.70, -48.91, 150.58, -50.25, 149.94, -44.83]],
			# Inżynierska 11 southeast range
			[1, 18.3, 2.6, PragaNorthRoof.GABLE, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_GREY,
				[170.49, -13.12, 188.81, -13.24, 188.78, -24.77, 178.44, -24.96, 176.06, -24.44, 176.03, -24.96, 170.94,
				 -24.96]],
			# Inżynierska 11 southeast wing
			[1, 16.8, 2.0, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[175.87, -27.62, 177.07, -27.99, 177.17, -31.39, 178.01, -31.41, 178.31, -40.55, 177.24, -41.03, 177.40,
				 -44.76, 171.67, -44.54, 170.94, -25.04, 176.03, -25.04]],
			# Inżynierska 11 corner range
			[2, 18.6, 2.4, PragaNorthRoof.GABLE, PRAGA_NORTH_WHITE, PRAGA_NORTH_ROOF_GREY,
				[195.44, -24.37, 188.85, -24.77, 188.88, -13.24, 205.81, -13.34, 207.26, -13.99, 207.58, -15.60, 205.83,
				 -24.96, 195.41, -24.96]],
			# Inżynierska 11 Listopada return
			[2, 18.1, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[202.07, -46.17, 190.98, -45.03, 193.13, -32.09, 195.40, -25.04, 205.82, -25.04]],
		],
	},
	"inzynierska_east_wilenska": {
		"anchors": [
			Vector2(889.96, -2570.30), Vector2(912.03, -2604.96), Vector2(864.82, -2585.94), Vector2(897.34, -2633.59)
		],
		"ranges": [
			# Near Inżynierska, short low office
			[0, 9.3, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_FELT,
				[58.39, 16.39, 36.13, 16.99, 36.39, 30.32, 35.25, 35.47, 53.61, 35.47]],
			# Lower office rear workshop
			[0, 7.7, 1.8, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_SHED, PRAGA_NORTH_ROOF_GREY,
				[35.23, 35.53, 32.36, 54.96, 47.76, 58.83, 53.59, 35.53]],
			# Inżynierska depot entrance hall
			[1, 6.3, 2.1, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[61.90, 78.14, 73.86, 30.31, 68.75, 28.82, 69.15, 27.25, 58.45, 16.43, 43.86, 72.83]],
			# Depot yard entrance lodge
			[2, 3.2, 0.0, PragaNorthRoof.FLAT, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_FELT,
				[76.76, 23.83, 78.96, 15.89, 63.96, 16.31, 63.51, 16.78, 71.75, 21.87]],
			# Inżynierska depot north shed
			[3, 5.2, 1.9, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_BLUE,
				[91.28, 28.04, 87.13, 41.95, 88.33, 42.29, 87.44, 45.41, 86.23, 45.07, 83.75, 53.17, 84.95, 53.36, 84.06,
				 56.63, 82.85, 56.29, 81.90, 59.97, 99.86, 59.97, 108.18, 31.87, 94.80, 28.04]],
			# Inżynierska depot far shop
			[3, 6.9, 2.2, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[80.79, 64.25, 81.72, 64.59, 80.82, 67.71, 79.54, 67.30, 75.11, 82.15, 84.41, 85.06, 84.07, 86.27, 87.47,
				 87.34, 89.21, 90.71, 90.51, 91.17, 99.84, 60.03, 81.88, 60.03]],
		],
	},
	"inzynierska_east_listopada": {
		"anchors": [
			Vector2(847.31, -2608.64), Vector2(832.34, -2622.82), Vector2(809.65, -2645.17), Vector2(791.39, -2662.76)
		],
		"cuts": [Vector2(804.01, -2669.82)],
		"ranges": [
			# Inżynierska 6 stepped corner
			[0, 13.4, 3.3, PragaNorthRoof.HIP, PRAGA_NORTH_OCHRE, PRAGA_NORTH_ROOF_CLAY,
				[108.20, 31.80, 113.17, 14.98, 79.03, 15.89, 76.83, 23.85, 87.99, 27.35, 88.46, 26.14]],
			# Inżynierska 8 low infill
			[1, 6.5, 2.0, PragaNorthRoof.GABLE, PRAGA_NORTH_DARK_BRICK, PRAGA_NORTH_ROOF_FELT,
				[133.84, 13.98, 113.25, 14.98, 109.22, 28.83, 121.97, 28.44, 125.07, 28.96, 125.56, 28.45, 132.08, 29.91,
				 136.19, 16.81, 136.25, 15.91]],
			# Inżynierska 10 frontage
			[2, 18.0, 2.6, PragaNorthRoof.HIP, PRAGA_NORTH_SAND, PRAGA_NORTH_ROOF_GREY,
				[146.52, 25.76, 171.76, 25.54, 175.44, 12.76, 152.03, 13.65, 149.81, 14.81]],
			# Inżynierska 10 back wing
			[2, 17.0, 2.5, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_BRICK, PRAGA_NORTH_ROOF_GREY,
				[143.54, 35.71, 155.54, 39.06, 156.01, 36.99, 156.93, 37.34, 160.10, 26.78, 161.28, 25.84, 146.50, 25.84]],
			# Inżynierska 10 corner return
			[3, 16.1, 2.3, PragaNorthRoof.GABLE, PRAGA_NORTH_CREAM, PRAGA_NORTH_ROOF_GREY,
				[186.14, 26.96, 189.57, 15.70, 188.83, 13.34, 187.36, 12.73, 175.52, 12.76, 171.82, 25.55, 176.70, 26.96]],
			# 11 Listopada return wing
			[3, 16.1, 2.3, PragaNorthRoof.GABLE_TURN, PRAGA_NORTH_PUTTY, PRAGA_NORTH_ROOF_GREY,
				[176.92, 27.04, 179.28, 27.78, 176.08, 37.72, 169.48, 36.04, 165.29, 48.63, 169.41, 49.98, 167.45, 55.88,
				 176.47, 58.56, 186.12, 27.04]],
		],
	},
}


enum PragaNorthFace { BRICK, THIN, DRESSED, SLAB, INFILL, HALL }
enum PragaNorthHeads { NONE, LOWER, ARCH_TOP, ARCH_LOW, RIGHT_ARCH }

const PRAGA_NORTH_OLD_GLASS := Color("#4e555a")
const PRAGA_NORTH_STAIR_GLASS := Color("#7e7261")
const PRAGA_NORTH_ENTRY_GLASS := Color("#917052")
const PRAGA_NORTH_SHOP_GLASS := Color("#815746")
const PRAGA_NORTH_LETTERS := Color("#f5c796")

## Street rows give the signed range/edge, bay rhythm, upper floors and the
## photographed features. The yard rows give edge, columns, floors and stair
## position as a fraction of the wall. Chimneys use street survey coordinates.
const PRAGA_NORTH_DETAILS := {
	"wilenska_north_targowa": {
		"accent": Color("#514039"), "frame": Color("#e9e1d4"),
		"streets": [
			# Targowa 76, Targowa
			[Vector2i(0, 4), [1, 1, 1.2, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 4.1, "bal": [1, 3]}],
			[Vector2i(1, 12), [1, 1.2, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 4.1, "bal": [2], "shops": [Vector2(0.3, 1.12)]}],
			# Targowa 76, Wileńska
			[Vector2i(1, 1), [1.2, 1, 1, 1, 1, 1.1], 4, PragaNorthFace.DRESSED,
				{"base": 4.1, "bal": [1, 4], "entry": 0.51, "shops": [Vector2(0.2, 1.28), Vector2(0.81, 1.27)]}],
			# 3, Wileńska
			[Vector2i(2, 4), [1, 1, 1, 0.8, 1, 1, 1], 2, PragaNorthFace.BRICK,
				{"base": 3.25, "entry": 0.51, "word": "SKLEP", "shops": [Vector2(0.2, 1.3), Vector2(0.78, 1.44)]}],
			# 5, Wileńska
			[Vector2i(4, 1), [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.85, "bal": [2, 6], "gate": 0.53, "shops": [Vector2(0.16, 1.3), Vector2(0.82, 1.32)]}],
			# 7, Wileńska
			[Vector2i(8, 1), [1, 1, 1.12, 1, 1, 1, 1.12, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.8, "bal": [1, 7], "gate": 0.51, "shops": [Vector2(0.24, 1.28), Vector2(0.83, 1.5)]}],
		],
		"yards": [
			[Vector2i(3, 1), 3, 4, 0], [Vector2i(4, 3), 5, 4, 0.48], [Vector2i(5, 2), 5, 4, 0],
			[Vector2i(6, 1), 5, 4, 0], [Vector2i(7, 4), 5, 2, 0], [Vector2i(8, 3), 5, 4, 0.53],
			[Vector2i(9, 1), 5, 4, 0], [Vector2i(10, 1), 5, 4, 0], [Vector2i(11, 13), 6, 4, 0],
		],
		"stacks": [Vector3(2, 47, -17), Vector3(4, 66, -17), Vector3(8, 106, -17)],
	},
	"wilenska_north_inzynierska": {
		"accent": Color("#56443d"), "frame": Color("#e7ded0"),
		"streets": [
			# 9, Wileńska
			[Vector2i(0, 0), [1, 1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.72, "bal": [2, 7], "gate": 0.46, "shops": [Vector2(0.16, 1.32), Vector2(0.82, 1.25)]}],
			# 11, Wileńska
			[Vector2i(4, 0), [1, 1, 1.3, 1, 1, 1.3, 1, 1.3, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.85, "bal": [4], "gate": 0.5, "word": "CHLEB", "shops": [Vector2(0.18, 1.21), Vector2(0.8, 1.25)], "heads": PragaNorthHeads.RIGHT_ARCH}],
			# 13, Wileńska
			[Vector2i(8, 6), [1, 1, 1, 1.15, 1, 1, 1.15, 1, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.95, "bal": [1, 4, 7], "gate": 0.51, "shops": [Vector2(0.16, 1.55), Vector2(0.79, 1.45)], "heads": PragaNorthHeads.ARCH_TOP}],
		],
		"yards": [
			[Vector2i(0, 2), 5, 4, 0.46], [Vector2i(1, 1), 5, 4, 0], [Vector2i(2, 1), 5, 4, 0],
			[Vector2i(3, 3), 6, 4, 0], [Vector2i(4, 2), 5, 4, 0.51], [Vector2i(5, 1), 4, 4, 0],
			[Vector2i(6, 1), 4, 4, 0], [Vector2i(7, 2), 5, 3, 0], [Vector2i(8, 4), 3, 3, 0.48],
			[Vector2i(9, 6), 3, 4, 0], [Vector2i(10, 1), 5, 4, 0], [Vector2i(11, 6), 2, 2, 0],
		],
		"stacks": [Vector3(0, 138, -17), Vector3(4, 158, -17), Vector3(8, 182, -15)],
	},
	"wilenska_north_zaokopowa": {
		"accent": Color("#6b5750"), "frame": Color("#eeebe1"),
		"streets": [
			# 19, Wileńska
			[Vector2i(0, 7), [1, 1, 1, 1.1, 1, 1, 1, 1.2, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.55, "bal": [2, 6], "entry": 0.47, "shops": [Vector2(0.17, 1.38), Vector2(0.78, 1.4)]}],
			# 19, Inżynierska
			[Vector2i(0, 5), [1, 1.2, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.55, "bal": [1]}],
			[Vector2i(1, 4), [-0.8, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.3}],
			# 21, Wileńska
			[Vector2i(3, 1), [1, 1, 1.2, 1, 1.15, 1, 1.2, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.8, "bal": [3, 6], "gate": 0.52, "word": "CHLEB", "shops": [Vector2(0.15, 1.19), Vector2(0.84, 1.46)]}],
			# 23, Wileńska
			[Vector2i(4, 2), [1, 1, 1.15, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [3], "entry": 0.49, "shops": [Vector2(0.18, 1.2), Vector2(0.79, 1.15)]}],
			# 23, Zaokopowa
			[Vector2i(4, 4), [1, 1, 1.1], 3, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [0]}],
			[Vector2i(6, 0), [1, -0.7, 1, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [2], "gate": 0.57, "shops": [Vector2(0.19, 1.3)]}],
		],
		"yards": [
			[Vector2i(0, 2), 3, 3, 0.56], [Vector2i(1, 2), 2, 3, 0], [Vector2i(2, 2), 2, 3, 0],
			[Vector2i(3, 13), 2, 4, 0.47], [Vector2i(6, 4), 3, 3, 0], [Vector2i(7, 6), 4, 3, 0],
		],
		"stacks": [Vector3(0, 276, -14), Vector3(4, 326, -14), Vector3(6, 334, -28)],
	},
	"wilenska_north_konopacka": {
		"accent": Color("#5a4b47"), "frame": Color("#ede4d7"),
		"streets": [
			# 25, Wileńska
			[Vector2i(0, 1), [1, 1, 1, 1.2, 1, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [1, 5], "word": "KAWA", "shops": [Vector2(0.23, 1.57), Vector2(0.77, 1.43)]}],
			# 25, Zaokopowa
			[Vector2i(0, 4), [1, 1, 1.2], 4, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [1]}],
			[Vector2i(1, 4), [1, 1, 1, 1.2, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [4], "gate": 0.57, "shops": [Vector2(0.22, 1.34)]}],
			# 27, Wileńska
			[Vector2i(3, 1), [1, 1, 1.15, 1, 1, 1, 1, 1.15, 1, 1], 5, PragaNorthFace.DRESSED,
				{"base": 3.7, "bal": [3, 6], "gate": 0.5, "shops": [Vector2(0.15, 1.62), Vector2(0.83, 1.6)], "heads": PragaNorthHeads.LOWER}],
			# 29, Wileńska
			[Vector2i(9, 2), [1, 1, 1.15, 1, 1, 1.15, 1, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.78, "bal": [2, 6], "gate": 0.56, "shops": [Vector2(0.19, 1.32), Vector2(0.82, 1.22)]}],
			# 31, Wileńska
			[Vector2i(12, 0), [1, 1, 1.15, 1, 1, 1, 1.15, 1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.75, "bal": [2, 6], "gate": 0.52, "shops": [Vector2(0.17, 1.45), Vector2(0.81, 1.47)]}],
			# 31, Konopacka
			[Vector2i(12, 2), [1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.75, "bal": [1]}],
			[Vector2i(13, 5), [-1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.65}],
			[Vector2i(16, 3), [1, 1, 1, 1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.72, "bal": [1, 4]}],
		],
		"yards": [
			[Vector2i(0, 3), 5, 4, 0.5], [Vector2i(1, 2), 3, 4, 0], [Vector2i(2, 6), 3, 3, 0],
			[Vector2i(3, 3), 5, 4, 0.51], [Vector2i(6, 2), 2, 4, 0], [Vector2i(7, 1), 2, 4, 0],
			[Vector2i(8, 2), 6, 4, 0], [Vector2i(9, 0), 6, 4, 0], [Vector2i(10, 3), 2, 4, 0],
			[Vector2i(11, 3), 2, 4, 0], [Vector2i(12, 7), 3, 4, 0], [Vector2i(16, 1), 7, 4, 0],
		],
		"stacks": [Vector3(0, 365, -13), Vector3(3, 397, -13), Vector3(9, 429, -13), Vector3(12, 461, -13)],
	},
	"wilenska_north_srodkowa": {
		"accent": Color("#64483f"), "frame": Color("#ebe9dd"),
		"streets": [
			# 33, Konopacka
			[Vector2i(0, 4), [1, 1, 1.5], 4, PragaNorthFace.INFILL,
				{"base": 4.1, "entry": 0.65, "shops": [Vector2(0.22, 1.29)]}],
			[Vector2i(1, 1), [1, 1, 0.8], 4, PragaNorthFace.INFILL,
				{"base": 4.1, "shops": [Vector2(0.35, 1.41)]}],
			# 33, Wileńska
			[Vector2i(0, 0), [1, 1, 1, 1.4, 1, 1, 1, 1, 0.85], 4, PragaNorthFace.INFILL,
				{"base": 4.15, "word": "SKLEP", "shops": [Vector2(0.2, 1.7), Vector2(0.77, 1.6)]}],
			# 35, Wileńska
			[Vector2i(2, 2), [1, 1.5, 1, 1.4, 1, -0.85, 1.4], 5, PragaNorthFace.INFILL,
				{"base": 3.85, "bal": [1, 3, 5], "entry": 0.57, "shops": [Vector2(0.22, 1.31)]}],
			# 37/39, Wileńska
			[Vector2i(3, 2), [1, 1.25, 1, 1.25, 1, 1.25, 1, -0.9, 1, 1.25, 1, 1.25], 5, PragaNorthFace.INFILL,
				{"base": 3.95, "bal": [1, 3, 5, 7, 9], "entry": 0.59, "shops": [Vector2(0.18, 1.63), Vector2(0.79, 1.7)]}],
		],
		"yards": [
			[Vector2i(0, 2), 2, 4, 0.54], [Vector2i(1, 3), 3, 4, 0], [Vector2i(2, 0), 4, 5, 0],
			[Vector2i(3, 6), 7, 5, 0.52], [Vector2i(4, 7), 2, 5, 0], [Vector2i(4, 13), 2, 5, 0],
		],
		"stacks": [Vector3(0, 519, -23), Vector3(2, 539, -23)],
	},
	"wilenska_south_west": {
		"accent": Color("#77746b"), "frame": Color("#f0ece2"),
		"streets": [
			# 2, Wileńska
			[Vector2i(0, 7), [1.1, 1.0, 1.3, 1.0, 1.1], 3, PragaNorthFace.DRESSED,
				{"base": 3.76, "entry": 0.51, "heads": PragaNorthHeads.LOWER}],
			# 6, Wileńska head
			[Vector2i(1, 2), [1, 1, -0.75, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95}],
			# 6A, Wileńska head
			[Vector2i(2, 2), [1, 1, -0.75, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95}],
			# 6, west long side
			[Vector2i(1, 3), [1, 1.4, 1, 1, -0.8, 1, 1.4, 1, 1, 1, 1.4, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95, "bal": [1, 5, 9], "entry": 0.42, "stair": true}],
			# 6A, east long side
			[Vector2i(2, 1), [1, 1, 1.4, 1, 1, -0.8, 1, 1.4, 1, 1, 1.4, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95, "bal": [2, 6, 9], "entry": 0.44, "stair": true}],
		],
		"yards": [
			[Vector2i(0, 5), 4, 3, 0.48], [Vector2i(0, 6), 4, 3, 0], [Vector2i(1, 1), 11, 5, 0.47],
			[Vector2i(1, 0), 4, 4, 0], [Vector2i(2, 3), 11, 5, 0.51], [Vector2i(2, 0), 4, 4, 0],
		],
		"stacks": [Vector3(0, 218, 34)],
	},
	"wilenska_south_east": {
		"accent": Color("#596066"), "frame": Color("#f6f3eb"),
		"streets": [
			# 10/10A, Wileńska head
			[Vector2i(0, 1), [1, 1, -0.6, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 3.1}],
			# 10/10A, west long side
			[Vector2i(0, 2), [1], 4, PragaNorthFace.SLAB,
				{"base": 3.1}],
			[Vector2i(0, 4), [1.4, 1], 4, PragaNorthFace.SLAB,
				{"base": 3.1, "bal": [0]}],
			[Vector2i(0, 6), [1.4, 1, -0.8], 4, PragaNorthFace.SLAB,
				{"base": 3.1, "bal": [0], "entry": 0.63}],
			[Vector2i(1, 5), [1, 1.4, 1], 4, PragaNorthFace.SLAB,
				{"base": 3.1, "bal": [1]}],
			# 12 west, Wileńska head
			[Vector2i(2, 0), [1, 1, -0.8, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95}],
			# 12 east, Wileńska head
			[Vector2i(3, 2), [1, 1, -0.8, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95}],
			# 12 west slab, outer long side
			[Vector2i(2, 1), [1, 1, 1.35, 1, 1, -0.8, 1, 1.35, 1, 1, 1.35, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95, "bal": [2, 6, 9], "entry": 0.47}],
			# 12 east slab, Konopacka
			[Vector2i(3, 1), [1, 1.35, 1, 1, 1.35, 1, -0.8, 1, 1, 1.35, 1, 1], 4, PragaNorthFace.SLAB,
				{"base": 2.95, "bal": [1, 4, 8], "entry": 0.57}],
			# 14, Wileńska
			[Vector2i(4, 6), [1.35, 1, 1.35, 1, 1.35], 6, PragaNorthFace.INFILL,
				{"base": 3.6, "bal": [0, 2, 4], "shops": [Vector2(0.22, 2.03), Vector2(0.72, 2.03)]}],
			[Vector2i(4, 4), [1.35, 1, -0.7, 1.35, 1, 1.35], 6, PragaNorthFace.INFILL,
				{"base": 3.6, "bal": [0, 2, 4], "entry": 0.58, "word": "SKLEP", "shops": [Vector2(0.19, 1.86), Vector2(0.83, 1.7)]}],
			# 14, Konopacka return
			[Vector2i(4, 7), [1.3, 1, 1.3, -0.7, 1], 5, PragaNorthFace.INFILL,
				{"base": 3.6, "bal": [0, 2], "shops": [Vector2(0.25, 1.62)]}],
			[Vector2i(6, 0), [1.3, 1, 1.3], 5, PragaNorthFace.INFILL,
				{"base": 3.6, "bal": [0, 2], "entry": 0.51}],
		],
		"yards": [
			[Vector2i(0, 0), 7, 4, 0], [Vector2i(1, 1), 3, 4, 0], [Vector2i(1, 0), 3, 4, 0],
			[Vector2i(2, 3), 10, 5, 0], [Vector2i(2, 2), 4, 4, 0], [Vector2i(3, 3), 10, 5, 0],
			[Vector2i(3, 0), 4, 4, 0], [Vector2i(4, 0), 13, 5, 0.52], [Vector2i(5, 0), 6, 5, 0],
			[Vector2i(5, 1), 4, 4, 0], [Vector2i(6, 1), 4, 5, 0], [Vector2i(6, 2), 2, 4, 0],
		],
		"stacks": [],
	},
	"inzynierska_west_wilenska": {
		"accent": Color("#573d35"), "frame": Color("#e9ddd1"),
		"streets": [
			# 1, Wileńska
			[Vector2i(0, 0), [0.8, 0.8, 1, 1], 4, PragaNorthFace.THIN,
				{"base": 3.85, "bal": [2], "word": "BAR RYGIEL", "shops": [Vector2(0.69, 1.27)]}],
			[Vector2i(1, 5), [1.2, 1, 1, 0.8, 0.8], 4, PragaNorthFace.THIN,
				{"base": 3.85, "bal": [1], "shops": [Vector2(0.23, 1.04), Vector2(0.79, 1.14)]}],
			# 1, corner bevel
			[Vector2i(0, 1), [1.4], 4, PragaNorthFace.BRICK,
				{"base": 3.85, "bal": [0]}],
			# 1, Inżynierska
			[Vector2i(0, 2), [1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1.2, 1, 1], 4, PragaNorthFace.THIN,
				{"base": 3.85, "bal": [0, 3, 10], "gate": 0.57, "shops": [Vector2(0.12, 1.71), Vector2(0.34, 1.55), Vector2(0.8, 1.34)]}],
			# 3, Inżynierska
			[Vector2i(3, 7), [1.2, 1, 1, 1, 1.3, 1, 1, 1, 1.2], 5, PragaNorthFace.DRESSED,
				{"base": 4.0, "gate": 0.5, "heads": PragaNorthHeads.ARCH_LOW}],
			# 5, Inżynierska
			[Vector2i(6, 3), [1, 1, 1, 1.15, 1, 1, 1, 1, 1], 4, PragaNorthFace.THIN,
				{"base": 3.75, "bal": [2], "gate": 0.52, "shops": [Vector2(0.2, 1.32)]}],
			# 7, Inżynierska
			[Vector2i(7, 1), [1, 1, 1, 1.15, 1, 1, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.65, "bal": [2, 5], "gate": 0.45, "entry": 0.68}],
		],
		"yards": [
			[Vector2i(0, 4), 5, 4, 0.41], [Vector2i(1, 3), 2, 4, 0], [Vector2i(2, 1), 2, 3, 0],
			[Vector2i(3, 1), 2, 5, 0], [Vector2i(3, 5), 3, 5, 0], [Vector2i(6, 1), 5, 4, 0.55],
			[Vector2i(7, 3), 5, 4, 0.53], [Vector2i(8, 2), 5, 4, 0], [Vector2i(9, 1), 5, 4, 0],
			[Vector2i(10, 4), 4, 4, 0],
		],
		"stacks": [Vector3(0, 38, -18), Vector3(3, 80, -19), Vector3(6, 107, -19), Vector3(7, 133, -20)],
	},
	"inzynierska_west_listopada": {
		"accent": Color("#62504b"), "frame": Color("#eee8da"),
		"streets": [
			# 9, Inżynierska
			[Vector2i(0, 0), [1, 1, 1.1, 1, 1, 1.1, 1, 1, 1], 4, PragaNorthFace.BRICK,
				{"base": 3.8, "bal": [1, 6], "gate": 0.5, "word": "SKLEP", "shops": [Vector2(0.17, 1.3), Vector2(0.82, 1.43)]}],
			# 11, Inżynierska
			[Vector2i(4, 0), [1, 1, 1.2, 1, 1, 1.2], 4, PragaNorthFace.DRESSED,
				{"base": 3.9, "bal": [1, 4], "gate": 0.49, "shops": [Vector2(0.19, 1.4)]}],
			[Vector2i(6, 2), [1, 1, 1, 1, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.9, "bal": [1, 4], "entry": 0.59, "shops": [Vector2(0.22, 1.38)]}],
			# 11, 11 Listopada
			[Vector2i(6, 5), [1, 1, 1.15], 4, PragaNorthFace.DRESSED,
				{"base": 3.78, "bal": [1]}],
			[Vector2i(7, 4), [1, 1, 1, 1, 1.15, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.82, "bal": [1, 4], "gate": 0.56, "shops": [Vector2(0.2, 1.32)]}],
		],
		"yards": [
			[Vector2i(0, 2), 5, 4, 0.46], [Vector2i(1, 1), 4, 4, 0], [Vector2i(2, 1), 4, 4, 0],
			[Vector2i(3, 9), 5, 3, 0], [Vector2i(4, 2), 3, 4, 0.52], [Vector2i(5, 3), 2, 4, 0],
			[Vector2i(6, 6), 3, 4, 0], [Vector2i(7, 1), 3, 4, 0],
		],
		"stacks": [Vector3(0, 156, -18), Vector3(4, 181, -19), Vector3(6, 200, -18)],
	},
	"inzynierska_east_wilenska": {
		"accent": Color("#554a44"), "frame": Color("#cfc6b6"),
		"streets": [
			# Depot street lodge and doors
			[Vector2i(3, 1), [1.4, -0.8, 1.5, 1.5, 1], 1, PragaNorthFace.HALL,
				{"base": 1.45, "shops": [Vector2(0.76, 1.42)]}],
			# Workshop range facing the yard
			[Vector2i(2, 4), [1.2, 1.2, 1.2, -1.8, 1.5, 1.5], 1, PragaNorthFace.HALL,
				{"base": 2.77, "entry": 0.49, "shops": [Vector2(0.24, 2.22), Vector2(0.78, 2.15)]}],
			# Depot street lodge and doors
			[Vector2i(0, 0), [1.4, -0.8, 1.5, 1.5, 1], 1, PragaNorthFace.HALL,
				{"base": 3.35, "entry": 0.53}],
		],
		"yards": [
			[Vector2i(0, 3), 4, 2, 0], [Vector2i(1, 0), 4, 1, 0], [Vector2i(2, 3), 3, 1, 0],
			[Vector2i(4, 0), 3, 1, 0], [Vector2i(5, 3), 3, 1, 0],
		],
		"stacks": [],
	},
	"inzynierska_east_listopada": {
		"accent": Color("#624943"), "frame": Color("#eee4d1"),
		"streets": [
			# 6, Inżynierska
			[Vector2i(0, 1), [1, 1, 1.2, 1, 1.3, 1, 1.2, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.9, "bal": [2, 6], "gate": 0.52, "word": "BAR ZAWIAS", "shops": [Vector2(0.18, 1.56), Vector2(0.79, 1.64)]}],
			# 6, Mała
			[Vector2i(0, 0), [1, 1, 1.2, 1, 1], 3, PragaNorthFace.DRESSED,
				{"base": 3.9, "bal": [2], "entry": 0.6, "shops": [Vector2(0.22, 1.22)], "heads": PragaNorthHeads.LOWER}],
			# 8, Inżynierska
			[Vector2i(1, 0), [1, 1.4, 1.4, 1, 1, 1], 1, PragaNorthFace.BRICK,
				{"base": 2.93, "gate": 0.52, "shops": [Vector2(0.24, 1.44), Vector2(0.78, 1.51)]}],
			# 10, Inżynierska
			[Vector2i(2, 2), [1, 1, 1.25, 1, 1, 1.25, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.82, "bal": [1, 4], "entry": 0.48, "shops": [Vector2(0.23, 1.27)]}],
			[Vector2i(4, 3), [1, 1.25, 1, 1], 4, PragaNorthFace.DRESSED,
				{"base": 3.8, "bal": [1, 2], "entry": 0.54}],
			# 10, 11 Listopada
			[Vector2i(4, 0), [1, 1, 1, 1.2], 4, PragaNorthFace.DRESSED,
				{"base": 3.82, "bal": [1]}],
			[Vector2i(5, 7), [1, 1, 1, 1.2, 1, 1, 1, 1], 4, PragaNorthFace.THIN,
				{"base": 3.82, "bal": [2, 6], "gate": 0.5, "shops": [Vector2(0.17, 1.57)]}],
		],
		"yards": [
			[Vector2i(0, 5), 5, 3, 0.5], [Vector2i(1, 2), 3, 1, 0], [Vector2i(2, 0), 5, 4, 0.52],
			[Vector2i(3, 5), 3, 4, 0], [Vector2i(4, 6), 2, 4, 0], [Vector2i(5, 3), 3, 4, 0],
		],
		"stacks": [Vector3(0, 98, 22), Vector3(2, 163, 19), Vector3(4, 181, 20)],
	},
}


## Suppress each original shell as a whole. Only centres which lie in their own
## courtyard need extra cuts, so the side-street and station blocks keep their runs.
func _find_praga_north_frontages() -> void:
	var anchors: Array[Vector2] = []
	for block: Dictionary in PRAGA_NORTH_FRONTAGES.values():
		anchors.append_array(block["anchors"])
	var by_anchor := {}
	var search := Rect2(660.0, -2780.0, 615.0, 450.0)
	for bld: Dictionary in data["buildings"]:
		var points: Array = bld["p"]
		if points.size() < 6 or not search.has_point(Vector2(points[0], points[1])) or float(bld["mh"]) >= 0.5:
			continue
		var ring := _pts(points)
		var bounds := _box_of([ring])
		for at: Vector2 in anchors:
			if not by_anchor.has(at) and bounds.has_point(at) and Geometry2D.is_point_in_polygon(at, ring):
				by_anchor[at] = ring
	for key: String in PRAGA_NORTH_FRONTAGES:
		var block: Dictionary = PRAGA_NORTH_FRONTAGES[key]
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in block["anchors"]:
			var ring: PackedVector2Array = by_anchor.get(at, PackedVector2Array())
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != block["anchors"].size():
			continue
		for at: Vector2 in block.get("cuts", []):
			outlines.append(_square(at, 0.24))
		_add_site(key, outlines)
		sites[-1]["quiet"] = true


func _build_praga_north_frontage(site: Dictionary) -> void:
	var key: String = site["key"]
	var block: Dictionary = PRAGA_NORTH_FRONTAGES[key]
	var zone: Array = site["zone"]
	var on_wilenska := key.begins_with("wilenska_")
	var origin := WILENSKA_STREET_ORIGIN if on_wilenska else INZYNIERSKA_STREET_ORIGIN
	var axis := WILENSKA_STREET_AXIS if on_wilenska else INZYNIERSKA_STREET_AXIS
	kit_front(origin, origin + axis)
	_mode = M_STONE
	var grades: Array[float] = []
	var rings: Array[PackedVector2Array] = []
	for i in block["anchors"].size():
		grades.append(_ground_under(zone[i]))
	for range_data: Array in block["ranges"]:
		_g = grades[int(range_data[0])]
		var plan := _pts(range_data[6])
		var ring := PackedVector2Array()
		for p: Vector2 in plan:
			ring.append(_wl(p))
		rings.append(ring)
		var eave := _g + float(range_data[1])
		var rise: float = range_data[2]
		var shape: int = range_data[3]
		var wall: Color = range_data[4]
		var roof: Color = range_data[5]
		var grounded := range_data.size() == 7
		var foot := _g - 1.2 if grounded else _g + float(range_data[7])
		_prism(ring, foot, eave, wall, roof if shape == PragaNorthRoof.FLAT else Color.TRANSPARENT)
		if grounded:
			_collide(ring)
		if shape != PragaNorthRoof.FLAT:
			_praga_north_roof(plan, eave, rise, shape, wall, roof)
	_praga_north_facades(key, block, rings, grades, origin, axis)


## A planar roof split into gable, hip or mansard slopes. Clip each slope to the
## same ring as the walls so chamfered corners and yard notches keep their shape.
func _praga_north_roof(plan: PackedVector2Array, eave: float, rise: float, shape: int,
		wall: Color, roof: Color, padding := 2.0) -> void:
	var bounds := _box_of([plan]).grow(padding - 2.0)
	var across := shape in [PragaNorthRoof.GABLE_TURN, PragaNorthRoof.MANSARD_TURN] 			or (shape == PragaNorthRoof.HIP and bounds.size.y > bounds.size.x)
	var along := Vector2.DOWN if across else Vector2.RIGHT
	var cross := Vector2.RIGHT if across else Vector2.DOWN
	var u0 := bounds.position.dot(along)
	var u1 := bounds.end.dot(along)
	var v0 := bounds.position.dot(cross)
	var v1 := bounds.end.dot(cross)
	var depth := v1 - v0
	var mid := (v0 + v1) * 0.5
	var p0 := along * u0 + cross * v0
	var p1 := along * u1 + cross * v0
	var p2 := along * u1 + cross * v1
	var p3 := along * u0 + cross * v1
	if shape == PragaNorthRoof.HIP:
		var hip := minf(depth * 0.5, (u1 - u0) * 0.37)
		var r0 := along * (u0 + hip) + cross * mid
		var r1 := along * (u1 - hip) + cross * mid
		_praga_north_slope(plan, PackedVector2Array([p0, p1, r1, r0]), eave, p0, cross * (rise * 2.0 / depth), wall, roof)
		_praga_north_slope(plan, PackedVector2Array([p2, p3, r0, r1]), eave, p2, -cross * (rise * 2.0 / depth), wall, roof)
		_praga_north_slope(plan, PackedVector2Array([p3, p0, r0]), eave, p0, along * (rise / hip), wall, roof)
		_praga_north_slope(plan, PackedVector2Array([p1, p2, r1]), eave, p1, -along * (rise / hip), wall, roof)
		return
	var profile := [Vector2(0.0, 0.0), Vector2(0.5, 1.0), Vector2(1.0, 0.0)]
	if shape in [PragaNorthRoof.MANSARD, PragaNorthRoof.MANSARD_TURN]:
		profile = [Vector2(0.0, 0.0), Vector2(0.18, 0.80), Vector2(0.5, 1.0),
			Vector2(0.82, 0.80), Vector2(1.0, 0.0)]
	for i in profile.size() - 1:
		var start: Vector2 = profile[i]
		var end: Vector2 = profile[i + 1]
		var a := along * u0 + cross * lerpf(v0, v1, start.x)
		var b := along * u1 + cross * lerpf(v0, v1, start.x)
		var inset := cross * depth * (end.x - start.x)
		var gradient := cross * ((end.y - start.y) * rise / inset.length())
		_praga_north_slope(plan, PackedVector2Array([a, b, b + inset, a + inset]),
			eave + start.y * rise, a, gradient, wall, roof, eave)


func _praga_north_slope(plan: PackedVector2Array, face: PackedVector2Array, y: float, origin: Vector2,
		gradient: Vector2, wall: Color, roof: Color, eave := -INF) -> void:
	var base := y if eave == -INF else eave
	var world_gradient := _a * gradient.x + _b * gradient.y
	var normal := Vector3(-world_gradient.x, 1.0, -world_gradient.y).normalized()
	for piece: PackedVector2Array in Geometry2D.intersect_polygons(plan, face):
		var verts := PackedVector3Array()
		for p: Vector2 in piece:
			var at := _wl(p)
			verts.append(Vector3(at.x, y + (p - origin).dot(gradient), at.y))
		var indices := Geometry2D.triangulate_polygon(piece)
		for i in range(0, indices.size(), 3):
			var a := verts[indices[i]]
			var b := verts[indices[i + 1]]
			var c := verts[indices[i + 2]]
			if (b - a).cross(c - a).length_squared() > 0.00000001:
				_tri(a, b, c, normal, roof, -Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0)
		for i in piece.size():
			var j := (i + 1) % piece.size()
			var a := verts[i]
			var b := verts[j]
			if maxf(a.y, b.y) <= base + 0.008 or a.distance_to(b) < 0.02:
				continue
			# Close the roof where a sloping plane meets an outside wall.
			var midpoint := piece[i].lerp(piece[j], 0.5)
			var out := _out(piece, piece[i], piece[j])
			if Geometry2D.is_point_in_polygon(midpoint + out * 0.012, plan):
				continue
			var world_out := _a * out.x + _b * out.y
			var n := Vector3(world_out.x, 0.0, world_out.y)
			var foot_a := Vector3(a.x, base, a.z)
			var foot_b := Vector3(b.x, base, b.z)
			if a.y > base + 0.008:
				_tri(foot_a, b, a, n, wall, -Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0, false)
			if b.y > base + 0.008:
				_tri(foot_a, foot_b, b, n, wall, -Vector2.ONE, -Vector2.ONE, -Vector2.ONE, -1.0, false)


func _praga_north_facades(key: String, block: Dictionary, rings: Array[PackedVector2Array],
		grades: Array[float], origin: Vector2, axis: Vector2) -> void:
	var detail: Dictionary = PRAGA_NORTH_DETAILS[key]
	var accent: Color = detail["accent"]
	var frame: Color = detail["frame"]
	var profile: String = "industrial" if key == "inzynierska_east_wilenska" else "flats_warm"
	for front: Array in detail["streets"]:
		var edge: Vector2i = front[0]
		var range_data: Array = block["ranges"][edge.x]
		_g = grades[int(range_data[0])]
		var width := _praga_north_face(rings[edge.x], edge.y, profile, range_data[1])
		_praga_north_street(width, range_data[1], range_data[4], front, accent, frame)
	for yard: Array in detail["yards"]:
		var edge: Vector2i = yard[0]
		var range_data: Array = block["ranges"][edge.x]
		_g = grades[int(range_data[0])]
		var width := _praga_north_face(rings[edge.x], edge.y, profile, range_data[1])
		_praga_north_yard(width, range_data[1], yard, frame)
	kit_front(origin, origin + axis)
	for stack: Vector3 in detail["stacks"]:
		var range_data: Array = block["ranges"][int(stack.x)]
		_g = grades[int(range_data[0])]
		var eave := _g + float(range_data[1])
		kit_chimney(stack.y, stack.z, eave - 0.22, float(range_data[2]) + 0.95,
				PRAGA_NORTH_DARK_BRICK, 0.77)


## Set the facade frame from the signed range, including returns and bevels.
func _praga_north_face(ring: PackedVector2Array, edge: int, profile: String, height: float) -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_face(0.03)
	kit_night(profile, height)
	if profile == "flats_warm":
		kit_flat(6.0) # Profile: flats_warm
	return width


func _praga_north_street(width: float, height: float, wall: Color, front: Array, accent: Color,
		frame: Color) -> void:
	var rhythm: Array = front[1]
	var floors: int = front[2]
	var style: int = front[3]
	var look: Dictionary = front[4]
	var ground := float(look.get("base", 3.7))
	var trim := wall.lerp(frame, 0.35)
	var bar := Bars.MULLION
	var sill := style != PragaNorthFace.SLAB and style != PragaNorthFace.INFILL
	if style == PragaNorthFace.DRESSED:
		bar = Bars.TEE
	elif style == PragaNorthFace.THIN or style == PragaNorthFace.HALL:
		bar = Bars.NONE
	# Split the old shop plaster from the upper brick or render. The raised kit
	# layers sit above that field and leave the old wall and roof undisturbed.
	var base_col := wall.lerp(accent, 0.30 if style == PragaNorthFace.DRESSED else 0.43)
	_kquad(0.10, width - 0.10, _g - 0.18, _g + ground - 0.12, 0.025, base_col)
	kit_shade(0.15, width - 0.15, _g + height - 0.05, 0.27, wall)
	kit_ledge(0.22, width - 0.22, _g + height - 0.10, 0.17, wall.lerp(trim, 0.45), 0.17)
	var inset := minf(0.50, width * 0.075)
	var centres := kit_rhythm(inset, width - inset, rhythm)
	var widths: Array[float] = []
	var total := 0.0
	for weight: float in rhythm:
		total += absf(weight)
	for weight: float in rhythm:
		if weight > 0.0:
			widths.append((width - 2.0 * inset) * weight / total)
	_praga_north_upper(centres, widths, floors, height, ground, style, look, wall, trim, frame, accent, bar, sill)
	_praga_north_ground(width, height, ground, centres, widths, style, look, base_col, frame, accent)
	if look.has("stair"):
		var cursor := inset
		for weight: float in rhythm:
			var span := (width - 2.0 * inset) * absf(weight) / total
			if weight < 0.0:
				kit_stair_strip(cursor + span * 0.5, _g + ground + 0.32, _g + height - 0.74, 0.33,
						frame, PRAGA_NORTH_STAIR_GLASS, 3.25)
				break
			cursor += span


func _praga_north_upper(centres: Array[float], widths: Array[float], floors: int, height: float,
		ground: float, style: int, look: Dictionary, wall: Color, trim: Color, frame: Color,
		accent: Color, bar: Bars, sill: bool) -> void:
	var step := (height - ground - 0.45) / float(floors)
	var balconies: Array = look.get("bal", [])
	var heads: int = look.get("heads", PragaNorthHeads.NONE)
	var older := style in [PragaNorthFace.THIN, PragaNorthFace.BRICK, PragaNorthFace.DRESSED]
	var glass := PRAGA_NORTH_OLD_GLASS if older else PAL_GLASS_STEEL
	for row in floors:
		var floor_y := _g + ground + float(row) * step
		for i in centres.size():
			var u := centres[i]
			var slot := widths[i]
			var hw := minf(0.72 if older else 0.88, slot * 0.27)
			if style == PragaNorthFace.INFILL and i in balconies:
				kit_loggia(u, floor_y + 0.30, minf(step - 0.40, 2.54), minf(slot * 0.43, 1.26),
						Rail.GLASS, accent.lightened(0.22), wall, glass)
				continue
			var balcony := i in balconies and row < 2
			var y := floor_y + (0.26 if balcony else minf(0.88, step * 0.23))
			var h := minf(2.12 if older else 1.85, step - 0.92) + (0.15 if row == 0 else 0.0)
			if balcony:
				h += 0.30
			if row == floors - 1 and older:
				h -= 0.20
			var head := Head.NONE
			if heads == PragaNorthHeads.LOWER and row == 0:
				head = Head.HOOD
			elif ((heads == PragaNorthHeads.ARCH_TOP and row == floors - 1)
					or (heads == PragaNorthHeads.RIGHT_ARCH and row == floors - 1 and i >= centres.size() - 3)
					or (heads == PragaNorthHeads.ARCH_LOW and row < 2)):
				head = Head.ARCH
			var clearance := hw + 0.22 if head == Head.ARCH else 0.77
			h = clampf(h, 0.42, maxf(0.43, _g + height - y - clearance))
			if head != Head.NONE and row + 1 < floors:
				var next_sill := floor_y + step + (0.26 if balcony else minf(0.88, step * 0.23))
				h = minf(h, next_sill - y - maxf(clearance, 0.98))
			if head != Head.NONE and slot > 1.5:
				kit_tenement_window(u, y, h, hw, frame, trim, head, glass, bar)
			else:
				kit_casement(u, y, h, hw, frame, glass, bar, sill)
			if balcony:
				var half := minf(slot * 0.43, hw + 0.55)
				var rail := Rail.SOLID if style == PragaNorthFace.SLAB else Rail.SCREEN
				kit_balcony_run(u - half, u + half, y - 0.08, rail, accent, wall.darkened(0.18),
						0.76 if older else 0.95, Color.TRANSPARENT if row == 0 else wall)


func _praga_north_ground(width: float, height: float, ground: float, centres: Array[float],
		widths: Array[float], style: int, look: Dictionary, wall: Color, frame: Color, accent: Color) -> void:
	var gate := width * float(look.get("gate", 0.0))
	var entry := width * float(look.get("entry", 0.0))
	var gate_hw := minf(1.35, width * 0.09)
	var occupied: Array[Vector2] = []
	if gate > 0.0:
		var spring := minf(2.75, ground - gate_hw - 0.34)
		kit_gateway(gate, _g + 0.03, spring, gate_hw, wall.darkened(0.2))
		kit_crown_band(_g + spring - 0.24, _g + spring - 0.05, PRAGA_NORTH_ENTRY_GLASS,
				gate - gate_hw * 0.57, gate + gate_hw * 0.57)
		occupied.append(Vector2(gate, gate_hw + 0.36))
	if entry > 0.0:
		var hw := minf(0.89, width * 0.13)
		_kquad(entry - hw, entry + hw, _g + 0.06, _g + 2.62, 0.068, accent)
		kit_lobby(entry - hw + 0.10, entry + hw - 0.10, 2.52, PRAGA_NORTH_ENTRY_GLASS)
		occupied.append(Vector2(entry, hw + 0.08))
	var word: String = look.get("word", "")
	var shops: Array = look.get("shops", [])
	for k in shops.size():
		var bay: Vector2 = shops[k]
		var centre := bay.x * width
		var half := minf(bay.y, minf(centre, width - centre) - 0.25)
		for other: Vector2 in occupied:
			half = minf(half, absf(centre - other.x) - other.y - 0.18)
		if half < 0.38:
			continue
		var head := _g + clampf(ground - 0.78, 0.92, height - 1.02)
		var bottom := _g + 0.12
		var fascia := accent.lerp(wall, 0.12 + 0.26 * float(k % 2))
		var signed_shop := k == 0 and not word.is_empty()
		var awning := accent.lerp(PRAGA_NORTH_ROOF_RUST, 0.38) if signed_shop else Color.TRANSPARENT
		kit_shopfront(centre, bottom, head, half, accent, PRAGA_NORTH_SHOP_GLASS, fascia, awning)
		if signed_shop:
			var ground_y := _g
			_g = bottom + 0.27
			kit_lobby(centre - half + 0.10, centre + half * 0.40 - 0.06,
					head - _g - 0.12, PRAGA_NORTH_SHOP_GLASS, true)
			_g = ground_y
			_praga_north_fascia(word, centre, head, half)
		occupied.append(Vector2(centre, half + 0.15))
	if style == PragaNorthFace.HALL:
		return
	for i in centres.size():
		var u := centres[i]
		var half := minf(0.49, widths[i] * 0.24)
		if widths[i] < 1.15:
			continue
		var clear := true
		for slot: Vector2 in occupied:
			if absf(u - slot.x) < slot.y + half + 0.34:
				clear = false
				break
		if clear:
			kit_casement(u, _g + 1.04, minf(1.77, ground - 1.43), half, frame.darkened(0.09),
					PRAGA_NORTH_OLD_GLASS, Bars.MULLION, false)


## The original game words are shallow letter strokes in the shared lamp surface.
func _praga_north_fascia(word: String, centre: float, head: float, half: float) -> void:
	var pixels := PixelFont.width(word)
	var size := minf(0.067, (half * 2.0 - 0.20) / float(pixels))
	var start := centre - float(pixels) * size * 0.5
	var ink := PackedByteArray()
	ink.resize(pixels * PixelFont.ROWS)
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void: ink[row * pixels + x] = 1)
	for row in PixelFont.ROWS:
		var x := 0
		while x < pixels:
			if ink[row * pixels + x] == 0:
				x += 1
				continue
			var left := x
			while x < pixels and ink[row * pixels + x] != 0:
				x += 1
			var top := head + 0.54 - (row - PixelFont.BODY) * size
			_kquad(start + float(left) * size, start + float(x) * size, top - size, top,
					_face + 0.13, PRAGA_NORTH_LETTERS, M_LAMP)
	kit_edge_line(Vector2(centre - half + 0.17, head + 0.63),
			Vector2(centre + half - 0.17, head + 0.63), PRAGA_NORTH_LETTERS, 0.045)


func _praga_north_yard(width: float, height: float, row: Array, frame: Color) -> void:
	var cols := _spread(0.5, width - 0.5, int(row[1]))
	var floors: int = row[2]
	var stair := width * float(row[3])
	var sills: Array[float] = []
	var step := (height - 1.1) / float(floors)
	for i in floors:
		sills.append(_g + 1.12 + float(i) * step)
	if stair > 0.0:
		var keep: Array[float] = []
		for u: float in cols:
			if absf(u - stair) > 1.15:
				keep.append(u)
		cols = keep
		kit_stair_strip(stair, _g + 1.02, _g + height - 0.76, 0.43, frame.darkened(0.22),
				PRAGA_NORTH_STAIR_GLASS, 3.28)
	kit_panes(cols, sills, minf(0.98, width / (int(row[1]) + 1.0) * 0.45),
			minf(1.68, step * 0.56), PRAGA_NORTH_OLD_GLASS)

# --- Kawęczyńska and the start of Radzymińska (N16) -----------------------------------------

## Mapped anchors own the old shells. Heights are measured above each building's ground.
## Each row is [anchor, eave, rise, wall, roof], with explicit plans for split roofs.
const N16_PLOTS := {
	"kaweczynska_west_south": [
		# Datyner front and courtyard wings.
		[Vector2(1798.5, -2366.0), 16.8, 3.4, Color("#aa9d8a"), Color("#58595d"), [
			[16.8, 3.4, [1777.5, -2370.4, 1806.2, -2384.4, 1811.7, -2373.5, 1783.2, -2359.5], false],
			[16.1, 3.1, [1783.25, -2359.4, 1790.8, -2363.0, 1795.0, -2352.5, 1788.3, -2349.1], false],
			[16.0, 2.9, [1805.75, -2370.55, 1811.7, -2373.45, 1816.7, -2363.4, 1811.1, -2360.6], false],
		]],
		# Datyner rear link.
		[Vector2(1814.0, -2355.0), 4.2, 0.0, Color("#a69583"), Color("#626062")],
		# Brick slot block east of no. 4.
		[Vector2(1821.0, -2366.0), 6.2, 0.0, Color("#ae7963"), Color("#59595c"), [], [
			[6.2, 19.2, Color("#59595c"), [1806.3, -2384.3, 1809.0, -2385.6,
				1809.6, -2384.45, 1811.15, -2385.2, 1810.55, -2386.35, 1813.65, -2387.86,
				1826.4, -2362.4, 1829.2, -2363.6, 1831.65, -2358.38, 1821.75, -2353.53]],
		]],
		# Courtyard infill by the east side street.
		[Vector2(1841.0, -2374.0), 15.2, 0.0, Color("#a87e6c"), Color("#656570"), [], [
			[15.2, 19.2, Color("#5e606c"), [1849.7, -2403.7, 1864.2, -2374.9, 1845.4, -2366.2, 1838.2, -2380.8, 1846.1, -2384.8, 1840.4, -2397.5]],
			[19.2, 21.5, Color("#6a6770"), [1852.2, -2382.5, 1856.0, -2384.3, 1858.3, -2379.1, 1854.6, -2377.3]],
		]],
	],
	"kaweczynska_west_north": [
		# No. 7.
		[Vector2(1834.0, -2436.5), 13.0, 3.8, Color("#956e5c"), Color("#595960")],
		# No. 9 former pasta works.
		[Vector2(1874.5, -2454.0), 9.0, 3.2, Color("#a66851"), Color("#5f626a")],
		# Low link behind the works and no. 15.
		[Vector2(1899.0, -2467.5), 4.8, 0.0, Color("#8e7e72"), Color("#646269")],
		# No. 15 street range.
		[Vector2(1917.5, -2469.0), 16.0, 3.4, Color("#b1967f"), Color("#5c5a61")],
		# No. 17 at Folwarczna.
		[Vector2(1937.5, -2476.5), 13.5, 3.4, Color("#b8a28c"), Color("#64646b")],
	],
	"kaweczynska_12": [
		# Former school at no. 12.
		[Vector2(1938.0, -2431.0), 17.8, 0.0, Color("#a37f6b"), Color("#676771")],
		# Low west entrance attachment.
		[Vector2(1927.0, -2437.5), 4.7, 0.0, Color("#a08475"), Color("#6e6868")],
	],
	"kaweczynska_depot_front": [
		# No. 16 tram depot administration and housing.
		[Vector2(2005.0, -2466.0), 15.5, 5.0, Color("#d4bd8a"), Color("#a05849"), [
			[15.5, 5.0, [1980.0, -2466.4, 2019.9, -2485.7, 2026.6, -2472.3, 1986.7, -2453.5], true],
			[14.9, 5.2, [1986.8, -2453.4, 1998.8, -2459.1, 2004.95, -2446.15, 1992.95, -2440.45], true],
		]],
		# No. 18.
		[Vector2(2033.5, -2481.0), 10.6, 3.2, Color("#8d6552"), Color("#64646c")],
		# Brick guardhouse at the entrance to the depot yard.
		[Vector2(1999.0, -2434.7), 4.3, 0.0, Color("#965f49"), Color("#77544b")],
	],
	"kaweczynska_east_south": [
		# Western plaster tenement.
		[Vector2(2077.5, -2502.5), 13.0, 3.8, Color("#a59f92"), Color("#5f6069")],
		# Brick tenement and gateway.
		[Vector2(2100.0, -2511.0), 10.0, 3.8, Color("#946a55"), Color("#5b5d66")],
		# Single-storey east connector.
		[Vector2(2110.0, -2520.0), 3.9, 0.6, Color("#8d7468"), Color("#68666a")],
		# Narrow north–south courtyard wing.
		[Vector2(2120.0, -2505.5), 15.4, 2.6, Color("#997663"), Color("#60616a")],
		# West yard return.
		[Vector2(2074.5, -2485.0), 7.0, 2.0, Color("#a0988c"), Color("#5c5e65")],
		# Detached rear range on the west plot.
		[Vector2(2063.0, -2479.5), 10.1, 3.6, Color("#a18c79"), Color("#66666b")],
		# Burke plot masonry range. The timber outbuilding has its own site.
		[Vector2(2138.5, -2513.0), 12.8, 2.7, Color("#9b6b57"), Color("#646267")],
	],
	"kaweczynska_music_school": [
		# Music school at no. 23/25.
		[Vector2(2037.0, -2537.0), 15.0, 0.0, Color("#dbd5c6"), Color("#98594d"), [
			[15.0, 0.0, [2021.0, -2521.0, 2014.5, -2534.6, 2024.6, -2539.4,
				2022.25, -2544.5, 2039.8, -2552.8, 2042.25, -2547.7, 2052.8, -2552.7,
				2059.2, -2539.1], false],
		], [
			[15.0, 17.0, Color("#89574e"), [2025.6, -2533.4, 2046.2, -2543.2,
				2047.45, -2540.6, 2026.9, -2530.8]],
		]],
	],
	"kaweczynska_east_north": [
		# Eastern cream four-storey front.
		[Vector2(2167.5, -2591.5), 12.8, 3.0, Color("#ded7c7"), Color("#656771")],
		# Narrow brick courtyard return.
		[Vector2(2162.5, -2609.0), 10.0, 2.2, Color("#9a715f"), Color("#66666a")],
	],
	"radzyminska_corner": [
		# No. 2 corner tenement.
		[Vector2(1768.0, -2394.5), 18.4, 3.5, Color("#c4bdae"), Color("#555a64")],
		# Small east service link.
		[Vector2(1783.0, -2402.0), 3.7, 0.5, Color("#aaa297"), Color("#626166")],
		# No. 4 low street shops.
		[Vector2(1773.5, -2418.5), 3.8, 0.0, Color("#8d8276"), Color("#555865")],
		# Yard return behind the shops.
		[Vector2(1786.5, -2426.0), 3.8, 0.0, Color("#9d9384"), Color("#656972")],
		# Low yard shop footprint.
		[Vector2(1795.5, -2413.0), 3.4, 0.0, Color("#a49b8c"), Color("#62656a")],
	],
	"radzyminska_east_folwarczna": [
		# Southwest wing of the new Radzymińska building.
		[Vector2(1808.0, -2472.5), 19.3, 0.0, Color("#a98774"), Color("#686672")],
		# Main C-shaped infill south of Folwarczna.
		[Vector2(1834.0, -2468.0), 19.5, 0.0, Color("#a47d6e"), Color("#656977"), [], [
			[19.5, 20.8, Color("#747683"), [1811.6, -2502.2, 1816.1, -2499.7, 1813.7, -2495.1, 1809.3, -2497.6]],
			[19.5, 21.2, Color("#747683"), [1838.2, -2479.7, 1841.8, -2477.8, 1838.9, -2472.5, 1835.35, -2474.4]],
		]],
	],
	"radzyminska_wolominska": [
		# Radzymińska and Wołomińska infill.
		[Vector2(1888.0, -2606.5), 19.2, 0.0, Color("#ad896f"), Color("#5d6370")],
		# Joined Radzymińska infill range.
		[Vector2(1876.5, -2630.0), 19.0, 0.0, Color("#a99c8a"), Color("#5b626e")],
	],
	"radzyminska_east_north": [
		# South masonry tenement.
		[Vector2(1890.0, -2649.0), 10.8, 2.9, Color("#96745e"), Color("#5e6168")],
		# Middle housing range.
		[Vector2(1908.5, -2661.5), 16.0, 3.5, Color("#a79884"), Color("#5c5f66")],
		# Stepped white corner block.
		[Vector2(1919.0, -2698.0), 16.8, 0.0, Color("#ded8cc"), Color("#656a75"), [], [
			[16.8, 19.2, Color("#626973"), [1906.55, -2691.0, 1916.8, -2711.7, 1920.1, -2710.1, 1921.1, -2709.4, 1920.7, -2708.2, 1925.2, -2706.1, 1921.4, -2697.9, 1917.8, -2689.1, 1914.0, -2687.1]],
			[16.8, 25.6, Color("#526675"), [1924.0, -2704.4, 1936.1, -2716.6, 1942.0, -2705.1, 1928.65, -2698.55, 1927.7, -2700.5, 1922.95, -2698.2]],
			[25.6, 27.0, Color("#747780"), [1930.5, -2709.1, 1933.5, -2710.65, 1934.9, -2707.9, 1931.9, -2706.3]],
		]],
		# Rear podium at the white block.
		[Vector2(1928.0, -2693.0), 4.0, 0.0, Color("#916d60"), Color("#676a76")],
		# Blue-roof housing near the north edge.
		[Vector2(1953.5, -2687.0), 14.5, 1.5, Color("#b9a188"), Color("#4c6275")],
	],
	"radzyminska_west_north": [
		# South shop tenement.
		[Vector2(1860.5, -2678.5), 16.0, 2.5, Color("#b19c88"), Color("#646067")],
		# Second shop tenement.
		[Vector2(1865.5, -2689.5), 16.0, 2.8, Color("#9b8273"), Color("#585b64")],
		# Low arched corner shop.
		[Vector2(1871.5, -2699.0), 7.4, 2.1, Color("#a08c78"), Color("#65616a")],
		# South house of the north trio.
		[Vector2(1880.5, -2721.5), 14.5, 2.5, Color("#c4b7a5"), Color("#656671")],
		# Brick middle house of the north trio.
		[Vector2(1888.5, -2733.5), 16.2, 3.6, Color("#a17b69"), Color("#60616a")],
		# North house of the trio.
		[Vector2(1897.0, -2745.5), 16.2, 3.7, Color("#a39a8c"), Color("#66676e")],
	],
}


enum N16Face { PLASTER, BRICK, WORKS, INFILL, SCHOOL, RETAIL, TIMBER, DEPOT }

# A front has [range, outline edges, bay widths, upper floors, treatment, features].
# Edge runs on stepped plans use the same rhythm across their separate wall planes.
# Feature indices include the negative widths in the rhythm.
const N16_FRONTS := {
	"kaweczynska_west_south": {
		0: [[0, [0], [1, 1, 1.25, 1, 1, 1.25, 1, 1, 1], 4, N16Face.PLASTER,
			{"gate": 4, "lobby": 4, "stairs": 4, "rails": [2, 5], "shops": {1: "", 6: "CUKIERNIA", 7: ""}}]],
		2: [[0, [1], [-2, 1, -2], 0, N16Face.BRICK, {"gate": 1, "arch": true, "gate_width": 1.85}],
			[1, [0, 2, 4], [-2, 1, -2], 4, N16Face.BRICK, {}]],
		3: [[0, [10], [1, 2, 1, 1, 2, 1, 1], 4, N16Face.INFILL, {}],
			[1, [5], [1, 2, 1], 1, N16Face.INFILL, {}]],
	},
	"kaweczynska_west_north": {
		0: [[0, [1], [1, 1, 1.3, 1, 1, 1.3, 1, 1], 3, N16Face.BRICK,
			{"gate": 4, "rails": [2, 5], "shops": {1: ""}}]],
		1: [[0, [1], [1, 1, 1, 1, 1, 1, 1.35, 1, 1, 1, 1, 1, 1], 1, N16Face.WORKS,
			{"gate": 6, "arch": true, "attic": true}]],
		3: [[0, [1, 3], [1, 1.2, 1, 1, 1.2, 1, 1, 1], 4, N16Face.PLASTER,
			{"gate": 4, "lobby": 4, "stairs": 4, "rails": [1, 5], "shops": {2: "", 6: ""}}]],
		4: [[0, [7], [1, 1, 1.2, 1, 1], 3, N16Face.PLASTER, {"rails": [2]}],
			[0, [5, 6], [1, 1, -1, 1], 3, N16Face.PLASTER, {}]],
	},
	"kaweczynska_12": {
		0: [[0, [3], [1, 1, 1, 1], 3, N16Face.SCHOOL, {}],
			[0, [0, 2], [1, 1, 1, -0.75, 1, 1, 1, 1], 3, N16Face.SCHOOL, {}]],
		1: [[0, [4], [1], 0, N16Face.SCHOOL, {"lobby": 0}]],
	},
	"kaweczynska_depot_front": {
		0: [[0, [0], [1, 1, 1, 1, 1.35, 1, 1, 1, 1, 1, 1], 3, N16Face.DEPOT,
			{"lobby": 4, "stairs": 4, "dormers": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]}],
			[0, [3], [1, 1, 1, 1, 1], 3, N16Face.DEPOT, {"dormers": [1, 3]}],
			[1, [3], [1, 1, -0.65, 1], 3, N16Face.DEPOT, {}]],
		1: [[0, [9], [1, 1, 1, 1, 1, 1], 2, N16Face.BRICK, {"gate": 2}]],
		2: [[0, [3], [1, 2, 1], 0, N16Face.BRICK, {"gate": 1, "lamp": true}]],
	},
	"kaweczynska_east_south": {
		0: [[0, [13], [1, 1, 1.25, 1, 1, 1], 3, N16Face.PLASTER,
			{"rails": [2, 4], "shops": {0: "", 1: "", 4: ""}}]],
		1: [[0, [1], [1, 1.6, 1, 1, 1, 1, 1], 2, N16Face.BRICK, {"gate": 1, "lobby": 1, "stairs": 1}]],
		2: [[0, [0], [-1, 1.3], 0, N16Face.BRICK, {"gate": 1}]],
		6: [[0, [3], [1, -1, 1], 3, N16Face.BRICK, {}]],
	},
	"kaweczynska_music_school": {
		0: [[0, [7], [1, 1, 1, -0.5, 1, 1, 1, 1, 1, -0.5, 1, 1, 1], 3, N16Face.SCHOOL, {"lobby": 6}],
			[0, [0], [1, 1], 3, N16Face.SCHOOL, {}],
			[0, [6], [1, 1, 1], 3, N16Face.SCHOOL, {}]],
	},
	"kaweczynska_east_north": {
		0: [[0, [1], [1, 1.2, 1, 1.2, 1], 3, N16Face.PLASTER,
			{"rails": [1, 3], "lobby": 2, "shops": {0: "", 4: ""}}],
			[0, [2], [1, 1, -1, 1], 3, N16Face.PLASTER, {"stairs": 2}]],
	},
	"radzyminska_corner": {
		0: [[0, [14], [1, 1, 1.25, 1, 1, 1.25, 1, 1], 4, N16Face.PLASTER,
			{"rails": [2, 5], "shops": {0: "", 1: "", 3: "", 4: "", 6: ""}}],
			[0, [12], [1, 1.25, 1, 1, 1.25, 1, 1], 4, N16Face.PLASTER,
			{"rails": [1, 4], "shops": {0: "", 3: "", 6: ""}}],
			[0, [0], [1, -1, 1], 4, N16Face.PLASTER, {"gate": 1, "lobby": 1, "stairs": 1}]],
		2: [[0, [0], [1.35, 1.35, 1, 1.35], 0, N16Face.RETAIL, {"shops": {0: "", 1: "", 2: "", 3: ""}}]],
	},
	"radzyminska_east_folwarczna": {
		0: [[0, [5], [1, 2, 1, 2, 1], 5, N16Face.INFILL, {"lobby": 2, "stairs": 2, "shops": {0: "", 1: "SPOŻYWCZY", 4: ""}}],
			[0, [4], [-1.2, 1, 1, -1.2], 5, N16Face.INFILL, {}]],
		1: [[0, [0, 18], [1, 2, 1, 2, 1, 1], 5, N16Face.INFILL, {"shops": {0: "", 2: "", 4: "", 5: ""}}],
			[0, [11, 15, 17], [1, 2, 1, 1, 2, 1], 5, N16Face.INFILL, {}]],
	},
	"radzyminska_wolominska": {
		0: [[0, [25, 27, 29, 31], [1, 2, 1, 2, 1, 2, 1, 1], 5, N16Face.INFILL,
			{"lobby": 3, "stairs": 3, "rail": Rail.SCREEN, "shops": {0: "", 2: "", 5: ""}}],
			[0, [11, 13, 15], [1, 1, 2, 1, 1, 2, 1], 5, N16Face.INFILL, {"rail": Rail.SCREEN}]],
		1: [[0, [9, 13, 15, 17, 19, 25], [2, 1, 2, 1, 1, 2], 5, N16Face.INFILL, {"rail": Rail.SCREEN, "shops": {0: "", 3: ""}}]],
	},
	"radzyminska_east_north": {
		0: [[0, [0], [1, 1, 1, 1, 1, 1], 2, N16Face.BRICK, {"shops": {1: "", 4: ""}}]],
		1: [[0, [3], [1, 1, 1.3, 1, 1, 1, 1], 4, N16Face.PLASTER, {"rails": [2], "shops": {1: "", 4: ""}}]],
		2: [[0, [14, 18, 22, 24], [1, 1, 1, -0.55, 1, 1, 1], 4, N16Face.INFILL,
			{"lobby": 3, "stairs": 3, "shops": {1: "", 4: "SPRZĘT AGD", 5: ""}}],
			[0, [39, 40], [1, 2, 1, 2, 1], 4, N16Face.INFILL, {}],
			[1, [0], [1, 1, 1, -0.55, 1, 1, 1], 1, N16Face.INFILL, {}],
			[2, [0], [1, 2, 1, 2, 1], 3, N16Face.INFILL, {}]],
		4: [[0, [1], [1, 2, 1, 1, 2, 1, 1], 4, N16Face.INFILL, {}]],
	},
	"radzyminska_west_north": {
		0: [[0, [0], [1, 1, 1.2, 1, 1], 4, N16Face.PLASTER, {"rails": [2], "shops": {0: "", 2: "", 4: ""}}]],
		1: [[0, [2], [1, 1, 1.2, 1, 1], 4, N16Face.PLASTER, {"rails": [2], "stairs": 1, "shops": {2: "", 4: ""}}]],
		2: [[0, [6], [1, 1, 1.4], 1, N16Face.RETAIL, {"shops": {0: "", 1: ""}, "gate": 2, "arch": true, "lobby": 2}]],
		3: [[0, [4], [1, 1, 1.2, 1, 1], 3, N16Face.PLASTER, {"shops": {1: "", 3: ""}}]],
		4: [[0, [4], [1, 1, 1.3, 1, 1, 1], 4, N16Face.BRICK, {"rails": [2], "shops": {1: "TAPICER", 3: ""}}]],
		5: [[0, [2], [1, 1, 1.2, 1, 1], 4, N16Face.PLASTER, {"shops": {1: "", 3: ""}}]],
	},
}

const N16_FRAMES := [Color("#eee8d9"), Color("#e1d9ca"), Color("#444f43"), Color("#333d45"),
	Color("#eeeae0"), Color("#4d4943"), Color("#a7b29d"), Color("#f2ecdf")]
const N16_ACCENTS := [Color("#53483e"), Color("#715043"), Color("#704335"), Color("#625d58"),
	Color("#8c8477"), Color("#6f4a38"), Color("#907564"), Color("#a16f48")]
# Chimney pairs visible on the principal pre-war ridges. Low annexes and modern decks stay plain.
const N16_RIDGE_STACKS := {
	"kaweczynska_west_south": [0],
	"kaweczynska_west_north": [0, 1, 3, 4],
	"kaweczynska_depot_front": [0, 1],
	"kaweczynska_east_south": [0, 1, 6],
	"kaweczynska_east_north": [0],
	"radzyminska_corner": [0],
	"radzyminska_east_north": [0, 1],
	"radzyminska_west_north": [0, 1, 3, 4, 5],
}

const N16_AMBER := Color("#b67e41")
const N16_CREAM := Color("#ddc498")


## Bent OSM footprints and LoD2 runs can have their centre in an open court.
## The small cuts suppress those runs without claiming the rest of the court.
const N16_COURT_CUTS := {
	"kaweczynska_west_south": [Vector2(1799.19, -2364.49), Vector2(1813.33, -2355.02), Vector2(1839.0, -2373.55)],
	"kaweczynska_west_north": [Vector2(1899.6, -2468.12)],
	"kaweczynska_depot_front": [Vector2(2003.69, -2463.01)],
	"radzyminska_east_folwarczna": [Vector2(1831.34, -2469.66)],
	"radzyminska_wolominska": [Vector2(1889.09, -2607.62)],
}


func _find_n16_streets() -> void:
	for key: String in N16_PLOTS:
		var outlines: Array[PackedVector2Array] = []
		for plot: Array in N16_PLOTS[key]:
			var outline := _outline_at(plot[0])
			if outline.size() < 3 or outline in outlines:
				break
			outlines.append(outline)
		if outlines.size() != N16_PLOTS[key].size():
			continue
		for centre: Vector2 in N16_COURT_CUTS.get(key, []):
			outlines.append(_square(centre, 0.32))
		_add_site(key, outlines)
		sites[-1]["quiet"] = true


## The street is built as whole ranges. Court cuts only select the old runs.
func _build_n16_street(site: Dictionary) -> void:
	_mode = M_STONE
	var key: String = site["key"]
	var plots: Array = N16_PLOTS[key]
	for i in plots.size():
		var plot: Array = plots[i]
		var outline: PackedVector2Array = site["zone"][i]
		var fronts: Array = N16_FRONTS[key].get(i, [])
		var stacks: bool = i in N16_RIDGE_STACKS.get(key, [])
		_g = _ground_under(outline)
		var ranges: Array = plot[5] if plot.size() > 5 else []
		var collision_ring := _pts(ranges[0][2]) if ranges.size() == 1 else outline
		_collide(_simplify(collision_ring, 0.25))
		if ranges.is_empty():
			var ring := _n16_wall_plan(outline)
			_n16_dress_range(ring, plot[1], plot[3], fronts, 0)
			_n16_range(ring, plot[1], plot[2], plot[3], plot[4], false, stacks)
		else:
			for j in ranges.size():
				var piece: Array = ranges[j]
				var ring := _n16_wall_plan(_pts(piece[2]))
				_n16_dress_range(ring, piece[0], plot[3], fronts, j)
				_n16_range(ring, piece[0], piece[1], plot[3], plot[4], piece[3], stacks and j == 0)
		if plot.size() > 6:
			for j in plot[6].size():
				var step: Array = plot[6][j]
				var deck := kit_ccw(_pts(step[3]))
				_n16_dress_range(deck, step[1], plot[3], fronts, j + maxi(1, ranges.size()), step[0])
				_prism(deck, _g + float(step[0]), _g + float(step[1]), plot[3], step[2])


## The slight party-wall clearance keeps adjoining ranges from sharing a face.
func _n16_wall_plan(outline: PackedVector2Array) -> PackedVector2Array:
	return kit_ccw(_ring_out(_simplify(outline, 0.30), -0.07))


func _n16_range(ring: PackedVector2Array, height: float, rise: float, wall: Color,
		roof: Color, mansard := false, stacks := false) -> void:
	var eave := _g + height
	_prism(ring, _g - 0.85, eave, wall, roof if rise <= 0.0 else Color.TRANSPARENT)
	if rise <= 0.0:
		return
	var direction := Vector2.ZERO
	for i in ring.size():
		var edge := ring[(i + 1) % ring.size()] - ring[i]
		if edge.length_squared() > direction.length_squared():
			direction = edge
	var along := direction.normalized()
	var across := Vector2(-along.y, along.x)
	var convex := Geometry2D.convex_hull(ring).size() == ring.size() + 1
	if stacks:
		var ridge_centre := _centre(ring) if convex else _box_of([ring]).get_center()
		for sign_side in [-1.0, 1.0]:
			var at := ridge_centre + along * float(sign_side) * minf(7.0, direction.length() * 0.20)
			if Geometry2D.is_point_in_polygon(at, ring):
				kit_front(at, at + along)
				kit_chimney(0.0, 0.0, eave + rise - 0.85, 1.93, wall.darkened(0.28), 0.88)
	if not convex:
		_n16_gable(ring, along, across, eave, rise, wall, roof)
		return
	var centre := _centre(ring)
	var ridge := PackedVector2Array()
	var shoulder := PackedVector2Array()
	for p: Vector2 in ring:
		var offset := p - centre
		var u := along * offset.dot(along)
		var v := across * offset.dot(across)
		ridge.append(centre + 0.78 * u + 0.07 * v)
		if mansard:
			shoulder.append(centre + 0.92 * u + 0.66 * v)
	if mansard:
		var shoulder_y := eave + rise * 0.68
		_frustum(ring, eave, shoulder, shoulder_y, roof)
		_frustum(shoulder, shoulder_y, ridge, eave + rise, roof.lightened(0.07), roof)
	else:
		_frustum(ring, eave, ridge, eave + rise, roof, roof)


## A ridge over a bent plan. Clipping both slopes to the building keeps recesses open.
func _n16_gable(ring: PackedVector2Array, along: Vector2, across: Vector2, eave: float,
		rise: float, wall: Color, roof: Color) -> void:
	var centre := _box_of([ring]).get_center()
	var span := _box_of([ring]).size.length()
	var roof_uv := Vector2(-1.0, -1.0)
	for side: float in [-1.0, 1.0]:
		var out := across * side
		var edge := 0.0
		for p: Vector2 in ring:
			edge = maxf(edge, (p - centre).dot(out))
		if edge < 0.1:
			continue
		var half := PackedVector2Array([centre - along * span, centre + along * span,
			centre + (along + out) * span, centre + (-along + out) * span])
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(ring, half):
			var plane := kit_ccw(_simplify(piece, 0.035))
			var points := PackedVector3Array()
			for p: Vector2 in plane:
				var height := rise * (1.0 - clampf((p - centre).dot(out) / edge, 0.0, 1.0))
				points.append(Vector3(p.x, eave + height, p.y))
			var roof_normal := Vector3(out.x * rise / edge, 1.0, out.y * rise / edge).normalized()
			var triangles := Geometry2D.triangulate_polygon(plane)
			for i in range(0, triangles.size(), 3):
				_tri(points[triangles[i]], points[triangles[i + 1]], points[triangles[i + 2]],
					roof_normal, roof, roof_uv, roof_uv, roof_uv, eave + rise - _g)
			for i in plane.size():
				var j := (i + 1) % plane.size()
				if absf((plane[i] - centre).dot(out)) < 0.02 and absf((plane[j] - centre).dot(out)) < 0.02:
					continue
				var a := Vector3(plane[i].x, eave, plane[i].y)
				var b := Vector3(plane[j].x, eave, plane[j].y)
				var normal := _out(plane, plane[i], plane[j])
				var wall_normal := Vector3(normal.x, 0.0, normal.y)
				if points[i].y - eave > 0.025:
					_tri(a, b, points[i], wall_normal, wall, roof_uv, roof_uv, roof_uv, eave + rise - _g)
				if points[j].y - eave > 0.025:
					_tri(points[i], b, points[j], wall_normal, wall, roof_uv, roof_uv, roof_uv, eave + rise - _g)


func _n16_dress_range(ring: PackedVector2Array, height: float, wall: Color, fronts: Array,
		range_id: int, bottom := 0.0) -> void:
	var street_edges: Array = []
	var school := false
	for front: Array in fronts:
		school = school or front[4] == N16Face.SCHOOL
		if front[0] != range_id:
			continue
		var edges: Array = front[1]
		street_edges.append_array(edges)
		_n16_dress_front(ring, height, bottom, wall, edges, front[2], front[3], front[4], front[5])
	# The yards have plainer sashes and open party walls. A roof step gets only its exposed street face.
	if height < 6.0 or bottom > 0.0:
		return
	var rear_edges := []
	for i in ring.size():
		var length := ring[i].distance_to(ring[(i + 1) % ring.size()])
		if i not in street_edges and length >= 8.0:
			rear_edges.append(Vector2(length, i))
	rear_edges.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x > b.x)
	for k in mini(2, rear_edges.size()):
		var i := int(rear_edges[k].y)
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark" if school else "flats_warm", height)
		kit_flat(6.0)
		var rows := []
		var levels := maxi(1, roundi(height / 3.5))
		for floor_index in levels:
			rows.append(_g + (floor_index + 0.43) * height / levels)
		kit_panes(_spread(1.1, width - 1.1, roundi(width / 5.3)), rows, 0.92, 1.22, PAL_GLASS_DARK, 0.05, not school)


## Set out the surveyed rhythm once, then transfer its openings to the actual wall segments.
func _n16_dress_front(ring: PackedVector2Array, height: float, bottom: float, wall: Color,
		edges: Array, rhythm: Array, floors: int, treatment: int, features: Dictionary) -> void:
	var total_width := 0.0
	for i: int in edges:
		total_width += ring[i].distance_to(ring[(i + 1) % ring.size()])
	var spans: Array[float] = []
	for weight: float in rhythm:
		spans.append(absf(weight))
	var centres := kit_rhythm(0.0, total_width, spans)
	var frame: Color = N16_FRAMES[treatment]
	var accent: Color = N16_ACCENTS[treatment]
	var commercial: Dictionary = features.get("shops", {})
	var school := treatment == N16Face.SCHOOL
	var modern := treatment == N16Face.INFILL
	var upper_only := bottom > 0.0
	var ground_height := 0.0 if upper_only else minf(height, minf(4.0, height / (floors + 1.0) + 0.32))
	var storey := (height - bottom - ground_height) / maxf(floors, 1.0)
	var gate: int = features.get("gate", -1)
	var lobby: int = features.get("lobby", -1)
	var stairs: int = features.get("stairs", -1)
	var rails: Array = features.get("rails", [])
	var dormers: Array = features.get("dormers", [])
	var loggia_rail: Rail = features.get("rail", Rail.GLASS)
	var industrial: bool = treatment == N16Face.WORKS or features.get("lamp", false)
	var base_panel := not upper_only and (modern or treatment == N16Face.DEPOT or not commercial.is_empty())
	var cursor := 0.0
	# kit_front_out reverses the counter-clockwise outline, so the edges are read from the other end.
	for part in range(edges.size() - 1, -1, -1):
		var i: int = edges[part]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		# Profile: flats_warm on housing, public_dark on the schools, industrial on the pasta works.
		kit_flat(6.0 if not school else 0.0)
		kit_night("public_dark" if school else ("industrial" if industrial else "flats_warm"), height)
		var edge_margin := minf(width * 0.12, 0.3)
		kit_shade(edge_margin, width - edge_margin, _g + height - 0.13, 0.22, wall)
		if not modern and not upper_only and width > 6.0:
			kit_ledge(edge_margin, width - edge_margin, _g + height - 0.12, 0.12, wall.lightened(0.19))
		if base_panel:
			var base := wall.darkened(0.20)
			if modern and ground_height > 2.0:
				base = accent.darkened(0.37)
			_kquad(edge_margin, width - edge_margin, _g + 0.06, _g + minf(ground_height - 0.25, height - 0.39), 0.035, base)
			if treatment == N16Face.DEPOT:
				for band: float in [0.67, 1.45, 2.23, 3.01]:
					_kquad(edge_margin, width - edge_margin, _g + band, _g + band + 0.055, 0.064, base.darkened(0.16))
			if ground_height < height - 0.6:
				kit_shade(edge_margin, width - edge_margin, _g + ground_height - 0.15, 0.09, wall)
		elif not upper_only and width > 5.0:
			kit_ledge(edge_margin, width - edge_margin, _g - 0.1, 0.38, wall.darkened(0.24))
		var local_bays: Array[int] = []
		var local_spans: Array[float] = []
		var local_weight := 0.0
		for bay in centres.size():
			if centres[bay] >= cursor and centres[bay] < cursor + width:
				local_bays.append(bay)
				local_spans.append(spans[bay])
				local_weight += spans[bay]
		cursor += width
		if local_bays.is_empty():
			continue
		var usable := width - edge_margin * 2.0
		var local_centres := kit_rhythm(edge_margin, width - edge_margin, local_spans)
		for j in local_bays.size():
			var bay := local_bays[j]
			var u := local_centres[j]
			var bay_width := usable * local_spans[j] / local_weight
			var hw := minf(bay_width * (0.35 if modern else 0.28), 1.2)
			var glass := Color("#46525a") if modern or school else PAL_GLASS_DARK
			var has_window: bool = rhythm[bay] > 0.0
			if not upper_only:
				kit_face(0.061 if base_panel else 0.0)
				_n16_street_level(u, bay, bay_width, ground_height, treatment, has_window, features)
				kit_face(0.0)
			for floor_index in floors:
				var floor_y := _g + bottom + ground_height + floor_index * storey
				if bay == stairs:
					# Earlier stairs show a separate tall landing window per floor.
					if not modern:
						kit_stair_strip(u, floor_y + 0.61, floor_y + minf(2.15, storey - 0.48),
							minf(hw, 0.49), frame, N16_CREAM.darkened(0.58))
						if floor_index == 0:
							kit_crown_band(floor_y + 0.87, floor_y + 1.39, N16_CREAM, u - hw * 0.57, u + hw * 0.57)
					continue
				if not has_window:
					continue
				var sill := floor_y + (0.60 if floor_index == 0 else 0.69)
				var pane_h := minf(storey * (0.56 if floor_index == floors - 1 else 0.62), 2.05)
				if modern and rhythm[bay] >= 1.75:
					kit_loggia(u, floor_y + 0.39, minf(storey - 0.87, 2.7), bay_width * 0.42,
						loggia_rail, accent, wall, glass)
				elif bay in rails:
					kit_casement(u, floor_y + 0.20, minf(storey * 0.78, 2.45), hw, frame, glass, Bars.TEE)
					var balcony_hw := minf(bay_width * 0.39, 1.14)
					kit_balcony_run(u - balcony_hw, u + balcony_hw, floor_y + 0.17,
						Rail.SCREEN, accent, wall.darkened(0.13), 0.79)
					kit_face(0.04)
					kit_shade(u - balcony_hw, u + balcony_hw, floor_y - 0.02, 0.21, wall)
					kit_face(0.0)
				elif (treatment == N16Face.DEPOT or treatment == N16Face.PLASTER) and hw >= 0.62:
					kit_tenement_window(u, sill, pane_h - 0.18, hw, frame, wall.darkened(0.19),
						Head.LINTEL if floor_index == 0 else Head.NONE, glass)
				else:
					var bars := Bars.TEE if school or treatment == N16Face.WORKS else Bars.MULLION
					kit_casement(u, sill, pane_h, hw, frame, glass, bars, not modern)
			if bay == stairs and modern:
				kit_stair_strip(u, _g + ground_height + 0.5, _g + height - 0.9,
					minf(hw, 0.46), frame, N16_CREAM.darkened(0.58), storey)
				kit_crown_band(_g + ground_height + 0.77, _g + ground_height + 1.31,
					N16_CREAM, u - minf(hw * 0.57, 0.4), u + minf(hw * 0.57, 0.4))
			if features.get("attic", false) and has_window:
				kit_casement(u, _g + height - 1.25, 0.41, 0.28, frame, glass, Bars.NONE, false)
			if bay in dormers:
				var body := Color("#55515b")
				var y := _g + height
				_frustum(_rect(u, -1.24, 0.74, 0.80), y + 0.26, _rect(u, -1.26, 0.70, 0.76),
					y + 2.14, body, body.darkened(0.12))
				kit_face(-0.48)
				kit_casement(u, y + 0.73, 1.13, 0.52, frame.darkened(0.17), PAL_GLASS_DARK, Bars.MULLION, false)
				kit_face(0.0)


func _n16_street_level(u: float, bay: int, bay_width: float, height: float, treatment: int,
		has_window: bool, features: Dictionary) -> void:
	var frame: Color = N16_FRAMES[treatment]
	var accent: Color = N16_ACCENTS[treatment]
	var glass := Color("#46525a") if treatment == N16Face.INFILL else PAL_GLASS_DARK
	var gate: int = features.get("gate", -1)
	var lobby: int = features.get("lobby", -1)
	var shops: Dictionary = features.get("shops", {})
	var hw := minf(bay_width * 0.39, 1.95)
	if bay == gate:
		var arched: bool = features.get("arch", false)
		var gate_hw: float = features.get("gate_width", hw)
		var spring := minf(height - (gate_hw + 0.51 if arched else 0.6), 2.85)
		kit_gateway(u, _g + 0.04, spring, gate_hw, accent, arched)
		if bay == lobby:
			kit_crown_band(_g + spring - 0.34, _g + spring - 0.09, N16_AMBER, u - gate_hw * 0.5, u + gate_hw * 0.5)
		if features.get("lamp", false):
			kit_edge_line(Vector2(u - 0.82, _g + spring - 0.22), Vector2(u + 0.82, _g + spring - 0.22),
				Color("#ffbd73"), 0.20)
	elif bay == lobby:
		var door_hw := minf(hw, 1.04)
		kit_gateway(u, _g + 0.05, minf(height - 0.57, 2.8), door_hw + 0.15, accent, false)
		kit_lobby(u - door_hw, u + door_hw, minf(height - 0.82, 2.55),
			N16_CREAM if treatment == N16Face.SCHOOL else N16_AMBER, treatment == N16Face.SCHOOL)
	elif bay in shops:
		var head := _g + height - 0.99
		kit_shopfront(u, _g + 0.15, head, hw, frame.darkened(0.29), glass, accent.darkened(0.2))
		var word: String = shops[bay]
		if not word.is_empty():
			var pixel := minf(0.083, hw * 1.8 / PixelFont.width(word))
			var x0 := u - PixelFont.width(word) * pixel * 0.5
			PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
				var left := x0 + x * pixel
				var top := head + 0.59 - (row - PixelFont.BODY) * pixel
				_kquad(left, left + pixel, top - pixel, top, _face + 0.06, Color("#f2e1bd"))
			)
	elif has_window and height > 2.45:
		var sill := _g + (0.81 if treatment == N16Face.WORKS or treatment == N16Face.SCHOOL else 0.66)
		var pane_h := minf(2.03, height - 1.22)
		var sash_hw := minf(bay_width * 0.27, 1.07)
		if treatment == N16Face.SCHOOL:
			# The whole classroom front is closed late. The entrance has its own closing schedule.
			var top := sill + pane_h
			_kquad(u - sash_hw - 0.08, u + sash_hw + 0.08, sill - 0.08, top + 0.08, _face + 0.035, frame)
			kit_panes([u], [sill], 2.0 * sash_hw, pane_h, glass, 0.067, false)
			kit_face(_face + 0.073)
			kit_shade(u - sash_hw, u + sash_hw, top, 0.12, glass)
			var transom := sill + pane_h * 0.65
			_kquad(u - sash_hw, u + sash_hw, transom - 0.03, transom + 0.03, _face + 0.03, frame)
			_kquad(u - 0.03, u + 0.03, sill, transom - 0.03, _face + 0.03, frame)
			kit_face(_face - 0.073)
		else:
			kit_casement(u, sill, pane_h, sash_hw, frame, glass, Bars.TEE, true)


# --- Jagiellońska and the west end of Białostocka (N17) --------------------------

const JAGIELLONSKA_OUTLINES := {
	"jagiellonska_lyceum": [Vector2(641.5, -2169.5), Vector2(701.3, -2222.9), Vector2(666.9, -2129.4)],
	"jagiellonska_tenements_west": [Vector2(588.5, -2121.5), Vector2(600.2, -2107.4),
		Vector2(621.1, -2094.4), Vector2(639.4, -2071.0)],
	"jagiellonska_tenements_east": [Vector2(658.5, -2114.5), Vector2(668.1, -2094.3),
		Vector2(703.8, -2088.0), Vector2(703.0, -2062.2), Vector2(672.8, -2116.0),
		Vector2(691.0, -2109.5), Vector2(703.1, -2116.5)],
	"jagiellonska_plebania": [Vector2(554.3, -2285.1)],
	"jagiellonska_praga_i": [Vector2(508.1, -2321.7), Vector2(461.9, -2394.0),
		Vector2(502.7, -2387.2), Vector2(473.1, -2432.4), Vector2(407.6, -2479.5)],
	"cyryla_metodego_4": [Vector2(595.1, -2320.6)],
	"bialostocka_west": [Vector2(920.7, -2183.8), Vector2(944.1, -2192.8),
		Vector2(946.9, -2177.2), Vector2(961.4, -2210.5)],
	"bialostocka_school": [Vector2(1046.8, -2213.0), Vector2(1008.9, -2212.5),
		Vector2(1008.5, -2240.9), Vector2(1019.2, -2238.6)],
}
# The vertex means and LoD2 bounds centres of the two concave corner shells fall in their courts.
const JAGIELLONSKA_COURT_CUTS := {
	"jagiellonska_lyceum": [Vector2(643.8, -2167.9), Vector2(649.66, -2168.55)],
	"jagiellonska_tenements_west": [Vector2(586.4, -2124.9), Vector2(583.79, -2130.66)],
}
const JAGIELLONSKA_AXIS := Vector2(0.606, 0.795)
const JAGIELLONSKA_ASPHALT := Color("#5f636c")
const JAGIELLONSKA_ZINC := Color("#85858a")


enum JagiellonskaFront { PLAIN, DRESSED, ESTATE, LYCEUM, PUBLIC }

const JAGIELLONSKA_GLASS := Color("#56626a")
const JAGIELLONSKA_SHOP_GLASS := Color("#665e53")
const JAGIELLONSKA_ENTRY_GLASS := Color("#8a7154")
const JAGIELLONSKA_IVORY := Color("#eee8dc")


## Dress the actual shell edges. A front gives its measured bay rhythm, upper floor count,
## ground floor height and the ground/balcony details. Yard rhythms follow only the exposed edges.
func _jagiellonska_facades(ring: PackedVector2Array, height: float, wall: Color, accent: Color,
		style: int, fronts: Dictionary, yards: Array = [], frame := JAGIELLONSKA_IVORY) -> void:
	var origin := _o
	var axis := _a
	var public := style in [JagiellonskaFront.LYCEUM, JagiellonskaFront.PUBLIC]
	var profile := "public_dark" if public else ("panel_estate" if style == JagiellonskaFront.ESTATE else "flats_warm")
	for edge: int in fronts:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night(profile, height)
		if not public:
			kit_flat(5.8) # Profile: flats_warm / panel_estate.
		_jagiellonska_street(width, height, wall, accent, frame, style, fronts[edge])
	for edge: int in yards:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		if width < 3.0:
			continue
		kit_night(profile, height)
		if not public:
			kit_flat(5.8) # Profile: flats_warm / panel_estate.
		var rows: Array[float] = []
		var n := roundi(height / (3.7 if public else 3.25))
		for i in n:
			rows.append(_g + 1.05 + i * (height - 0.6) / n)
		kit_panes(_spread(0.55, width - 0.55, maxi(1, roundi(width / 3.45))), rows,
				0.94, 1.42, JAGIELLONSKA_GLASS, 0.065, not public)
	kit_front(origin, origin + axis)


func _jagiellonska_street(width: float, height: float, wall: Color, accent: Color,
		frame: Color, style: int, front: Array) -> void:
	var rhythm: Array = front[0]
	var floor_count: int = front[1]
	var base: float = front[2]
	var detail: Dictionary = front[3] if front.size() > 3 else {}
	var verge := minf(width * 0.035, 0.52)
	var centres := kit_rhythm(verge, width - verge, rhythm)
	var weight := 0.0
	for value: float in rhythm:
		weight += absf(value)
	var bay := (width - 2.0 * verge) / weight
	var slots: Array[float] = []
	for value: float in rhythm:
		if value > 0.0:
			slots.append(value * bay)
	var step := (height - base - 0.52) / floor_count
	var lyceum := style == JagiellonskaFront.LYCEUM
	var public := lyceum or style == JagiellonskaFront.PUBLIC
	var estate := style == JagiellonskaFront.ESTATE
	var dressed := style == JagiellonskaFront.DRESSED
	var base_colour := wall.lerp(accent, float(detail.get("base_tone", 0.55)))
	if lyceum:
		base_colour = Color("#aaa297")
		_kquad(0.13, width - 0.13, _g - 0.12, _g + 1.17, 0.026, base_colour)
	else:
		_kquad(0.12, width - 0.12, _g - 0.12, _g + base - 0.03, 0.026, base_colour)
	if estate:
		kit_joints(0.16, width - 0.16, _g + base, _g + height - 0.16, bay * 2.0, step, wall)
	kit_face(0.026)
	kit_shade(0.20, width - 0.20, _g + height - 0.12, 0.32, wall)
	if dressed or lyceum:
		kit_ledge(0.22, width - 0.22, _g + height - 0.29, 0.20, accent, 0.18)
		kit_ledge(0.25, width - 0.25, _g + base + 0.02, 0.12, accent, 0.12)

	var balconies: Array = detail.get("bal", [])
	var panels: Array = detail.get("panels", [])
	for i in centres.size():
		var half := minf(float(detail.get("window", 0.78)), slots[i] * (0.34 if lyceum else 0.30))
		var u: float = centres[i]
		if i in panels:
			_kquad(u - slots[i] * 0.43, u + slots[i] * 0.43, _g + base, _g + height - 0.36, 0.026,
					Color("#ba965f"))
		for row in floor_count:
			var sill := _g + base + step * row + minf(0.61, step * 0.21)
			if public:
				# Keep classroom glass above the public profile's ground-floor light band.
				sill = maxf(sill, _g + 4.56)
			var balcony := i in balconies and row < int(detail.get("bal_rows", floor_count))
			var pane_height := minf(float(detail.get("tall", 2.03 if dressed or lyceum else 1.62)),
					step - (0.94 if dressed or lyceum else 0.48))
			if estate and balcony:
				kit_loggia(u, sill - 0.32, pane_height + 0.52, minf(slots[i] * 0.43, 1.55),
						Rail.SOLID, accent, wall, JAGIELLONSKA_GLASS)
				continue
			if balcony:
				sill -= 0.32
				pane_height += 0.26
			if lyceum or dressed and row == 0:
				var head := Head.HOOD if dressed and detail.get("hood", false) else Head.LINTEL
				kit_tenement_window(u, sill, pane_height, half, frame, accent, head, JAGIELLONSKA_GLASS, Bars.TEE)
			else:
				var bars := Bars.NONE if estate else (Bars.CROSS if dressed else Bars.MULLION)
				kit_casement(u, sill, pane_height, half, frame, JAGIELLONSKA_GLASS, bars, dressed)
			if balcony:
				var rail := Rail.SOLID if i in panels else Rail.SCREEN
				var wing := minf(slots[i] * 0.44, 1.15)
				kit_balcony_run(u - wing, u + wing, sill - 0.17, rail, accent, wall.darkened(0.11), 0.79)
	_jagiellonska_ground(width, base, height, centres, slots, frame, accent, style, detail)


func _jagiellonska_ground(width: float, base: float, height: float, centres: Array, slots: Array,
		frame: Color, accent: Color, style: int, detail: Dictionary) -> void:
	var doors: Array = detail.get("doors", [])
	var shops: Array = detail.get("shops", [])
	var lobby := int(detail.get("lobby", -1))
	var lyceum := style == JagiellonskaFront.LYCEUM
	var public := lyceum or style == JagiellonskaFront.PUBLIC
	for i in centres.size():
		var u: float = centres[i]
		var slot: float = slots[i]
		if i in shops:
			kit_shopfront(u, _g + 0.12, _g + base - 0.76, slot * 0.43, accent.darkened(0.25),
					JAGIELLONSKA_SHOP_GLASS, accent, Color("#63564b") if i == int(shops[0]) else Color.TRANSPARENT)
		elif i in doors or i == lobby:
			var half := minf(slot * 0.34, 1.24)
			var arched: bool = detail.get("arched", style in [JagiellonskaFront.DRESSED, JagiellonskaFront.LYCEUM])
			var spring := minf(2.70, base - (half + 0.46 if arched else 0.54))
			kit_gateway(u, _g + 0.07, spring, half, accent, arched)
			if i == lobby:
				kit_lobby(u - half * 0.76, u + half * 0.76, spring - 0.16, JAGIELLONSKA_ENTRY_GLASS,
						detail.get("closes", true))
		elif not detail.get("blind_base", false):
			var tall := minf(base - 1.23, float(detail.get("base_tall", 1.63)))
			var sill := _g + (1.22 if lyceum else 0.83)
			var half := minf(0.78, slot * 0.30)
			if public:
				kit_lesenes(u - half, u + half, sill - 0.07, sill + tall + 0.07, 1, frame, 2.0 * half + 0.14)
				kit_panes([u - half * 0.5, u + half * 0.5], [sill], half - 0.032, tall,
						JAGIELLONSKA_GLASS, 0.105, false)
			else:
				kit_casement(u, sill, tall, half, frame, JAGIELLONSKA_GLASS, Bars.MULLION, false)
	for fraction: float in detail.get("stairs", []):
		var u := width * fraction
		kit_stair_strip(u, _g + base + 0.40, _g + height - 0.76, 0.26, frame, Color("#756954"), 3.0)
		# A single warm landing stays on when the other stair panes cycle.
		kit_crown_band(_g + base + 0.76, _g + base + 1.08, JAGIELLONSKA_ENTRY_GLASS, u - 0.23, u + 0.23)


func _find_jagiellonska() -> void:
	for key: String in JAGIELLONSKA_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in JAGIELLONSKA_OUTLINES[key]:
			var ring := _outline_at(at)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() != JAGIELLONSKA_OUTLINES[key].size():
			continue
		var zones := outlines.duplicate()
		for at: Vector2 in JAGIELLONSKA_COURT_CUTS.get(key, []):
			zones.append(_square(at, 0.7))
		_add_site(key, zones)
		sites[-1]["quiet"] = true


func _build_jagiellonska(site: Dictionary) -> void:
	var outlines: Array = site["zone"]
	_mode = M_STONE
	match site["key"]:
		"jagiellonska_lyceum":
			_jagiellonska_lyceum(outlines)
		"jagiellonska_tenements_west":
			_jagiellonska_west(outlines)
		"jagiellonska_tenements_east":
			_jagiellonska_east(outlines)
		"jagiellonska_plebania":
			_jagiellonska_plebania(outlines[0])
		"jagiellonska_praga_i":
			_jagiellonska_praga_i(outlines)
		"cyryla_metodego_4":
			_cyryla_metodego_4(outlines[0])
		"bialostocka_west":
			_jagiellonska_bialostocka(outlines)
		"bialostocka_school":
			_jagiellonska_bialostocka_school(outlines)


## A roof range whose first side follows the ridge. The narrow crest permits unequal
## end hips and trapezoidal plans without a zero-area top.
func _jagiellonska_range(plan: Array, eave: float, rise: float, wall: Color, roof: Color,
		hip := 0.58) -> PackedVector2Array:
	var ring := _lpoly(plan)
	var crest := PackedVector2Array()
	var a: Vector2 = ring[0]
	var b: Vector2 = ring[1]
	var c: Vector2 = ring[2]
	var d: Vector2 = ring[3]
	var inset := minf(0.43, hip * (a.distance_to(d) + b.distance_to(c)) * 0.25 / a.distance_to(b))
	var left := a.lerp(d, 0.48)
	var right := b.lerp(c, 0.48)
	crest.append(left.lerp(right, inset))
	crest.append(right.lerp(left, inset))
	left = a.lerp(d, 0.52)
	right = b.lerp(c, 0.52)
	crest.append(right.lerp(left, inset))
	crest.append(left.lerp(right, inset))
	_prism(ring, _g - 1.2, _g + eave, wall, Color.TRANSPARENT)
	_frustum(ring, _g + eave, crest, _g + eave + rise, roof, roof)
	_collide(ring)
	return ring


func _jagiellonska_deck(outline: PackedVector2Array, height: float, wall: Color,
		roof: Color) -> PackedVector2Array:
	var ring := _simplify(outline, 0.26)
	_prism(ring, _g - 1.2, _g + height, wall, roof)
	_collide(ring)
	return ring


func _jagiellonska_lyceum(outlines: Array) -> void:
	var origin := Vector2(609.0, -2174.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	_g = _ground_under(outlines[0])
	var brick := Color("#9b6248")
	var plaster := Color("#b89170")
	var stone := Color("#d5c8b2")
	var slate := Color("#575b62")
	var pavilion := _jagiellonska_range([[3.4, 2.8], [30.6, 3.9], [30.9, -16.2], [4.0, -12.1]],
		17.7, 7.2, brick, slate, 0.92)
	_jagiellonska_facades(pavilion, 17.7, brick, stone, JagiellonskaFront.LYCEUM, {
		0: [[1, 1.12, 1, 1.35, 1, 1.12, 1], 3, 4.28, {"lobby": 3, "tall": 2.48}],
		3: [[1.15, 1, 1.15], 3, 4.28, {"tall": 2.48}],
	}, [2])
	# The court is open between the arms. The avenue wing turns under the pavilion's hip.
	var avenue_wall := brick.lightened(0.13)
	var avenue := _jagiellonska_range([[8.8, -12.2], [7.2, -82.3], [26.4, -81.5], [23.4, -19.9]],
		15.4, 3.9, avenue_wall, slate, 0.75)
	_jagiellonska_facades(avenue, 15.4, avenue_wall, stone, JagiellonskaFront.LYCEUM, {
		0: [[1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, -0.65, 1, 1, 1, 1], 3, 3.80],
	}, [2])
	var street := _jagiellonska_range([[30.7, 2.6], [65.6, 4.0], [66.35, -12.5], [31.15, -12.75]],
		14.9, 3.6, plaster, slate.lightened(0.10))
	_jagiellonska_facades(street, 14.9, plaster, stone, JagiellonskaFront.LYCEUM, {
		0: [[1, 1, 1, 1, -0.6, 1, 1, 1, 1], 3, 3.65],
	}, [2])
	var end_wall := Color("#c8ad96")
	var end := _jagiellonska_range([[7.4, -82.45], [9.15, -114.4], [26.1, -113.65], [24.5, -81.9]],
		15.1, 3.9, end_wall, Color("#876758"))
	_jagiellonska_facades(end, 15.1, end_wall, stone.darkened(0.09), JagiellonskaFront.PUBLIC, {
		0: [[1, 1, 1, -0.55, 1, 1, 1, 1, 1], 3, 3.65],
	}, [2])
	var court := _jagiellonska_range([[66.28, -10.75], [67.75, -31.65], [73.8, -31.5], [72.75, -10.75]],
		8.8, 2.0, plaster.darkened(0.12), slate)
	_jagiellonska_facades(court, 8.8, plaster, stone, JagiellonskaFront.PUBLIC, {}, [0])
	for v: float in [-27.0, -38.0, -49.0, -60.0, -71.0, -77.0]:
		_lbox(16.8, v, 0.51, 0.42, _g + 18.15, _g + 20.2, brick)


func _jagiellonska_west(outlines: Array) -> void:
	var origin := Vector2(557.0, -2158.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	var corner := Color("#beb29c")
	var trim := Color("#7c7368")
	_g = _ground_under(outlines[0])
	var street := _jagiellonska_range([[20.9, -23.1], [55.8, -23.1], [55.0, -9.6], [20.5, -9.8]],
		23.6, 2.3, corner, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(street, 23.6, corner, trim, JagiellonskaFront.PLAIN, {
		0: [[1, 1, 1.2, 1, 1, -0.60, 1.2, 1, 1, 1], 6, 3.56,
			{"bal": [1, 4, 7], "bal_rows": 5, "panels": [1, 4, 7], "shops": [0, 2, 8],
			"doors": [4], "stairs": [0.55]}],
	}, [2])
	var end_wall := corner.lightened(0.10)
	var end := _jagiellonska_range([[20.6, -9.7], [19.2, 14.0], [32.7, 14.1], [33.9, -9.7]],
		23.4, 1.8, end_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(end, 23.4, end_wall, trim, JagiellonskaFront.PLAIN, {
		0: [[1, 1, 1, -0.7, 1, 1, 1.15, 1, 1], 6, 3.55, {"doors": [3], "window": 0.69}],
	}, [1, 2])
	var inner := _jagiellonska_range([[49.95, -9.55], [48.15, 14.3], [53.7, 14.4], [54.95, -9.55]],
		21.0, 1.2, corner.darkened(0.10), JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(inner, 21.0, corner, trim, JagiellonskaFront.PLAIN, {}, [0])
	_g = _ground_under(outlines[1])
	_jagiellonska_ahrens_shell()
	_g = _ground_under(outlines[2])
	var sand := Color("#a59885")
	var no25 := _jagiellonska_range([[78.65, -22.96], [103.0, -22.9], [102.55, -10.48], [78.16, -10.5]],
		12.1, 3.8, sand, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no25, 12.1, sand, trim, JagiellonskaFront.DRESSED, {
		0: [[1, 1, 1.2, 1, 1, 1.1, 1], 2, 3.8, {"doors": [3], "bal": [1, 5], "bal_rows": 1}],
	}, [2])
	_g = _ground_under(outlines[3])
	var office := Color("#c9c0ac")
	var no23 := _jagiellonska_range([[107.76, -21.14], [127.3, -21.23], [127.07, -9.26], [107.6, -9.16]],
		8.0, 2.0, office, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no23, 8.0, office, trim, JagiellonskaFront.PUBLIC, {
		0: [[1, 1, 1.2, 1, 1], 1, 3.7, {"doors": [2]}],
		1: [[1, 1.1, 1], 1, 3.7],
	}, [2, 3])


func _jagiellonska_east(outlines: Array) -> void:
	var origin := Vector2(609.0, -2174.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	_g = _ground_under(outlines[0])
	var trim := Color("#867c6d")
	var tall_plaster := Color("#ccc0a6")
	var no36 := _jagiellonska_range([[65.83, 4.05], [88.43, 4.35], [89.12, -8.94], [66.6, -11.18]],
		21.0, 4.0, tall_plaster, Color("#796d62"))
	_jagiellonska_facades(no36, 21.0, tall_plaster, trim, JagiellonskaFront.DRESSED, {
		0: [[1, 1.14, 1, 1.20, -0.55, 1, 1.14, 1], 5, 3.9,
			{"shops": [0, 1, 5, 6], "doors": [3], "bal": [1, 3, 5],
			"bal_rows": 3, "hood": true, "stairs": [0.575]}],
	}, [2])
	_g = _ground_under(outlines[1])
	var low_plaster := Color("#bcae92")
	var no34 := _jagiellonska_deck(outlines[1], 12.7, low_plaster, JAGIELLONSKA_ASPHALT.lightened(0.12))
	_jagiellonska_facades(no34, 12.7, low_plaster, trim, JagiellonskaFront.PLAIN, {
		2: [[1], 2, 3.80, {"shops": [0]}], 4: [[1.35], 2, 3.80, {"doors": [0]}],
		9: [[1, 1], 2, 3.80, {"shops": [0]}], 11: [[1], 2, 3.80],
	}, [0])
	_g = _ground_under(outlines[2])
	var stern := Color("#d0c9b9")
	var no32 := _jagiellonska_range([[111.77, 4.43], [133.33, 4.36], [134.14, -12.95], [112.7, -13.24]],
		16.6, 3.1, stern, JAGIELLONSKA_ZINC.lightened(0.22))
	_jagiellonska_facades(no32, 16.6, stern, trim.lightened(0.14), JagiellonskaFront.DRESSED, {
		0: [[1.18, 1, 1, 1.3, 1, 1, 1.18], 4, 3.95, {"doors": [3], "bal": [0, 2, 4, 6], "bal_rows": 2}],
	}, [])
	var no32_yard := _jagiellonska_deck(_lpoly([[112.7, -13.24], [134.14, -12.95], [135.8, -41.1], [114.28, -41.15]]),
		16.7, stern.darkened(0.07), JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no32_yard, 16.7, stern, trim, JagiellonskaFront.PLAIN, {}, [1, 3])
	var no32_end := _jagiellonska_range([[114.29, -41.24], [115.38, -59.2], [136.94, -57.35], [135.81, -41.19]],
		16.7, 2.5, stern, JAGIELLONSKA_ZINC.lightened(0.14))
	_jagiellonska_facades(no32_end, 16.7, stern, trim, JagiellonskaFront.PLAIN, {}, [0, 1, 2])
	_g = _ground_under(outlines[3])
	var grey := Color("#bcb4a6")
	var no30 := _jagiellonska_range([[133.49, 4.33], [155.35, 4.33], [155.97, -7.85], [134.21, -7.95]],
		16.3, 2.8, grey, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no30, 16.3, grey, trim, JagiellonskaFront.DRESSED, {
		0: [[1, 1, 1.15, 1.25, 1.15, 1, 1], 4, 3.78,
			{"doors": [3], "bal": [1, 5], "bal_rows": 2}],
	}, [])
	_jagiellonska_deck(_lpoly([[140.01, -8.0], [150.15, -7.95], [150.15, -10.43], [140.02, -10.43]]),
		15.9, Color("#bcb4a6"), JAGIELLONSKA_ZINC)
	_g = _ground_under(outlines[4])
	var court_wall := Color("#b8b0a0")
	var no36_yard := _jagiellonska_range([[82.97, -9.25], [84.46, -33.5], [90.63, -33.16], [89.25, -9.37]],
		19.9, 3.3, court_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no36_yard, 19.9, court_wall, trim, JagiellonskaFront.PLAIN, {}, [0, 2])
	_g = _ground_under(outlines[5])
	var wing := _jagiellonska_range([[90.75, -33.15], [113.7, -31.96], [113.11, -20.79], [90.05, -22.07]],
		21.0, 3.2, court_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(wing, 21.0, court_wall, trim, JagiellonskaFront.PLAIN, {}, [0, 2])
	_g = _ground_under(outlines[6])
	_jagiellonska_deck(outlines[6], 12.5, Color("#a49a89"), JAGIELLONSKA_ASPHALT)


func _jagiellonska_plebania(outline: PackedVector2Array) -> void:
	var origin := Vector2(526.0, -2305.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	_g = _ground_under(outline)
	var sand := Color("#e3d3a4")
	var ochre := Color("#a98650")
	var tile := Color("#a9504a")
	var stone := Color("#b7833f")
	var front := _jagiellonska_range([[16.35, 11.04], [46.32, 11.15], [46.46, 0.28], [16.53, 0.37]],
		8.5, 4.7, sand, ochre, 0.95)
	_jagiellonska_facades(front, 8.5, sand, stone, JagiellonskaFront.DRESSED, {
		0: [[1.1, 1, 1, 1.25, 1, 1, 1.1], 1, 3.9, {"tall": 2.45, "base_tall": 2.12, "hood": true, "base_tone": 0.14}],
		1: [[1.12, 1, 1.10], 1, 3.9, {"tall": 2.45, "base_tall": 2.12, "hood": true, "base_tone": 0.14}],
		3: [[1, 1.13, 1], 1, 3.9, {"tall": 2.45, "hood": true, "base_tone": 0.14}],
	}, [2])
	var return_wall := _jagiellonska_range([[46.5, 0.26], [46.55, -14.9], [36.02, -14.75], [36.03, 0.27]],
		8.5, 4.0, sand, ochre, 0.7)
	_jagiellonska_facades(return_wall, 8.5, sand, stone, JagiellonskaFront.DRESSED, {
		0: [[1, 1.2, 1, 1.2], 1, 3.9, {"lobby": 2, "closes": false, "tall": 2.35, "base_tone": 0.14}],
	}, [2])
	var court := _jagiellonska_range([[16.55, 0.27], [16.8, -20.62], [26.63, -20.36], [26.55, 0.27]],
		7.9, 3.9, sand.darkened(0.06), tile)
	_jagiellonska_facades(court, 7.9, sand, stone, JagiellonskaFront.DRESSED, {
		0: [[1, 1, 1.2, 1, 1], 1, 3.70, {"doors": [2], "base_tone": 0.14}],
	}, [1, 2])
	var rear := _jagiellonska_range([[36.04, -14.85], [34.48, -36.82], [47.59, -36.62], [46.53, -14.88]],
		8.4, 4.4, sand, tile)
	_jagiellonska_facades(rear, 8.4, sand, stone, JagiellonskaFront.PLAIN, {
		2: [[1, 1.1, 1], 1, 3.70, {"base_tone": 0.14}],
	}, [0, 1])
	var bay := _lpoly([[33.66, 0.20], [36.0, 0.20], [36.0, -7.18], [33.82, -7.18],
		[33.58, -4.26], [32.05, -3.7], [31.73, -2.2], [32.3, -0.86]])
	_jagiellonska_deck(bay, 8.4, sand, ochre)
	_pyramid(bay, _g + 8.42, _g + 11.4, ochre)
	# The white chimney stacks along the ridges (3D Tiles view, 2026-12-22).
	for at: Array in [[21.5, 4.2, 12.4], [27.5, 7.6, 12.2], [35.5, 4.0, 12.6], [41.5, 6.0, 12.6],
			[41.3, -5.0, 12.0], [41.2, -11.0, 12.0], [21.7, -7.0, 11.4], [41.0, -26.0, 12.3]]:
		_lbox(at[0], at[1], 0.62, 0.42, _g + 9.6, _g + at[2] + 0.9, Color("#e9e6dc"), M_STONE, Color("#8d7f78"))


## Świętych Cyryla i Metodego 4 (3D Tiles view and Mapillary street photos, 2026-12-22): a plain
## cream housing block of five floors, 70 m long, its windows in even rows, under a flat dark roof
## with a row of small vents and stair houses. The end towards Jagiellońska shows over the parish house.
func _cyryla_metodego_4(outline: PackedVector2Array) -> void:
	var origin := Vector2(560.6, -2307.2)
	var along := Vector2(0.8176, -0.5758)
	kit_front(origin, origin + along)
	_g = _ground_under(outline)
	var height := 16.6
	var cream := Color("#e4d6b0")
	var roof := Color("#54575e")
	var ring := _jagiellonska_deck(outline, height, cream, cream.lightened(0.15))
	var fronts := {}
	var yards: Array = []
	for i in ring.size():
		var side := ring[(i + 1) % ring.size()] - ring[i]
		var length := side.length()
		if length < 5.0:
			continue
		# The long wall on the street has the stairs and doors, and the end wall four windows a floor.
		var out := _out(ring, ring[i], ring[(i + 1) % ring.size()])
		if absf(side.normalized().dot(along)) > 0.9 and out.dot(Vector2(along.y, -along.x)) > 0.5 and length > 30.0:
			fronts[i] = [[1, 1, -0.6, 1, 1, 1, 1, 1, -0.6, 1, 1, 1], 4, 3.2,
					{"window": 0.66, "stairs": [0.21, 0.705], "doors": [2, 7]}]
		elif absf(side.normalized().dot(along)) < 0.3:
			fronts[i] = [[1, 1, 1, 1], 4, 3.2, {"window": 0.66}]
		else:
			yards.append(i)
	_jagiellonska_facades(ring, height, cream, Color("#c9b88c"), JagiellonskaFront.PLAIN, fronts, yards,
			Color("#5b4a3c"))
	# The dark membrane inside the parapet's pale rim, then the stair houses and the vents.
	for inner in Geometry2D.offset_polygon(ring, -0.45):
		if inner.size() >= 3 and not Geometry2D.is_polygon_clockwise(inner) == Geometry2D.is_polygon_clockwise(ring):
			inner.reverse()
		_cap(inner, _g + height + 0.04, roof)
	for u: float in [12.0, 34.0]:
		_lbox(u, 7.0, 1.7, 1.2, _g + height - 0.05, _g + height + 1.9, cream.darkened(0.05), M_STONE, roof.lightened(0.1))
	for i in 9:
		var u := 5.0 + 5.2 * i
		_lbox(u, 4.2 if i % 2 == 0 else 10.2, 0.45, 0.42, _g + height - 0.05, _g + height + 1.0 + 0.3 * (i % 3), Color("#b8b2a6"))


func _jagiellonska_praga_i(outlines: Array) -> void:
	var origin := Vector2(387.0, -2500.0)
	kit_front(origin, origin + JAGIELLONSKA_AXIS)
	_g = _ground_under(outlines[0])
	var tower := Color("#d5d5d0")
	var core := _jagiellonska_deck(outlines[0], 36.8, tower, JAGIELLONSKA_ASPHALT)
	_lbox(215.3, 9.8, 4.3, 2.3, _g + 36.78, _g + 40.2, tower,
		M_STONE, JAGIELLONSKA_ASPHALT.lightened(0.17))
	var trim := Color("#797571")
	_jagiellonska_facades(core, 36.8, tower, trim, JagiellonskaFront.ESTATE, {
		13: [[1.25, 1.25, -0.65, 1], 10, 3.42, {"bal": [0, 1], "stairs": [0.68], "doors": [2]}],
		9: [[-1.3, 1, -0.55], 10, 3.42, {"doors": [0]}],
		0: [[1, 1.2], 10, 3.42, {"bal": [0, 1]}],
		2: [[1, 1.2], 10, 3.42, {"bal": [0, 1]}],
		6: [[1, 1, 1.2], 10, 3.42, {"bal": [1, 2]}],
	}, [3, 5])
	_g = _ground_under(outlines[1])
	var slab := Color("#c1b8a3")
	var no44 := _jagiellonska_deck(outlines[1], 14.8, slab, JAGIELLONSKA_ASPHALT)
	var module := [1.25, 1, 1, -0.55, 1, 1.25, 1, 1]
	_jagiellonska_facades(no44, 14.8, slab, trim, JagiellonskaFront.ESTATE, {
		38: [module + module + module + module, 3, 3.42,
			{"bal": [0, 4, 7, 11, 14, 18, 21, 25], "window": 1.15,
			"doors": [3, 10, 17, 24], "stairs": [0.108, 0.358, 0.608, 0.858]}],
		0: [[1, -1.15], 3, 3.42], 37: [[-1.1, 1], 3, 3.42],
	}, [3, 5, 7, 12, 14, 16, 21, 23, 26, 30, 32, 34])
	for i in 16:
		var u := 69.0 + 8.05 * i
		var v := lerpf(13.4, 2.2, float(i) / 15.0)
		_lbox(u, v, 0.6, 0.45, _g + 14.78, _g + 15.45, Color("#928e87"))
	for i in range(2, 5):
		_g = _ground_under(outlines[i])
		var height := 10.7 if i == 4 else 14.0
		var plaster := Color("#bd9a87") if i == 4 else Color("#c5bdad")
		var block := _jagiellonska_deck(outlines[i], height, plaster, JAGIELLONSKA_ASPHALT)
		if i == 4:
			_jagiellonska_facades(block, height, plaster, trim, JagiellonskaFront.ESTATE, {
				18: [[1, 1.25, 1, -0.6, 1, 1, 1.25, 1, -0.6, 1, 1.25, 1, 1], 2, 3.2,
					{"bal": [1, 5, 8], "doors": [3, 7], "window": 0.93}],
				0: [[1, 1.15], 2, 3.2],
			}, [1, 3, 5, 10, 12, 14])
		else:
			_jagiellonska_facades(block, height, plaster, trim, JagiellonskaFront.ESTATE, {
				7: [[1, 1, 1.2, -0.6, 1.2, 1, 1], 3, 3.25, {"bal": [1, 4], "doors": [3]}],
			}, [3, 4])


func _jagiellonska_bialostocka(outlines: Array) -> void:
	var origin := Vector2(909.0, -2183.0)
	kit_front(origin, origin + Vector2(0.813, -0.582))
	_g = _ground_under(outlines[0])
	var old_wall := Color("#b5ac9e")
	var rear_brick := Color("#8f6e5c")
	var trim := Color("#847365")
	var no4 := _jagiellonska_range([[-0.74, 2.05], [23.1, 2.22], [22.97, 13.35], [-0.98, 13.25]],
		16.0, 3.6, old_wall, JAGIELLONSKA_ASPHALT, 0.42)
	_jagiellonska_facades(no4, 16.0, old_wall, trim, JagiellonskaFront.DRESSED, {
		0: [[1, 1.1, 1, 1.35, -0.42, 1, 1.1, 1], 4, 3.65,
			{"doors": [3], "stairs": [0.585], "bal": [0, 2, 4, 6], "bal_rows": 3, "hood": true}],
	}, [2])
	var west_wing := _jagiellonska_range([[-1.02, 13.27], [-1.26, 35.24], [4.55, 35.27], [4.6, 13.33]],
		15.8, 2.9, rear_brick, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(west_wing, 15.8, rear_brick, trim, JagiellonskaFront.PLAIN, {}, [2])
	var east_wing := _jagiellonska_range([[17.51, 13.41], [17.28, 28.05], [22.8, 28.12], [22.92, 13.42]],
		15.8, 2.9, old_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(east_wing, 15.8, old_wall, trim, JagiellonskaFront.PLAIN, {}, [0])
	var back_wing := _jagiellonska_range([[4.61, 27.99], [22.79, 28.13], [22.64, 35.43], [4.57, 35.28]],
		15.8, 2.9, old_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(back_wing, 15.8, old_wall, trim, JagiellonskaFront.PLAIN, {}, [0, 2])
	_g = _ground_under(outlines[1])
	var no6_wall := Color("#cbc7bb")
	var no6 := _jagiellonska_range([[23.27, 2.24], [46.43, 2.84], [46.13, 15.88], [23.08, 15.74]],
		18.6, 2.4, no6_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no6, 18.6, no6_wall, trim, JagiellonskaFront.PLAIN, {
		0: [[1, 1.2, 1, 1, 1.2, 1, 1], 5, 3.65,
			{"doors": [3], "bal": [0, 3, 6], "bal_rows": 4, "window": 0.75}],
	}, [2])
	_g = _ground_under(outlines[2])
	var return_wall := Color("#b6aea2")
	var no6_rear := _jagiellonska_range([[23.08, 18.25], [22.77, 35.43], [28.54, 35.61], [28.77, 18.29]],
		19.2, 1.3, return_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no6_rear, 19.2, return_wall, trim, JagiellonskaFront.PLAIN, {}, [2])
	_g = _ground_under(outlines[3])
	var no8_wall := Color("#c3bcb0")
	var no8 := _jagiellonska_range([[46.53, 2.83], [69.92, 3.24], [69.73, 15.11], [46.26, 14.57]],
		16.0, 1.8, no8_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(no8, 16.0, no8_wall, trim, JagiellonskaFront.PLAIN, {
		0: [[1, 1.2, 1, 1, 1.2, 1, 1], 4, 3.60, {"doors": [3], "bal": [1, 4], "bal_rows": 4}],
		1: [[1, 1.2, 1], 4, 3.60],
	}, [2])


func _jagiellonska_bialostocka_school(outlines: Array) -> void:
	var origin := Vector2(909.0, -2183.0)
	kit_front(origin, origin + Vector2(0.813, -0.582))
	_g = _ground_under(outlines[0])
	var school := Color("#b1a89a")
	var tile := Color("#a45653")
	var classroom := _jagiellonska_range([[114.9, 23.11], [118.4, 85.97], [134.67, 85.27], [131.0, 22.24]],
		12.1, 5.1, school, tile, 1.2)
	var school_trim := Color("#77716b")
	_jagiellonska_facades(classroom, 12.1, school, school_trim, JagiellonskaFront.PUBLIC, {
		3: [[1, 1.2, 1], 2, 3.86, {"window": 1.04}],
		1: [[1, 1.2, 1], 2, 3.86, {"window": 0.94}],
	}, [0])
	# A cross hip projects towards Brzeska, while the yard slope runs the full length.
	var crossing := _jagiellonska_range([[122.8, 44.62], [133.18, 44.44], [134.24, 62.94], [123.2, 63.17]],
		12.65, 5.35, school, tile, 0.48)
	_jagiellonska_facades(crossing, 12.65, school, school_trim, JagiellonskaFront.PUBLIC, {
		1: [[1, 1.2, 1.3, 1.2, 1], 2, 4.05, {"lobby": 2, "arched": false, "window": 1.02}],
	}, [])
	# The long Brzeska wall has classroom rows either side of the projecting centre.
	var a := classroom[2]
	var b := classroom[3]
	var out := _out(classroom, a, b)
	for span: Vector2 in [Vector2(0, 0.34), Vector2(0.67, 1.0)]:
		var width := kit_front_out(a.lerp(b, span.x), a.lerp(b, span.y), out)
		kit_night("public_dark", 12.1)
		_jagiellonska_street(width, 12.1, school, school_trim, JAGIELLONSKA_IVORY, JagiellonskaFront.PUBLIC,
				[[1, 1, 1, -0.55, 1, 1], 2, 3.86, {"window": 1.02}])
	kit_front(origin, origin + Vector2(0.813, -0.582))
	# The current hall is newer than the orbit capture. Its street annex steps up over the dark base.
	_g = _ground_under(outlines[1])
	var gym_wall := Color("#c7c3b5")
	var hall := _jagiellonska_deck(outlines[1], 11.8, gym_wall, JAGIELLONSKA_ASPHALT)
	_jagiellonska_facades(hall, 11.8, gym_wall, school_trim, JagiellonskaFront.PUBLIC, {}, [0, 1])
	_g = _ground_under(outlines[2])
	var annex := _simplify(outlines[2], 0.26)
	_prism(annex, _g - 1.2, _g + 2.9, Color("#62605d"), Color.TRANSPARENT)
	_prism(annex, _g + 2.9, _g + 12.6, gym_wall, JAGIELLONSKA_ASPHALT)
	_collide(annex)
	_jagiellonska_facades(annex, 12.6, gym_wall, Color("#62605d"), JagiellonskaFront.PUBLIC, {
		1: [[1.65, 1.65, 1, 0.8, 0.8], 2, 3.05, {"lobby": 3, "window": 1.62, "blind_base": true}],
		2: [[-1.6, 1, 1], 2, 3.05, {"window": 0.75, "blind_base": true}],
	}, [])
	_g = _ground_under(outlines[3])
	_jagiellonska_deck(outlines[3], 3.5, Color("#777773"), JAGIELLONSKA_ASPHALT)


## The Ahrens house in the 3D capture has an exposed interior. The two public
## elevations keep their surviving stonework and the yard walls show bare brick.
func _jagiellonska_ahrens_shell() -> void:
	var origin := _o
	var axis := _a
	var plan := _lpoly([[56.0, -23.2], [78.4, -23.0], [76.95, 14.6], [54.0, 14.4]])
	var eaves := [23.6, 22.1, 22.6, 21.9]
	var street: Array = [1, 1, 1.18, 1.34, 1.18, 1, 1]
	var side: Array = [-2.8, 1, 1, -0.8, 1, 1, -1.3]
	var rear: Array = [1, 1, 1.25, -0.6, 1.25, 1, 1]
	var rhythms: Array = [street, side, rear, []]
	var brick := Color("#a16f59")
	for edge in plan.size():
		var a := plan[edge]
		var b := plan[(edge + 1) % plan.size()]
		var out := _out(plan, a, b)
		var width := kit_front_out(a, b, out)
		var height: float = eaves[edge]
		var outer := Color("#c9c1b1") if edge == 0 else brick
		_jagiellonska_exposed_wall(width, height, outer, brick.darkened(0.26), rhythms[edge], edge == 0)
		if edge == 0:
			var stone := Color("#a79b8a")
			kit_ledge(0.09, width - 0.09, _g + 22.94, 0.31, stone, 0.21)
			kit_ledge(0.12, width - 0.12, _g + 4.16, 0.16, stone, 0.19)
			kit_ledge(0.12, width - 0.12, _g + 12.94, 0.13, stone, 0.16)
			for u: float in kit_rhythm(0.6, width - 0.6, street):
				kit_ledge(u - 0.69, u + 0.69, _g + 7.26, 0.14, stone, 0.17)
	_collide(plan)
	kit_front(origin, origin + axis)


## Lay masonry in courses around empty slots. The interior face and reveals
## give the surviving walls their thickness. Only the narrow wall heads are capped.
func _jagiellonska_exposed_wall(width: float, height: float, outer: Color, inner: Color,
		rhythm: Array, street: bool) -> void:
	var depth := 0.60
	var jamb := Vector3(-_a.x, 0, -_a.y)
	var rows := 6 if street else 5
	var centres := kit_rhythm(0.70, width - 0.70, rhythm)
	var floor_height := (height - 1.25) / rows
	var floor := -1.2
	var hw := 0.61 if street else 0.57
	for row in (rows if not centres.is_empty() else 0):
		var bottom := 1.00 + floor_height * row
		var top := bottom + (2.17 if street else 1.95)
		_jagiellonska_masonry(0.0, width, floor, bottom, depth, outer, inner)
		var left := 0.0
		for i in centres.size():
			var u := centres[i]
			var gate := street and row == 0 and i == 3
			var half := 1.08 if gate else hw
			_jagiellonska_masonry(left, u - half, bottom, top, depth, outer, inner)
			var s := u - half
			var t := u + half
			var b := _g + bottom
			var y := _g + top
			var a0 := _w(s, 0)
			var a1 := _w(s, -depth)
			var c0 := _w(t, 0)
			var c1 := _w(t, -depth)
			var reveal := inner.lightened(0.10)
			_quad(Vector3(a0.x, b, a0.y), Vector3(a1.x, b, a1.y),
					Vector3(a1.x, y, a1.y), Vector3(a0.x, y, a0.y), -jamb, reveal)
			_quad(Vector3(c0.x, b, c0.y), Vector3(c1.x, b, c1.y),
					Vector3(c1.x, y, c1.y), Vector3(c0.x, y, c0.y), jamb, reveal)
			_quad(Vector3(a0.x, b, a0.y), Vector3(a1.x, b, a1.y),
					Vector3(c1.x, b, c1.y), Vector3(c0.x, b, c0.y), Vector3.UP, reveal)
			_quad(Vector3(a0.x, y, a0.y), Vector3(a1.x, y, a1.y),
					Vector3(c1.x, y, c1.y), Vector3(c0.x, y, c0.y), Vector3.DOWN, reveal)
			left = t
		_jagiellonska_masonry(left, width, bottom, top, depth, outer, inner)
		floor = top
	_jagiellonska_masonry(0.0, width, floor, height, depth, outer, inner)
	var crown := PackedVector2Array([_w(0.01, 0.0), _w(width - 0.01, 0.0),
		_w(width - 0.01, -depth), _w(0.01, -depth)])
	_cap(crown, _g + height, inner.lightened(0.25))


func _jagiellonska_masonry(u0: float, u1: float, y0: float, y1: float, depth: float,
		outer: Color, inner: Color) -> void:
	var a := _w(u0, 0)
	var b := _w(u1, 0)
	_wall(a, b, _g + y0, _g + y1, _b, outer)
	_wall(a - _b * depth, b - _b * depth, _g + y0, _g + y1, -_b, inner)
# --- Stalowa, Konopacka and 11 Listopada (N18) ---------------------------------------------

## Each parcel has an OSM anchor and the wall volumes found in the reference survey.
## A volume records eave, rise, roof shape, ridge bearing, wall, roof, and its plan.
## The last value is the base above grade for an elevated roof volume.
const N18_FRONTAGES := {
	"stalowa_north": [
		# Stalowa 1.
		[Vector2(797.98, -2705.65), [
			[17.20, 3.30, PragaNorthRoof.HIP, -27.26, Color("#cec9b9"), Color("#525863"),
				[788.50, -2714.60, 780.30, -2703.80, 789.40, -2692.80, 812.10, -2704.80, 816.10, -2706.50,
				 810.70, -2717.20, 807.00, -2715.50, 804.80, -2716.10, 804.20, -2713.90, 794.30, -2708.80,
				 792.40, -2710.20, 793.00, -2710.90, 792.70, -2711.60], -1.25],
		]],
		# Stalowa 5.
		[Vector2(841.37, -2727.05), [
			[16.20, 1.50, PragaNorthRoof.GABLE, -27.26, Color("#b9ad91"), Color("#555961"),
				[847.90, -2737.50, 845.40, -2736.20, 844.70, -2736.40, 838.20, -2733.10, 837.90, -2732.40,
				 833.30, -2730.00, 832.90, -2730.30, 828.70, -2728.10, 835.40, -2716.30, 854.00, -2726.00], -1.25],
		]],
		# Stalowa 7.
		[Vector2(865.53, -2739.35), [
			[16.50, 2.10, PragaNorthRoof.GABLE, -27.26, Color("#c9bc9d"), Color("#555760"),
				[876.20, -2752.40, 851.20, -2740.00, 850.90, -2739.70, 851.10, -2739.00, 847.90, -2737.50,
				 854.00, -2726.00, 882.50, -2740.60], -1.25],
		]],
		# Stalowa 9.
		[Vector2(892.64, -2756.55), [
			[17.60, 2.30, PragaNorthRoof.GABLE, -27.26, Color("#a99a87"), Color("#54616e"),
				[898.11, -2764.15, 876.01, -2752.76, 882.50, -2740.40, 904.70, -2751.90], -1.25],
			[16.00, 1.90, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a68f79"), Color("#59636c"),
				[878.30, -2754.60, 877.70, -2756.90, 874.70, -2755.20, 876.01, -2752.76, 879.24, -2754.43], -1.25],
			[15.20, 2.20, PragaNorthRoof.GABLE_TURN, -27.26, Color("#987c6d"), Color("#58606a"),
				[888.50, -2770.20, 891.20, -2765.50, 892.10, -2765.10, 893.00, -2765.50, 894.10, -2763.50,
				 893.50, -2762.50, 893.66, -2761.86, 898.11, -2764.15, 893.50, -2772.70], -1.25],
		]],
	],
	"stalowa_south_west": [
		# Stalowa 4.
		[Vector2(842.32, -2692.95), [
			[16.70, 2.50, PragaNorthRoof.GABLE, -27.26, Color("#c1ae82"), Color("#565c66"),
				[822.00, -2686.40, 825.75, -2679.24, 843.30, -2688.28, 842.50, -2689.30, 851.50, -2693.80,
				 851.70, -2692.61, 869.50, -2701.78, 865.90, -2708.80], -1.25],
			[15.60, 1.80, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a99177"), Color("#565c66"),
				[826.40, -2678.00, 831.10, -2680.30, 833.10, -2676.60, 845.60, -2682.80, 843.70, -2686.40,
				 843.30, -2688.28, 825.75, -2679.24], -1.25],
			[15.90, 2.00, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a68b78"), Color("#565c66"),
				[851.70, -2692.60, 852.80, -2691.50, 854.80, -2687.30, 867.40, -2693.60, 865.20, -2698.00,
				 870.10, -2700.60, 869.50, -2701.78], -1.25],
		]],
		# Setback court crosswing.
		[Vector2(827.22, -2670.90), [
			[13.20, 2.00, PragaNorthRoof.GABLE, -27.26, Color("#b6a787"), Color("#54565f"),
				[817.30, -2668.60, 819.90, -2663.40, 830.50, -2668.60, 830.60, -2669.10, 832.20, -2669.90,
				 833.00, -2671.90, 834.20, -2671.40, 836.10, -2667.70, 836.90, -2667.40, 842.10, -2670.40,
				 837.80, -2678.80], -1.25],
		]],
	],
	"stalowa_south_east": [
		# Stalowa 6.
		[Vector2(883.72, -2714.10), [
			[16.70, 2.50, PragaNorthRoof.GABLE, -27.26, Color("#b9b0a1"), Color("#505560"),
				[886.40, -2711.60, 894.90, -2716.00, 895.75, -2714.67, 910.77, -2722.41, 906.90, -2729.90,
				 865.90, -2708.80, 869.75, -2701.28, 887.05, -2710.19], -1.25],
			[15.50, 1.80, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a99177"), Color("#505560"),
				[877.20, -2698.50, 888.77, -2704.29, 886.01, -2709.66, 869.75, -2701.28, 870.10, -2700.60,
				 870.70, -2700.40, 875.10, -2702.60], -1.25],
			[15.60, 2.00, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a68b78"), Color("#505560"),
				[889.60, -2704.70, 887.05, -2710.19, 886.01, -2709.66, 888.77, -2704.29], -1.25],
			[15.60, 2.00, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a68b78"), Color("#505560"),
				[895.75, -2714.67, 898.90, -2709.20, 907.30, -2713.30, 906.20, -2715.20, 912.80, -2718.50,
				 910.77, -2722.41], -1.25],
		]],
		# Stalowa 8 / Mała 7.
		[Vector2(915.05, -2719.15), [
			[17.80, 2.70, PragaNorthRoof.GABLE, -27.26, Color("#a99c88"), Color("#575b65"),
				[917.50, -2718.40, 917.50, -2720.50, 919.60, -2721.60, 921.70, -2721.70, 922.80, -2723.10,
				 928.90, -2726.20, 929.10, -2726.70, 930.70, -2727.50, 931.40, -2726.10, 929.81, -2724.67,
				 934.90, -2727.30, 928.30, -2740.30, 906.90, -2729.90, 913.80, -2716.60], -1.25],
			[16.20, 2.00, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a1826d"), Color("#555962"),
				[932.30, -2719.80, 935.10, -2719.70, 934.40, -2717.40, 928.70, -2715.00, 928.40, -2714.40,
				 921.50, -2710.80, 921.79, -2710.25, 939.20, -2719.22, 934.90, -2727.30, 929.81, -2724.67], -1.25],
			[17.00, 2.30, PragaNorthRoof.GABLE, -27.26, Color("#a18877"), Color("#575b65"),
				[927.50, -2699.20, 934.80, -2702.50, 944.80, -2707.90, 939.20, -2719.22, 921.79, -2710.25], -1.25],
		]],
		# Stalowa 10.
		[Vector2(943.76, -2741.45), [
			[17.60, 2.40, PragaNorthRoof.GABLE, -27.26, Color("#c0b4a0"), Color("#565c67"),
				[928.30, -2740.30, 934.90, -2727.30, 937.60, -2728.70, 936.50, -2730.80, 936.90, -2731.00,
				 936.70, -2731.40, 936.30, -2731.20, 934.80, -2734.20, 937.50, -2735.50, 939.00, -2732.60,
				 938.70, -2732.50, 938.90, -2732.00, 949.50, -2737.40, 949.20, -2738.10, 953.20, -2740.10,
				 953.40, -2739.60, 959.50, -2742.70, 959.60, -2743.10, 954.10, -2753.50, 953.50, -2753.60], -1.25],
		]],
		# Stalowa 12.
		[Vector2(967.22, -2755.30), [
			[18.50, 3.00, PragaNorthRoof.MANSARD, -27.26, Color("#a79a87"), Color("#525763"),
				[954.00, -2753.90, 958.77, -2744.76, 972.32, -2751.74, 972.00, -2752.30, 979.10, -2756.00,
				 979.55, -2755.46, 986.30, -2758.94, 981.30, -2768.10], -1.25],
			[17.10, 2.20, PragaNorthRoof.GABLE_TURN, -27.26, Color("#a2917d"), Color("#5e626b"),
				[959.50, -2743.40, 962.00, -2744.70, 963.20, -2742.60, 963.80, -2742.90, 963.50, -2743.40,
				 968.60, -2746.10, 968.90, -2745.60, 970.10, -2746.30, 969.10, -2748.20, 971.60, -2749.50,
				 972.32, -2751.74, 958.77, -2744.76], -1.25],
			[17.30, 1.90, PragaNorthRoof.GABLE_TURN, -27.26, Color("#9b8572"), Color("#525763"),
				[981.10, -2755.10, 983.80, -2756.40, 984.90, -2754.50, 987.80, -2756.20, 986.30, -2758.94,
				 979.55, -2755.46], -1.25],
		]],
	],
	"listopada_east": [
		# 11 Listopada 18 / Stalowa 3.
		[Vector2(815.65, -2726.35), [
			[16.70, 2.60, PragaNorthRoof.GABLE, -55.26, Color("#c7b8a0"), Color("#555a63"),
				[800.40, -2731.60, 806.20, -2727.50, 807.60, -2727.50, 808.90, -2726.80, 810.48, -2723.64,
				 817.58, -2733.87, 817.30, -2734.30, 818.20, -2735.80, 818.85, -2735.71, 821.19, -2739.08,
				 810.80, -2746.30], -1.25],
			[16.60, 2.70, PragaNorthRoof.HIP, -27.26, Color("#cfc6b4"), Color("#565b65"),
				[812.70, -2719.20, 812.60, -2717.90, 810.80, -2716.80, 816.10, -2706.50, 835.40, -2716.30,
				 828.70, -2728.10, 824.80, -2726.20, 824.40, -2725.40, 822.40, -2724.40, 821.70, -2725.60,
				 822.20, -2726.50, 819.00, -2732.50, 818.20, -2732.90, 817.58, -2733.87, 810.48, -2723.64], -1.25],
		]],
		# 11 Listopada 18A.
		[Vector2(821.51, -2750.10), [
			[16.50, 2.00, PragaNorthRoof.GABLE, -55.26, Color("#c0aa8a"), Color("#53575f"),
				[821.10, -2761.00, 810.80, -2746.30, 821.60, -2738.80, 824.20, -2742.70, 823.80, -2743.00,
				 828.30, -2749.40, 828.80, -2749.10, 831.90, -2753.40], -1.25],
		]],
		# 11 Listopada 20.
		[Vector2(831.72, -2765.65), [
			[16.10, 1.80, PragaNorthRoof.GABLE, -55.26, Color("#c9c4b0"), Color("#585c65"),
				[822.90, -2763.70, 833.20, -2756.50, 836.20, -2760.70, 835.80, -2761.00, 840.80, -2768.00,
				 841.20, -2767.60, 844.30, -2771.80, 839.11, -2775.00, 831.13, -2775.00], -1.25],
		]],
	],
	"konopacka_west": [
		# Stalowa 14 lower return at the edge.
		[Vector2(1020.24, -2767.65), [
			[17.60, 2.10, PragaNorthRoof.GABLE, 59.92, Color("#bba99d"), Color("#5a6068"),
				[1012.00, -2769.70, 1016.70, -2760.20, 1018.20, -2760.10, 1028.50, -2765.60, 1023.56, -2775.00,
				 1021.96, -2775.00], -1.25],
		]],
		# Tall insert north of Mała.
		[Vector2(1025.84, -2757.15), [
			[24.40, 2.80, PragaNorthRoof.HIP, 59.92, Color("#d9c4b5"), Color("#a8b0b7"),
				[1017.40, -2759.60, 1019.80, -2755.30, 1019.30, -2753.50, 1019.90, -2752.20, 1021.70, -2751.70,
				 1023.40, -2748.50, 1032.00, -2753.10, 1033.00, -2757.30, 1028.50, -2765.60], -1.25],
			[26.40, 0.80, PragaNorthRoof.HIP, 59.92, Color("#c2c3c2"), Color("#aeb7c1"),
				[1028.77, -2756.08, 1024.79, -2753.77, 1022.24, -2758.18, 1026.22, -2760.49], 25.00],
		]],
		# Konopacka 9 / Mała 15 corner.
		[Vector2(1035.84, -2736.15), [
			[17.20, 2.40, PragaNorthRoof.GABLE, 59.92, Color("#aca99e"), Color("#525761"),
				[1033.58, -2727.08, 1033.10, -2728.40, 1035.10, -2729.50, 1036.10, -2727.50, 1035.80, -2727.30,
				 1040.70, -2718.60, 1052.00, -2724.70, 1052.10, -2725.20, 1042.00, -2742.80, 1039.70, -2743.40,
				 1027.76, -2737.14], -1.25],
			[17.20, 2.30, PragaNorthRoof.GABLE, -27.26, Color("#a9a396"), Color("#585b65"),
				[1019.20, -2717.60, 1028.40, -2722.20, 1028.30, -2722.50, 1033.80, -2725.40, 1033.58, -2727.08,
				 1027.76, -2737.14, 1013.00, -2729.40], -1.25],
		]],
	],
	"konopacka_east": [
		# Silver-roofed range north of the green corner.
		[Vector2(1087.91, -2732.10), [
			[17.90, 5.10, PragaNorthRoof.MANSARD, 59.92, Color("#cbbab2"), Color("#a9afb6"),
				[1075.40, -2736.60, 1086.30, -2718.20, 1097.90, -2725.53, 1087.11, -2744.16], -1.25],
			[17.90, 3.00, PragaNorthRoof.GABLE, -42.45, Color("#c2b3a7"), Color("#a9afb6"),
				[1091.70, -2742.10, 1089.50, -2745.70, 1087.11, -2744.16, 1089.22, -2740.51], -1.25],
			[17.90, 3.00, PragaNorthRoof.GABLE, -42.45, Color("#c2b3a7"), Color("#a9afb6"),
				[1098.00, -2725.60, 1096.00, -2729.00, 1096.10, -2730.00, 1098.20, -2731.40, 1096.50, -2734.00,
				 1094.40, -2732.80, 1093.52, -2733.09], -1.25],
		]],
		# Green-roofed Konopacka corner and return.
		[Vector2(1105.42, -2710.80), [
			[17.00, 6.40, PragaNorthRoof.MANSARD, 59.92, Color("#bec4a6"), Color("#3c7976"),
				[1099.40, -2726.50, 1087.00, -2718.70, 1101.50, -2695.20, 1113.51, -2702.52], -1.25],
			[17.00, 6.40, PragaNorthRoof.MANSARD, -42.45, Color("#bec4a6"), Color("#3c7976"),
				[1121.20, -2707.20, 1114.00, -2718.90, 1106.90, -2714.40, 1102.76, -2721.08, 1113.51, -2702.52], -1.25],
		]],
	],
}


## Match only the surveyed parcels so nearby Wileńska and Inżynierska keep their sites.
func _find_n18_frontages() -> void:
	var outlines := {}
	var anchors: Array[Vector2] = []
	for plots: Array in N18_FRONTAGES.values():
		for plot: Array in plots:
			anchors.append(plot[0])
	var search := Rect2(774.0, -2780.0, 354.0, 134.0)
	for building: Dictionary in data["buildings"]:
		var p: Array = building["p"]
		if p.size() < 6 or float(building["mh"]) > 0.1 or not search.has_point(Vector2(p[0], p[1])):
			continue
		var ring := _pts(p)
		var bounds := _box_of([ring])
		for anchor: Vector2 in anchors:
			if not outlines.has(anchor) and bounds.has_point(anchor) and Geometry2D.is_point_in_polygon(anchor, ring):
				outlines[anchor] = ring
	for key: String in N18_FRONTAGES:
		var plots: Array = N18_FRONTAGES[key]
		var zone: Array[PackedVector2Array] = []
		for plot: Array in plots:
			var ring: PackedVector2Array = outlines.get(plot[0], PackedVector2Array())
			if ring.is_empty() or ring in zone:
				break
			zone.append(ring)
		if zone.size() != plots.size():
			continue
		for i in plots.size():
			var ring := zone[i]
			var centre := _centre(ring)
			if not Geometry2D.is_point_in_polygon(centre, ring):
				# The OSM shell uses its vertex mean even when the mean is in an open court.
				zone.append(_square(centre, 0.26))
		if key == "stalowa_south_east":
			# The Stalowa 8 LoD2 run's bounding centre is inside its open court.
			zone.append(_square(Vector2(926.29, -2719.40), 0.26))
		_add_site(key, zone)
		sites[-1]["quiet"] = true


func _build_n18_frontage(site: Dictionary) -> void:
	var key: String = site["key"]
	var plots: Array = N18_FRONTAGES[key]
	_mode = M_STONE
	for i in plots.size():
		var plot: Array = plots[i]
		var anchor: Vector2 = plot[0]
		_g = _ground_under(site["zone"][i])
		for volume: Array in plot[1]:
			var ring := kit_ccw(_pts(volume[6]))
			var along := Vector2.from_angle(deg_to_rad(float(volume[3])))
			kit_front(anchor, anchor + along)
			_n18_roof_volume(ring, _g + float(volume[7]), _g + float(volume[0]),
				volume[1], volume[2], volume[4], volume[5])
			if float(volume[7]) < 0.0:
				_collide(ring)
		if key == "konopacka_east":
			_n18_konopacka_dormers(i)
	_n18_facades(key, plots, site["zone"])


func _n18_roof_volume(ring: PackedVector2Array, foot: float, eave: float, rise: float,
		shape: int, wall: Color, roof: Color) -> void:
	_prism(ring, foot, eave, wall, Color.TRANSPARENT)
	var plan := PackedVector2Array()
	for p: Vector2 in ring:
		plan.append(_local(p))
	_praga_north_roof(plan, eave, rise, shape, wall, roof, 0.02)


## The three attic rows use the signed dormer volumes and a lit sash in each face.
func _n18_konopacka_dormers(plot: int) -> void:
	if plot == 0:
		_n18_dormer_row(Vector2(1075.4, -2736.6), Vector2(1086.3, -2718.2),
			Vector2(-1.0, 0.5), 6, 17.9, Color("#cbbab2"), Color("#a9afb6"))
	else:
		_n18_dormer_row(Vector2(1087.0, -2718.7), Vector2(1101.5, -2695.2),
			Vector2(-1.0, 0.5), 7, 17.0, Color("#bec4a6"), Color("#3c7976"))
		_n18_dormer_row(Vector2(1101.5, -2695.2), Vector2(1121.2, -2707.2),
			Vector2(0.65, 0.75), 5, 17.0, Color("#bec4a6"), Color("#3c7976"))


func _n18_dormer_row(a: Vector2, b: Vector2, out: Vector2, count: int, eave: float,
		wall: Color, roof: Color) -> void:
	var width := kit_front_out(a, b, out)
	kit_flat(6.0) # Profile: flats_warm
	kit_night("flats_warm", eave + 4.0)
	for i in count:
		var centre := width * (float(i) + 1.0) / (float(count) + 1.0)
		var ring := _rect(centre, -1.32, 0.91, 1.55)
		_n18_roof_volume(ring, _g + eave - 0.25, _g + eave + 2.80, 1.18,
			PragaNorthRoof.GABLE_TURN, wall, roof)
		kit_face(0.23)
		kit_casement(centre, _g + eave + 0.87, 1.44, 0.51, Color("#f7f1de"), N18_GLASS, Bars.MULLION, true)


## Street rows use (parcel, volume, edge) in the signed plan, followed by the
## photo rhythm, upper floor count and ground-floor height above grade.
## Balcony entries index the occupied window bays. Negative widths leave space
## for a blind pier or a stair landing. The Mała and Wileńska turns span seams
## between two roof volumes, so their rhythms are written in two adjacent rows.
const N18_STREETS := {
	"stalowa_north": [
		[Vector3i(0, 0, 1), [1, 1, 1, 1], 4, 3.55, {"bal": [0, 3], "shop": [Vector2(0.31, 1.18)], "word": "SKLEP"}],
		[Vector3i(0, 0, 3), [1], 4, 3.55, {}],
		[Vector3i(0, 0, 2), [1, 1, 1.2, 1, 1, 1.2, 1, 1, 1, 1], 4, 3.55,
			{"bal": [2, 7], "entry": 0.48, "stack": [0.21, 0.76]}],
		[Vector3i(1, 0, 8), [1, 1.35, 1, -0.9, 1.35, 1, 1, 1], 4, 3.45,
			{"bal": [1, 4], "broad": true, "stair": true, "plain": true, "stack": [0.36, 0.77]}],
		[Vector3i(2, 0, 5), [1, 1, 1.4, 1, 1, -0.82, 1, 1.4, 1, 1, 1], 4, 3.48,
			{"bal": [2, 6, 9], "broad": true, "stair": true, "plain": true, "stack": [0.18, 0.52, 0.84]}],
		[Vector3i(3, 0, 2), [1, 1, 1.15, 1, 1, 1.15, 1, 1], 4, 3.84,
			{"bal": [1, 5], "head": Head.LINTEL, "gate": 0.53, "worn": true, "stack": [0.24, 0.71]}],
	],
	"stalowa_south_west": [
		[Vector3i(0, 0, 7), [1, 1, 1, 1.2, 1, 1, -0.68, 1, 1, 1, 1.2, 1, 1, 1, 1], 4, 3.84,
			{"bal": [3, 10], "gate": 0.46, "head": Head.LINTEL, "worn": true, "stack": [0.15, 0.34, 0.65, 0.86]}],
	],
	"stalowa_south_east": [
		[Vector3i(0, 0, 4), [1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, 1, 1], 4, 3.96,
			{"bal": [2, 6, 10], "gate": 0.51, "lean": true, "worn": true, "stack": [0.16, 0.45, 0.70, 0.88]}],
		[Vector3i(1, 0, 11), [1, 1, 1.2, 1, 1, 1, 1, 1], 4, 3.85,
			{"bal": [2, 5], "gate": 0.62, "shop": [Vector2(0.23, 1.27)], "worn": true, "stack": [0.28, 0.77]}],
		[Vector3i(1, 2, 0), [1, 1], 4, 3.68, {"worn": true, "lean": true, "entry": 0.58}],
		[Vector3i(1, 2, 1), [1.3, 1, 1, 1], 4, 3.68,
			{"bal": [1], "worn": true, "lean": true, "stack": [0.27, 0.75]}],
		[Vector3i(2, 0, 19), [1, 1.25, 1, 1, 1.25, 1, 1, 1], 4, 3.75,
			{"bal": [1, 4], "broad": true, "plain": true, "shop": [Vector2(0.24, 1.9), Vector2(0.65, 1.66)],
			 "word": "KAWA", "lit_sign": true, "stack": [0.22, 0.81]}],
		[Vector3i(3, 0, 7), [1, 1, 1, 1.25, 1, 1, 1, 1, 1], 4, 4.03,
			{"bal": [1, 4, 7], "head": Head.HOOD, "gate": 0.82, "worn": true, "stack": [0.18, 0.47, 0.74]}],
	],
	"listopada_east": [
		[Vector3i(0, 0, 10), [1.35, 1, 1, 1.35, 1, -0.72, 1, 1.35, 1, 1, 1.25], 4, 3.57,
			{"bal": [0, 3, 6, 9], "broad": true, "plain": true, "stair": true, "stack": [0.20, 0.74]}],
		[Vector3i(0, 1, 2), [1, 0.86, 1], 4, 3.45, {"plain": true}],
		[Vector3i(0, 1, 3), [1, 1.35, 1, 1, 1.35, 1, 1.12, 1], 4, 3.45,
			{"bal": [1, 6], "plain": true, "shop": [Vector2(0.29, 1.55)], "stack": [0.29, 0.72]}],
		[Vector3i(1, 0, 0), [1, 1.35, 1, -0.8, 1, 1.35, 1], 4, 3.42,
			{"bal": [1, 4], "broad": true, "plain": true, "stair": true, "stack": [0.25, 0.73]}],
		[Vector3i(2, 0, 8), [1.35, 1, 1, -0.8, 1.35, 1, 1], 4, 3.45,
			{"bal": [0, 3], "broad": true, "plain": true, "stair": true, "stack": [0.26, 0.62]}],
	],
	"konopacka_west": [
		[Vector3i(0, 0, 3), [1, 1, 1, 1], 4, 3.62, {"worn": true, "stack": [0.34]}],
		[Vector3i(1, 0, 7), [1.1, 1, 1, 1.1], 6, 3.51,
			{"plain": true, "mullion": true, "bal": [0], "lobby": 0.49, "stack": [0.29]}],
		[Vector3i(1, 0, 5), [1, 1.5, 1, 1], 6, 3.51,
			{"plain": true, "mullion": true, "bal": [2], "shop": [Vector2(0.68, 1.27)]}],
		[Vector3i(2, 0, 7), [1, 1.15, 1, 1, 1, 1.15], 4, 3.82,
			{"bal": [1, 4], "head": Head.LINTEL, "shop": [Vector2(0.32, 1.46)], "brick_base": true,
			 "stack": [0.23, 0.71]}],
		[Vector3i(2, 0, 9), [1, 1, 1.2, 1], 4, 3.82,
			{"bal": [1], "head": Head.LINTEL, "brick_base": true}],
		[Vector3i(2, 1, 5), [-0.8, 1, 1, 1, 1], 4, 3.82,
			{"bal": [2], "head": Head.LINTEL, "worn": true, "stair": true, "stack": [0.29, 0.72]}],
	],
	"konopacka_east": [
		[Vector3i(0, 0, 0), [1, 1, 1, 1.25, 1, 1, 1], 3, 4.18,
			{"bal": [1, 5], "head": Head.LINTEL, "lobby": 0.52, "stack": [0.23, 0.72], "depth": 6.8}],
		[Vector3i(1, 0, 1), [1, 1, 1, -0.72, 1, 1.2, 1, 1], 3, 4.08,
			{"bal": [1, 4], "head": Head.LINTEL, "stair": true, "stack": [0.22, 0.69], "depth": 7.0}],
		[Vector3i(1, 0, 2), [1, 1, 1, 1.2], 3, 4.08, {"bal": [2], "entry": 0.55}],
		[Vector3i(1, 1, 4), [1, 1], 3, 4.08, {"head": Head.LINTEL}],
	],
}

## Court and service elevations. These rear windows can use even spacing.
const N18_REARS := {
	"stalowa_north": [
		[Vector3i(0, 0, 0), 4, 4], [Vector3i(0, 0, 8), 3, 4], [Vector3i(1, 0, 2), 2, 4],
		[Vector3i(1, 0, 4), 2, 4], [Vector3i(2, 0, 0), 7, 5], [Vector3i(3, 0, 0), 6, 4], [Vector3i(3, 2, 7), 2, 4],
	],
	"stalowa_south_west": [
		[Vector3i(0, 0, 3), 3, 4],
		[Vector3i(0, 1, 2), 3, 4, 0.56], [Vector3i(0, 2, 2), 3, 4, 0.68],
		[Vector3i(0, 1, 3), 1, 4], [Vector3i(0, 2, 1), 1, 4], [Vector3i(1, 0, 10), 5, 4],
	],
	"stalowa_south_east": [
		[Vector3i(0, 0, 0), 3, 4], [Vector3i(0, 1, 0), 3, 4], [Vector3i(0, 3, 1), 2, 4],
		[Vector3i(1, 0, 12), 3, 4], [Vector3i(1, 1, 2), 2, 4, 0.61], [Vector3i(1, 2, 4), 0, 4, 0.91],
		[Vector3i(2, 0, 11), 3, 4], [Vector3i(2, 0, 15), 2, 4], [Vector3i(3, 1, 4), 2, 4], [Vector3i(3, 2, 2), 1, 4],
	],
	"listopada_east": [
		[Vector3i(0, 0, 4), 3, 4], [Vector3i(0, 1, 5), 1, 4], [Vector3i(0, 1, 10), 2, 4],
		[Vector3i(1, 0, 4), 2, 4], [Vector3i(1, 0, 6), 2, 4], [Vector3i(2, 0, 3), 3, 4], [Vector3i(2, 0, 5), 2, 4],
	],
	"konopacka_west": [
		[Vector3i(0, 0, 0), 2, 4, 0.42], [Vector3i(1, 0, 0), 1, 5],
		[Vector3i(2, 0, 5), 3, 4], [Vector3i(2, 1, 0), 3, 4], [Vector3i(2, 1, 6), 3, 4],
	],
	"konopacka_east": [
		[Vector3i(0, 0, 2), 5, 4], [Vector3i(0, 2, 6), 2, 4],
		[Vector3i(1, 0, 3), 5, 4], [Vector3i(1, 1, 0), 4, 4],
	],
}

## Accent and window-frame colours from the daylight survey. The plaster
## colours stay per volume in N18_FRONTAGES, including the later infill.
const N18_TRIM := {
	"stalowa_north": [Color("#6a5142"), Color("#fcf7e9")],
	"stalowa_south_west": [Color("#625b4b"), Color("#faf4e5")],
	"stalowa_south_east": [Color("#624b40"), Color("#fff5df")],
	"listopada_east": [Color("#695648"), Color("#fcf5e2")],
	"konopacka_west": [Color("#714c44"), Color("#f2e9d7")],
	"konopacka_east": [Color("#805345"), Color("#f7f1de")],
}
const N18_GLASS := Color("#58646b")
const N18_YARD_GLASS := Color("#58605e")
const N18_LOBBY := Color("#aa8057")
const N18_STAIR := Color("#978570")
const N18_BRICK := Color("#977360")


func _n18_facades(key: String, plots: Array, zone: Array) -> void:
	var palette: Array = N18_TRIM[key]
	for row: Array in N18_STREETS[key]:
		var edge: Vector3i = row[0]
		var volume: Array = plots[edge.x][1][edge.y]
		_g = _ground_under(zone[edge.x])
		var width := _n18_face(volume, edge.z)
		var look: Dictionary = row[4]
		_n18_street(width, volume[0], row[1], row[2], row[3], volume[4], palette, look)
		var depth: float = look.get("depth", 4.05)
		for at: float in look.get("stack", []):
			kit_chimney(width * at, -depth, _g + float(volume[0]) - 0.10,
				float(volume[1]) + 0.92, N18_BRICK.darkened(0.22), 0.73)
	for row: Array in N18_REARS[key]:
		var edge: Vector3i = row[0]
		var volume: Array = plots[edge.x][1][edge.y]
		_g = _ground_under(zone[edge.x])
		var width := _n18_face(volume, edge.z)
		var height: float = volume[0]
		if row.size() == 4:
			_n18_plaster(width, 0.35, height - 0.63, row[3], volume[4])
		var count: int = row[1]
		if count == 0:
			continue  # the exposed Mała party wall is blind
		var step := (height - 0.85) / float(row[2])
		var sills: Array[float] = []
		for floor_index in int(row[2]):
			sills.append(_g + 1.04 + step * float(floor_index))
		var cols := _spread(0.32, width - 0.32, count)
		kit_panes(cols, sills, minf(1.04, width / float(count) * 0.47), minf(1.64, step * 0.51),
			N18_YARD_GLASS.lerp(volume[4], 0.1))


func _n18_face(volume: Array, edge: int) -> float:
	var ring := _pts(volume[6])
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_face(0.034)
	kit_flat(6.0) # Profile: flats_warm
	kit_night("flats_warm", volume[0])
	return width


func _n18_street(width: float, eave: float, rhythm: Array, floors: int, base: float,
		wall: Color, palette: Array, look: Dictionary) -> void:
	var accent: Color = palette[0]
	var frame: Color = palette[1]
	var plaster := wall.lerp(accent, 0.23)
	var ground_wall_bottom := _g - 0.33
	if look.get("brick_base", false):
		var brick_top := _g + 2.12
		_kquad(0.09, width - 0.09, ground_wall_bottom, brick_top, _face, plaster.lerp(N18_BRICK, 0.77))
		ground_wall_bottom = brick_top
	_kquad(0.09, width - 0.09, ground_wall_bottom, _g + base - 0.16, _face, plaster)
	kit_ledge(0.11, width - 0.11, _g + 0.04, 0.42, plaster.darkened(0.27), 0.09)
	kit_shade(0.14, width - 0.14, _g + eave - 0.12, 0.24, wall)
	if not look.get("plain", false):
		kit_ledge(0.14, width - 0.14, _g + eave - 0.12, 0.12, wall.lightened(0.11), 0.15)
	if look.get("worn", false):
		_n18_plaster(width, base + 0.28, eave - 0.55, 0.25, wall)
	var inset := minf(0.43, width * 0.045)
	var centres := kit_rhythm(inset, width - inset, rhythm)
	var total := 0.0
	for weight: float in rhythm:
		total += absf(weight)
	var cursor := inset
	var bays: Array[float] = []
	var stair := -1.0
	for weight: float in rhythm:
		var span := (width - 2.0 * inset) * absf(weight) / total
		if weight > 0.0:
			bays.append(span)
		elif look.get("stair", false):
			stair = cursor + span * 0.5
		cursor += span
	_n18_upper(centres, bays, floors, eave, base, wall, frame, accent, look)
	if stair > 0.0:
		var step := (eave - base - 0.35) / float(floors)
		for floor_index in floors:
			var sill := _g + base + step * float(floor_index) + 0.92
			kit_stair_strip(stair, sill, sill + 1.16, 0.27, frame, N18_STAIR)
	_n18_ground(width, base, centres, bays, stair, wall, frame, accent, look)


func _n18_upper(centres: Array[float], widths: Array[float], floors: int, eave: float, base: float,
		wall: Color, frame: Color, accent: Color, look: Dictionary) -> void:
	var plain: bool = look.get("plain", false)
	var broad: bool = look.get("broad", false)
	var rails: Array = look.get("bal", [])
	var head: int = look.get("head", Head.NONE)
	var step := (eave - base - 0.36) / float(floors)
	var stone := wall.darkened(0.15)
	var sill := not plain and not bool(look.get("lean", false))
	for row in floors:
		for i in centres.size():
			var u := centres[i]
			var span := widths[i]
			var balcony := i in rails and (broad or row < 3)
			var floor_y := _g + base + float(row) * step
			var y := floor_y + (0.22 if balcony else 0.76)
			var hw := minf(0.80 if plain else 0.68, span * 0.27)
			var h := minf(1.95, step - 0.95) + (0.18 if row == 0 else 0.0)
			h += 0.22 if balcony else 0.0
			h -= 0.14 if row == floors - 1 else 0.0
			if row == 0 and head != Head.NONE and span >= 1.70 and not balcony:
				kit_tenement_window(u, y, h - 0.1, hw, frame, stone, head, N18_GLASS, Bars.MULLION)
			else:
				var bars := Bars.MULLION if not plain or span > 3.7 or look.get("mullion", false) else Bars.NONE
				kit_casement(u, y, h, hw, frame, N18_GLASS, bars, sill and not balcony)
			if not balcony:
				continue
			var half := minf(span * (0.66 if broad else 0.40), minf(u - 0.18, _front_w - u - 0.18))
			var rail := accent.darkened(0.45)
			var slab := wall.darkened(0.24)
			if broad:
				kit_balcony_run(u - half, u + half, floor_y + 0.14, Rail.SCREEN,
					rail, slab, 0.85, wall if row > 0 else Color.TRANSPARENT)
			else:
				# Keep the tenement rail open with flat ironwork over the shallow stone slab.
				var front := _face + 0.67
				var top := floor_y + 1.08
				var bottom := floor_y + 0.14
				kit_ledge(u - half, u + half, floor_y - 0.04, 0.18, slab, 0.67)
				_kquad(u - half, u + half, top - 0.08, top, front, rail)
				for side: float in [-1.0, 1.0]:
					var picket := u + side * half * 0.49
					_kquad(picket - 0.045, picket + 0.045, bottom, top - 0.08, front, rail)
					var edge := u + side * half
					_wall(_w(edge, _face + 0.02), _w(edge, front), top - 0.08, top, _a * side, rail)
			if row == 0 or not broad:
				kit_shade(u - half, u + half, floor_y - 0.04, 0.06 if row == 0 else 0.16, wall)


func _n18_ground(width: float, base: float, centres: Array[float], bays: Array[float], stair: float,
		wall: Color, frame: Color, accent: Color, look: Dictionary) -> void:
	var used: Array[Vector2] = []
	var gate := width * float(look.get("gate", 0.0))
	if gate > 0.0:
		var hw := minf(width * 0.11, 1.24)
		var spring := minf(base - hw - 0.38, 2.54)
		kit_gateway(gate, _g + 0.03, spring, hw, wall.darkened(0.22))
		kit_crown_band(_g + spring - 0.08, _g + spring + 0.22,
			N18_LOBBY, gate - hw * 0.57, gate + hw * 0.57)
		used.append(Vector2(gate, hw + 0.31))
	var entry := width * float(look.get("lobby", look.get("entry", 0.0)))
	if entry <= 0.0:
		entry = stair
	if entry > 0.0:
		var hw := minf(minf(entry, width - entry) - 0.16, 0.73)
		_kquad(entry - hw - 0.10, entry + hw + 0.10, _g + 0.07, _g + 2.52, _face + 0.061, accent.darkened(0.19))
		kit_lobby(entry - hw + 0.08, entry + hw - 0.08, 2.33, N18_LOBBY)
		used.append(Vector2(entry, hw + 0.16))
	var shops: Array = look.get("shop", [])
	for i in shops.size():
		var shop: Vector2 = shops[i]
		var u := shop.x * width
		var half := minf(shop.y, minf(u, width - u) - 0.32)
		for door: Vector2 in used:
			half = minf(half, absf(door.x - u) - door.y - 0.23)
		if half < 0.51:
			continue
		var head := _g + base - 0.91
		kit_shopfront(u, _g + 0.15, head, half, accent.darkened(0.16), N18_GLASS, accent)
		kit_shade(u - half, u + half, head + 0.795, 0.07, wall)
		used.append(Vector2(u, half + 0.13))
		var word: String = look.get("word", "")
		if i == 0 and not word.is_empty():
			var lit: bool = look.get("lit_sign", false)
			var pixel := minf(0.075, 1.64 * half / float(PixelFont.width(word)))
			var left := u - float(PixelFont.width(word)) * pixel * 0.5
			if lit:
				kit_crown_band(head + 0.08, head + 0.108, Color("#bd985d"), u - half * 0.78, u + half * 0.78, true)
			PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
				var at := left + float(x) * pixel
				var top := head + 0.65 - float(row - PixelFont.BODY) * pixel
				_kquad(at, at + pixel, top - pixel, top, _face + 0.16, Color("#ecd6aa"), M_LAMP if lit else M_STONE)
			)
	for i in centres.size():
		var u := centres[i]
		var half := minf(0.64, bays[i] * 0.24)
		var clear := true
		for opening: Vector2 in used:
			if absf(opening.x - u) < opening.y + half + 0.18:
				clear = false
				break
		if clear:
			kit_casement(u, _g + 1.05, minf(1.47, base - 1.56), half, frame.darkened(0.15),
				N18_GLASS, Bars.MULLION, false)


## Areas of stripped render leave brick showing through. Keep the fields large
## enough to read from the driving camera, with a few colour changes on the seams.
func _n18_plaster(width: float, bottom: float, top: float, amount: float, wall: Color) -> void:
	var v := _face + 0.008
	var left := maxf(0.15, width * (0.37 - amount * 0.35))
	var right := minf(width - 0.15, left + width * (0.19 + amount * 0.62))
	var y0 := _g + bottom
	var y1 := _g + lerpf(bottom, top, 0.19 + amount * 0.67)
	var brick := wall.lerp(N18_BRICK, 0.42 + amount * 0.54)
	_kquad(left, right, y0, y1, v, brick)
	_ktri(left, y1, right, y1, lerpf(left, right, 0.68), y1 + minf((top - bottom) * 0.08, 0.8), v, brick)
	if amount > 0.4:
		_kquad(left + 0.15, lerpf(left, right, 0.62), y0 + 0.35, y0 + 0.55, v + 0.021, brick.darkened(0.15))
		_kquad(lerpf(left, right, 0.28), right - 0.14, y1 - 0.44, y1 - 0.24, v + 0.021, brick.lightened(0.12))


# --- Ratuszowa south and Targowa west (N19) -------------------------------------

const RATUSZOWA_TARGOWA_OUTLINES := {
	"ratuszowa_10": [Vector2(445.74, -2542.85)],
	"ratuszowa_12_14": [Vector2(508.62, -2557.67), Vector2(510.15, -2580.27), Vector2(529.19, -2590.61)],
	"targowa_west_83": [Vector2(577.14, -2511.21)],
	"targowa_west_81": [Vector2(617.40, -2416.74), Vector2(615.20, -2435.18),
		Vector2(620.52, -2447.03), Vector2(602.20, -2433.45), Vector2(611.30, -2440.20)],
}
const RATUSZOWA_10_WALL := Color("#c7b8a2")
const RATUSZOWA_10_STAIR := Color("#a27365")
const RATUSZOWA_12_STONE := Color("#c9c1ad")
const RATUSZOWA_14_WALL := Color("#ba9c75")
const TARGOWA_83_WALL := Color("#c5b9a8")
const TARGOWA_83_STAIR := Color("#956d62")
const TARGOWA_81_WALL := Color("#dfddd1")
const N19_GLASS := Color("#607583")
const N19_ENTRY := Color("#977355")
const TARGOWA_83_STAIRS := [
	[Vector2(547.7, -2563.7), Vector2(549.9, -2561.0)],
	[Vector2(557.0, -2550.2), Vector2(558.8, -2547.1)],
	[Vector2(565.8, -2536.3), Vector2(567.4, -2533.4)],
	[Vector2(574.6, -2522.5), Vector2(576.2, -2519.6)],
	[Vector2(583.5, -2507.9), Vector2(584.9, -2504.8)],
	[Vector2(589.4, -2492.4), Vector2(591.1, -2489.5)],
	[Vector2(597.6, -2479.0), Vector2(599.5, -2476.1)],
	[Vector2(606.3, -2465.1), Vector2(608.2, -2462.4)],
]
const TARGOWA_83_RHYTHMS := [
	[1.5, 0.75, 1.35],
	[1.6, 0.75, 1.6, 0.75, 1.45],
	[1.6, 0.75, 1.55, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.6, 0.75, 1.6, 0.75, 1.5],
	[1.4, 0.8, 1.25, 0.8],
]


## The original rings own LoD2 and OSM suppression on both city paths.
func _find_ratuszowa_targowa_west() -> void:
	for key: String in RATUSZOWA_TARGOWA_OUTLINES:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in RATUSZOWA_TARGOWA_OUTLINES[key]:
			var ring := _outline_at(at)
			if ring.size() < 3 or ring in outlines:
				break
			outlines.append(ring)
		if outlines.size() == RATUSZOWA_TARGOWA_OUTLINES[key].size():
			_add_site(key, outlines)
			sites[-1]["quiet"] = true


func _build_ratuszowa_targowa_west(site: Dictionary) -> void:
	var outlines: Array = site["zone"]
	_g = _ground_under(outlines[0])
	_mode = M_STONE
	match site["key"]:
		"ratuszowa_10":
			_ratuszowa_10_massing()
		"ratuszowa_12_14":
			_ratuszowa_12_14_massing(outlines)
		"targowa_west_83":
			_targowa_west_83_massing()
		"targowa_west_81":
			_targowa_west_81_massing(outlines)


func _ratuszowa_10_massing() -> void:
	kit_front(Vector2(417.8, -2524.1), Vector2(471.5, -2564.2))
	_b = -_b  # Positive v points out towards Ratuszowa.
	var roof := Color("#53555c")
	var body := _lpoly([[0, 0], [4.8, 0], [5.2, -0.79], [61.8, -0.79],
		[62.1, 0], [67.0, 0], [66.54, -9.50], [0.46, -9.58]])
	_prism(body, _g - 1.25, _g + 10.8, RATUSZOWA_10_WALL, roof)
	var coping := RATUSZOWA_10_WALL.lightened(0.22)
	_parapet(body, _g + 10.8, 0.48, coping)
	_strip(_ring_out(body, -0.32), body, _g + 11.28, coping)
	_collide(body)
	var stairs: Array[PackedVector2Array] = []
	for u: float in [6.9, 20.2, 33.7, 47.1, 60.1]:
		var stair := _lrect(Rect2(u - 1.54, -1.05, 3.08, 2.08))
		_prism(stair, _g - 1.25, _g + 10.1, RATUSZOWA_10_STAIR, roof.lightened(0.08))
		_collide(stair)
		stairs.append(stair)
		_lbox(u + 1.8, -4.8, 1.05, 0.52, _g + 10.8, _g + 11.62, roof.lightened(0.31))
		kit_chimney(u + 3.25, -5.28, _g + 10.8, 0.64, Color("#858079"), 0.65)
	_ratuszowa_10_fronts(body, stairs)


func _ratuszowa_12_14_massing(outlines: Array) -> void:
	kit_front(Vector2(496.4, -2561.0), Vector2(509.6, -2570.2))
	_b = -_b
	var roof := Color("#575658")
	var tower := _simplify(outlines[0], 0.36)
	var cornice := _ring_out(tower, 0.42)
	var deck := _ring_out(cornice, -0.48)
	_prism(tower, _g - 1.2, _g + 24.80, RATUSZOWA_12_STONE, Color.TRANSPARENT)
	_prism(cornice, _g + 24.80, _g + 25.55, Color("#756953"), Color.TRANSPARENT)
	_cap(deck, _g + 25.55, roof)
	_strip(deck, cornice, _g + 25.55, RATUSZOWA_12_STONE.lightened(0.18))
	_soffit(cornice, _g + 24.80, Color("#756953"))
	_lbox(8.1, -8.4, 5.65, 5.78, _g + 25.55, _g + 28.1, RATUSZOWA_12_STONE, M_STONE, roof)
	_lbox(10.1, -8.9, 0.78, 0.69, _g + 28.1, _g + 28.8, RATUSZOWA_12_STONE.darkened(0.23))
	_collide(tower)

	var porch := _lrect(Rect2(0.62, -18.8, 14.6, 5.9))
	_prism(porch, _g - 1.2, _g + 3.8, RATUSZOWA_12_STONE.darkened(0.16), roof)
	_collide(porch)
	_ratuszowa_12_fronts(tower, porch)

	var pavilion_rings := Geometry2D.merge_polygons(outlines[1], outlines[2])
	_g = _ground_under(outlines[1])
	for raw: PackedVector2Array in pavilion_rings:
		var pavilion := _simplify(raw, 0.22)
		_prism(pavilion, _g - 1.2, _g + 4.7, RATUSZOWA_14_WALL, Color("#4d4b4a"))
		_collide(pavilion)
		_ratuszowa_14_fronts(pavilion)


func _targowa_west_83_massing() -> void:
	kit_front(Vector2(543.3, -2569.0), Vector2(611.3, -2456.2))
	var roof := Color("#565961")
	# The OSM street edge has two shallow changes of bearing and eight stair tabs.
	# Separate the tabs so their solid tops sit below the continuous roof rim.
	var body := PackedVector2Array([
		Vector2(543.3, -2569.0), Vector2(546.8, -2565.4),
		Vector2(558.8, -2547.1), Vector2(576.2, -2519.6),
		Vector2(581.2, -2512.0), Vector2(585.5, -2503.2),
		Vector2(589.4, -2492.4), Vector2(600.5, -2474.6), Vector2(611.3, -2456.2),
		Vector2(604.9, -2452.1), Vector2(592.1, -2471.2), Vector2(583.1, -2486.7),
		Vector2(580.0, -2494.2), Vector2(576.3, -2504.0), Vector2(566.8, -2518.9),
		Vector2(552.5, -2539.7), Vector2(537.0, -2565.0),
	])
	var passage := _lrect(Rect2(49.8, -22.0, 5.4, 44.0))
	for base: PackedVector2Array in Geometry2D.clip_polygons(body, passage):
		_prism(base, _g - 1.2, _g + 2.65, TARGOWA_83_WALL, Color.TRANSPARENT)
		_collide(base)
	for opening: PackedVector2Array in Geometry2D.intersect_polygons(body, passage):
		_soffit(opening, _g + 2.65, TARGOWA_83_WALL.darkened(0.20))
	_prism(body, _g + 2.65, _g + 14.2, TARGOWA_83_WALL, roof)
	var coping := TARGOWA_83_WALL.lightened(0.18)
	_parapet(body, _g + 14.2, 0.50, coping)
	_strip(_ring_out(body, -0.34), body, _g + 14.7, coping)
	var pier := _lrect(Rect2(52.12, 0.05, 0.45, 0.45))
	_prism(pier, _g - 1.2, _g + 2.65, TARGOWA_83_STAIR, Color.TRANSPARENT)
	_collide(pier)
	for p: Vector2 in [Vector2(543.7, -2561.0), Vector2(551.4, -2549.7), Vector2(559.3, -2537.1),
			Vector2(567.7, -2524.1), Vector2(576.2, -2512.0), Vector2(583.7, -2496.4),
			Vector2(589.8, -2483.7), Vector2(598.0, -2470.0), Vector2(604.6, -2459.0)]:
		var at := _local(p)
		_lbox(at.x, at.y, 0.96, 0.55, _g + 14.2, _g + 14.92, roof.lightened(0.27))

	_targowa_83_street(body)
	_targowa_83_court(body)
	for span: Array in TARGOWA_83_STAIRS:
		var a: Vector2 = span[0]
		var b: Vector2 = span[1]
		var width := kit_front_out(a, b, Vector2(0.85, -0.52))
		var stair := _lrect(Rect2(0, -0.45, width, 2.16))
		_prism(stair, _g - 1.2, _g + 13.35, TARGOWA_83_STAIR, roof.lightened(0.08))
		_collide(stair)
		var edge := _edge_facing(stair, Vector2(0.52, 0.85), 1.8)
		var p := stair[edge]
		var q := stair[(edge + 1) % stair.size()]
		var run := kit_front_out(p, q, _out(stair, p, q))
		kit_night("flats_warm", 14.2)
		kit_flat(6.0)
		var frame := Color("#edece5")
		kit_door(run * 0.5, _g + 0.06, 1.95, 0.46, TARGOWA_83_STAIR, Color("#5a4d41"))
		kit_crown_band(_g + 2.32, _g + 2.75, N19_ENTRY, run * 0.5 - 0.40, run * 0.5 + 0.40)
		kit_stair_strip(run * 0.5, _g + 2.75, _g + 12.93, 0.40, frame, N19_GLASS, 1.27)


func _targowa_west_81_massing(outlines: Array) -> void:
	kit_front(Vector2(608.3, -2401.2), Vector2(640.8, -2425.2))
	var roof := Color("#585a62")
	var service_roof := Color("#48474b")
	var tower := _simplify(outlines[0], 0.18)
	_prism(tower, _g - 1.2, _g + 29.8, TARGOWA_81_WALL, roof)
	var coping := TARGOWA_81_WALL.darkened(0.11)
	_parapet(tower, _g + 29.8, 0.45, coping)
	_strip(_ring_out(tower, -0.29), tower, _g + 30.25, coping)
	_collide(tower)

	# The broad low room occupies the inland half of the top.
	_lbox(20.3, -10.5, 17.65, 4.15, _g + 29.8, _g + 32.0, TARGOWA_81_WALL.darkened(0.21), M_STONE, service_roof)
	_lbox(20.3, -4.2, 17.80, 1.70, _g + 29.8, _g + 30.58, roof, M_STONE, roof.lightened(0.12))

	var podium := _simplify(outlines[1], 0.18)
	var garage_head: PackedVector2Array = outlines[2]
	_prism(podium, _g - 1.2, _g + 4.1, TARGOWA_81_WALL.darkened(0.23), service_roof)
	_collide(podium)
	_prism(garage_head, _g - 1.2, _g + 5.7, TARGOWA_81_WALL.darkened(0.11), roof)
	_collide(garage_head)

	for i in [3, 4]:
		var cover: PackedVector2Array = outlines[i]
		var ground := _ground_under(cover)
		_prism(cover, ground - 0.8, ground + 0.32, TARGOWA_81_WALL.darkened(0.27), service_roof)
	_targowa_81_fronts(tower)


## The street groups stop at the projecting stairs. Glazing turns onto each stair's return.
func _ratuszowa_10_fronts(body: PackedVector2Array, stairs: Array[PackedVector2Array]) -> void:
	var frame := Color("#efede7")
	var rows := [_g + 1.25, _g + 4.41, _g + 7.53]
	kit_front(body[0], body[5])
	_b = -_b
	kit_night("flats_warm", 10.8)
	kit_flat(6.0)
	var groups := [
		[0.7, 4.65, 0.0, [1.15]],
		[8.65, 18.55, -0.79, [1.2, 0.8, 1.25, 0.8]],
		[21.95, 32.04, -0.79, [1.2, 0.8, 1.25, 0.8]],
		[35.46, 45.45, -0.79, [1.2, 0.8, 1.25, 0.8]],
		[48.87, 58.48, -0.79, [1.2, 0.8, 1.25, 0.8]],
		[62.12, 66.65, 0.0, [1.1, 0.8, 1.1]],
	]
	for group: Array in groups:
		var rhythm: Array = group[3]
		kit_face(group[2])
		var centres := kit_rhythm(group[0], group[1], rhythm)
		for i in centres.size():
			var hw := 0.69 if rhythm[i] > 1.0 else 0.44
			for y: float in rows:
				kit_casement(centres[i], y, 1.38, hw, frame, N19_GLASS, Bars.MULLION)
		kit_shade(group[0], group[1], _g + 10.68, 0.32, RATUSZOWA_10_WALL)
		kit_shade(group[0], group[1], _g + 0.69, 0.67, RATUSZOWA_10_STAIR.darkened(0.23))

	var rear := kit_front_out(body[6], body[7], _out(body, body[6], body[7]))
	kit_night("flats_warm", 10.8)
	kit_flat(6.0)
	kit_panes(_spread(1.1, rear - 1.1, 21), rows, 1.32, 1.29, N19_GLASS)
	kit_shade(0.10, rear - 0.10, _g + 10.68, 0.29, RATUSZOWA_10_WALL)

	var gable := kit_front_out(body[5], body[6], _out(body, body[5], body[6]))
	kit_night("flats_warm", 10.8)
	kit_flat(6.0)
	kit_casements(kit_rhythm(1.45, gable - 1.65, [1.0, 0.85]), rows, 1.29, 0.56,
			frame, N19_GLASS, Bars.MULLION)
	kit_shade(0.10, gable - 0.10, _g + 0.69, 0.67, RATUSZOWA_10_STAIR.darkened(0.23))

	for stair: PackedVector2Array in stairs:
		var edge := _edge_facing(stair, Vector2(0.8, -0.6), 1.7)
		var a := stair[edge]
		var b := stair[(edge + 1) % stair.size()]
		var width := kit_front_out(a, b, _out(stair, a, b))
		kit_night("flats_warm", 10.1)
		kit_flat(6.0)
		kit_door(width * 0.49, _g + 0.06, 1.95, 0.4, RATUSZOWA_10_STAIR, Color("#5c4940"))
		kit_crown_band(_g + 2.27, _g + 2.61, N19_ENTRY, width * 0.49 - 0.43, width * 0.49 + 0.43)
		kit_stair_strip(width * 0.49, _g + 2.63, _g + 9.74, 0.43, frame, N19_GLASS, 1.20)


func _ratuszowa_12_fronts(tower: PackedVector2Array, porch: PackedVector2Array) -> void:
	var frame := Color("#eeece3")
	var rows: Array[float] = []
	for floor in 7:
		rows.append(_g + 4.55 + floor * 2.92)
	var west := Vector2(-0.81, 0.59)
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var normal := _out(tower, a, b)
		var length := a.distance_to(b)
		if length < 7.0 and (length < 3.0 or normal.dot(west) < 0.96):
			continue
		var width := kit_front_out(a, b, normal)
		kit_night("flats_warm", 24.8)
		kit_flat(5.0)
		if normal.dot(Vector2(0.57, 0.82)) > 0.94:
			kit_panes(_spread(0.55, width * 0.66, 3), rows, 1.02, 1.48, N19_GLASS)
			kit_stair_strip(width * 0.85, _g + 4.88, _g + 22.6, 0.21, frame, N19_GLASS, 2.53)
			kit_crown_band(_g + 4.40, _g + 4.86, N19_ENTRY, width * 0.85 - 0.21, width * 0.85 + 0.21)
		else:
			var rhythm := [1, 1, 1, 1, 1]
			if normal.dot(west) > 0.96:
				rhythm = [1] if width < 5.0 else [0.8, 1.0, 1.0, 0.8]
			elif normal.dot(Vector2(0.81, -0.59)) > 0.96:
				rhythm = [-0.45, 1, 1, 1, 1, 1, -0.45]
			kit_casements(kit_rhythm(0.33, width - 0.33, rhythm), rows, 1.66, 0.47,
					frame, N19_GLASS, Bars.MULLION)
		kit_shade(0.10, width - 0.10, _g + 24.77, 0.55, RATUSZOWA_12_STONE)

	var edge := _edge_facing(porch, Vector2(0.57, 0.82), 8.0)
	var a := porch[edge]
	var b := porch[(edge + 1) % porch.size()]
	var width := kit_front_out(a, b, _out(porch, a, b))
	kit_shade(0.12, width - 0.12, _g + 3.68, 0.26, RATUSZOWA_12_STONE)
	var entrance := width * 0.48
	_kquad(entrance - 1.41, entrance + 1.41, _g + 0.05, _g + 2.69, 0.03, frame)
	kit_lobby(entrance - 1.31, entrance + 1.31, 2.61, N19_ENTRY)
	_kquad(entrance - 0.04, entrance + 0.04, _g + 0.12, _g + 2.61, 0.15, frame)
	for u: float in [width * 0.19, width * 0.78]:
		kit_door(u, _g + 0.05, 2.13, 0.48, RATUSZOWA_12_STONE, Color("#6e4e3d"))


func _ratuszowa_14_fronts(pavilion: PackedVector2Array) -> void:
	var street := _edge_facing(pavilion, Vector2(-0.58, -0.82), 24.0)
	var a := pavilion[street]
	var b := pavilion[(street + 1) % pavilion.size()]
	var width := kit_front_out(a, b, _out(pavilion, a, b))
	kit_night("industrial", 4.7)
	var rhythm := [-0.7, 1.15, 1, 1, 1, 1.15, 1, 1.15, 1, 0.85]
	var cols := kit_rhythm(0.75, width - 0.75, rhythm)
	var trim := Color("#9b9180")
	var fascia := Color("#77695b")
	for i in cols.size():
		var u := cols[i]
		if i in [1, 3, 6]:
			kit_shade(u - 1.12, u + 1.12, _g + 2.98, 1.35, trim)
		else:
			kit_shopfront(u, _g + 0.85, _g + 2.98, 1.13, trim, Color("#595a54"), fascia)
	kit_shade(0.19, width - 0.19, _g + 4.59, 0.33, RATUSZOWA_14_WALL)
	kit_shade(0.19, width - 0.19, _g + 0.53, 0.51, fascia)

	var end := _edge_facing(pavilion, Vector2(0.81, -0.59), 4.5)
	if end < 0:
		return
	a = pavilion[end]
	b = pavilion[(end + 1) % pavilion.size()]
	width = kit_front_out(a, b, _out(pavilion, a, b))
	var end_bays := kit_rhythm(0.43, width - 0.43, [1, 0.75, -1])
	kit_door(end_bays[0], _g + 0.06, 2.25, 0.48, trim, fascia)
	kit_shade(end_bays[1] - 0.47, end_bays[1] + 0.47, _g + 2.87, 1.17, trim)


## Count the groups between the shafts along the street, then put each bay on the exact wall plane.
func _targowa_83_street(body: PackedVector2Array) -> void:
	var origin := body[0]
	var along := (body[8] - origin).normalized()
	var frame := Color("#edece5")
	var placed: Array[Vector2] = []
	for group in TARGOWA_83_RHYTHMS.size():
		var left: Vector2 = origin if group == 0 else TARGOWA_83_STAIRS[group - 1][1]
		var right: Vector2 = body[8] if group == TARGOWA_83_STAIRS.size() else TARGOWA_83_STAIRS[group][0]
		var rhythm: Array = TARGOWA_83_RHYTHMS[group]
		var centres := kit_rhythm((left - origin).dot(along) + 0.28, (right - origin).dot(along) - 0.28, rhythm)
		for i in centres.size():
			placed.append(Vector2(centres[i], 0.45 if rhythm[i] < 1.0 else 1.18))

	for edge in 8:
		var a := body[edge]
		var b := body[edge + 1]
		var from := (a - origin).dot(along)
		var to := (b - origin).dot(along)
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("flats_warm", 14.2)
		kit_flat(6.0)
		kit_shade(0.04, width - 0.04, _g + 14.06, 0.41, TARGOWA_83_WALL)
		if to < 49.8 or from > 55.2:
			kit_shade(0.05, width - 0.05, _g + 0.64, 0.61, TARGOWA_83_STAIR.darkened(0.30))
		var bays: Array[Vector2] = []
		for bay: Vector2 in placed:
			if bay.x >= from and bay.x < to:
				bays.append(bay)
		# At a kink, give each window its own strip of wall before fitting its frame.
		for i in bays.size():
			var bay := bays[i]
			var left := from if i == 0 else (bays[i - 1].x + bay.x) * 0.5
			var right := to if i + 1 == bays.size() else (bays[i + 1].x + bay.x) * 0.5
			var wall_scale := width / (to - from)
			var hw := minf(bay.y, (right - left) * wall_scale * 0.5 - 0.12)
			var inset := (hw + 0.12) / wall_scale
			var position := clampf(bay.x, left + inset, right - inset)
			var u := _local(a.lerp(b, (position - from) / (to - from))).x
			var bars := Bars.MULLION if bay.y < 0.5 else Bars.THIRDS
			for floor in 4:
				if floor == 0 and position + hw > 49.70 and position - hw < 55.30:
					continue
				kit_casement(u, _g + 1.06 + floor * 3.25, 1.50, hw, frame, N19_GLASS, bars, false)


func _targowa_83_court(body: PackedVector2Array) -> void:
	var along := (body[8] - body[0]).normalized()
	var rows := [_g + 1.11, _g + 4.36, _g + 7.61, _g + 10.86]
	for i in range(8, body.size()):
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("flats_warm", 14.2)
		kit_flat(6.0)
		if i == 8 or i == body.size() - 1:
			kit_casements(kit_rhythm(0.8, width - 0.8, [1, 0.75, 1]), rows, 1.43, 0.47,
					Color("#edece5"), N19_GLASS, Bars.MULLION, false)
			continue
		for u: float in _spread(0.52, width - 0.52, maxi(1, roundi(width / 3.42))):
			var station := (_w(u, 0.0) - body[0]).dot(along)
			var sills := rows.slice(1) if station > 48.95 and station < 56.05 else rows
			kit_panes([u], sills, minf(1.50, width * 0.39), 1.43, N19_GLASS)


func _targowa_81_fronts(tower: PackedVector2Array) -> void:
	var pale := Color("#f9f7f0")
	var rail := Color("#807569")
	var rows: Array[float] = []
	for floor in 8:
		rows.append(_g + 4.85 + floor * 3.1)
	for i in tower.size():
		var a := tower[i]
		var b := tower[(i + 1) % tower.size()]
		var normal := _out(tower, a, b)
		var width := kit_front_out(a, b, normal)
		kit_night("panel_estate", 29.8)
		kit_flat(6.0)
		kit_shade(0.10, width - 0.10, _g + 29.71, 0.31, TARGOWA_81_WALL)
		if normal.dot(Vector2(0.59, 0.80)) > 0.96:
			_targowa_81_square(width, rows, pale, rail)
		elif normal.dot(Vector2(0.81, -0.59)) > 0.96:
			var stair := width * 0.47
			kit_stair_strip(stair, _g + 4.45, _g + 29.05, 0.32, pale, N19_GLASS, 3.07)
			kit_crown_band(_g + 3.91, _g + 4.43, Color("#657681"), stair - 0.31, stair + 0.31)
			kit_casements(kit_rhythm(0.55, width - 0.55, [1, 0.75, -1.5, 0.75, 1]),
					[_g + 0.88, _g + 3.92], 1.04, 0.54, pale, N19_GLASS, Bars.MULLION, false)
		elif normal.dot(Vector2(-0.81, 0.59)) > 0.96:
			var bays := kit_rhythm(0.35, width - 0.35, [-0.8, 1.4, 0.85, 1.4, -0.75])
			for y: float in rows:
				kit_casement(bays[0], y, 1.43, 0.86, pale, N19_GLASS, Bars.THIRDS)
				kit_loggia(bays[1], y - 0.73, 2.31, 0.78, Rail.SCREEN, rail, TARGOWA_81_WALL, N19_GLASS)
				kit_casement(bays[2], y, 1.43, 0.86, pale, N19_GLASS, Bars.THIRDS)
			kit_night("retail_podium", 3.2)
			var door := width * 0.40
			_targowa_81_shop(door, 2.55, 2.15, Color("#6a6357"), Color("#846e55"), Color("#584840"))
			_targowa_81_bistro_sign(door)
		else:
			kit_panes(_spread(1.15, width - 1.15, 15), rows, 1.49, 1.39, N19_GLASS)


func _targowa_81_square(width: float, rows: Array[float], frame: Color, rail: Color) -> void:
	var rhythm := [0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.4, 0.85, 1.15]
	var bays := kit_rhythm(0.28, width - 0.28, rhythm)
	for y: float in rows:
		for i in bays.size():
			if i % 2 == 0:
				kit_loggia(bays[i], y - 0.73, 2.31, 0.81, Rail.SCREEN, rail, TARGOWA_81_WALL, N19_GLASS)
			else:
				kit_casement(bays[i], y, 1.43, 1.02 if i < 13 else 0.87, frame, N19_GLASS, Bars.THIRDS)

	var frame_dark := Color("#665a4e")
	kit_shade(0.20, width - 0.20, _g + 4.1, 0.79, frame_dark)
	kit_ledge(0.20, width - 0.20, _g + 3.32, 0.13, frame_dark, 0.28)
	kit_night("retail_podium", 3.2)
	var shops := kit_rhythm(0.75, width - 5.28, [1.2, 0.85, 1.1, 0.8, 1.4, 0.85, 1.2])
	for i in shops.size():
		_targowa_81_shop(shops[i], 2.60, 1.53 if i in [1, 3, 5] else 2.0,
				frame_dark, Color("#88745b"), rail)

	var door := width - 2.65
	_kquad(door - 1.16, door + 1.16, _g + 0.08, _g + 2.76, 0.04, frame_dark)
	kit_lobby(door - 1.06, door + 1.06, 2.66, N19_ENTRY)
	_kquad(door - 0.04, door + 0.04, _g + 0.1, _g + 2.66, 0.15, frame)


## The deep shop glass follows closing hours while its residential neighbour stays lit.
func _targowa_81_shop(u: float, head: float, hw: float, frame: Color, glass: Color, fascia: Color) -> void:
	kit_shopfront(u, _g + 0.13, _g + head, hw, frame, glass, fascia)
	kit_lobby(u - hw + 0.08, u + hw * 0.4 - 0.04, head - 0.08, glass, true)
	kit_lobby(u + hw * 0.4 + 0.04, u + hw - 0.08, head - 0.08, glass, true)


## CHLUPKA (Little Slurp), a small painted restaurant fascia on Kameralna.
func _targowa_81_bistro_sign(u: float) -> void:
	var word := "CHLUPKA"
	var pixel := 0.071
	var start := u - PixelFont.width(word) * pixel * 0.5
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		var left := start + x * pixel
		var top := _g + 3.13 - (row - PixelFont.BODY) * pixel
		_kquad(left, left + pixel, top - pixel, top, 0.11, Color("#efd8b8")))


# --- Jamnik, Kijowska 11 (docs/landmarks/specs/jamnik.md) ------------------------------------

## Jamnik ("the dachshund"): the 1971-73 prefab slab facing Warszawa Wschodnia, 506 x 10.5 m in
## one straight line, a grey ground floor and six storeys in ochre and grey panels, stacks of
## loggias, a blue-grey flat roof and the dachshund mural on its west end. Read from the street
## photos of every side and the 3D view (2026-12-14). JAM_A and JAM_B are the ends of the face on
## Kijowska; JAM_IN is a point inside the mapped outline.
const JAM_A := Vector2(1476.2, -2021.4)
const JAM_B := Vector2(1932.9, -2238.7)
const JAM_DEPTH := 10.5
const JAM_IN := Vector2(1702.4, -2134.6)
const JAM_BASE := 3.4                   # the ground floor and garage plinth
const JAM_FLOORS := 6
const JAM_FLOOR := 2.85
const JAM_PARAPET := 0.35
const JAM_HOUSES: Array[float] = [0.13, 0.37, 0.63, 0.88]   # the low roof houses, along the slab
const JAM_OCHRE := Color("#d8c092")
const JAM_CREAM := Color("#dfc795")
const JAM_PEACH := Color("#e6c193")    # the courtyard face, warmer in its own shade
const JAM_GREY := Color("#bdb9ae")
const JAM_IVORY := Color("#e7e0ca")
const JAM_WALK := Color("#e4e4e0")
const JAM_PLINTH := Color("#a7a7a2")
const JAM_FRAME := Color("#eeede8")
const JAM_RECESS := Color("#6f634c")   # the shade inside a loggia, lit by its flat at night
const JAM_RAIL := Color("#d3d1c9")
const JAM_ROOF := Color("#5f7f9c")
const JAM_VENT := Color("#4d535b")
const JAM_NAVY := Color("#2f466b")
const JAM_DOG := Color("#e8d2a8")
const JAM_EAR := Color("#8a5a3a")


func _find_jamnik() -> void:
	var q := _outline_at(JAM_IN)
	if q.size() < 3:
		return
	_add_site("jamnik", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])


func _build_jamnik(_site: Dictionary) -> void:
	var along := (JAM_B - JAM_A).normalized()
	var north := Vector2(along.y, -along.x)
	if north.y > 0.0:
		north = -north
	var d := JAM_A + north * JAM_DEPTH
	var c := JAM_B + north * JAM_DEPTH
	var ring := PackedVector2Array([JAM_A, JAM_B, c, d])
	_g = _ground_under(ring)
	var g := _g
	var floor0 := g + JAM_BASE
	var top := floor0 + JAM_FLOOR * JAM_FLOORS + JAM_PARAPET
	_mode = M_STONE
	for e: Array in [[JAM_A, JAM_B, -north, JAM_OCHRE], [c, d, north, JAM_PEACH], [JAM_B, c, along, JAM_CREAM], [d, JAM_A, -along, JAM_NAVY]]:
		_wall(e[0], e[1], g - 0.4, floor0, e[2], JAM_PLINTH)
		_wall(e[0], e[1], floor0, top, e[2], e[3])
	var cap := ring.duplicate()
	if Geometry2D.is_polygon_clockwise(cap):
		cap.reverse()
	_cap(cap, top - 0.15, JAM_ROOF)
	_jamnik_street(kit_front_out(JAM_A, JAM_B, -north), floor0, top)
	_jamnik_yard(kit_front_out(d, c, north), floor0, top)
	_jamnik_mural(kit_front_out(d, JAM_A, -along), floor0, top)
	_jamnik_roof(ring, top)
	_mode = M_STONE
	_collide(ring)


## The face on Kijowska: a repeating unit of one loggia stack and two window bays (every fifth
## unit a double loggia), grey panel patches that change side floor by floor, and shops below.
func _jamnik_street(width: float, floor0: float, top: float) -> void:
	var g := _g
	var units := int(width / 9.3)
	var unit := width / units
	kit_flat(unit * 0.39)  # Profile: panel_estate
	for k in units:
		var u0 := unit * k
		var double := k % 5 == 2
		var loggias: Array[float] = [u0 + 1.05]
		var bays: Array[float] = [u0 + unit * 0.42, u0 + unit * 0.80]
		if double:
			loggias.append(u0 + 3.2)
			bays = [u0 + unit * 0.72]
		# The grey panel column beside each loggia stack, full height.
		var edge: float = loggias[-1] + 1.0
		_kquad(edge, edge + 0.55, floor0, top - JAM_PARAPET, 0.03, JAM_GREY)
		for f in JAM_FLOORS:
			var y := floor0 + JAM_FLOOR * f
			for u: float in loggias:
				# A loggia in two layers, not `kit_loggia`'s five: the block has some 390 of them
				# and its sector's weight is ratcheted (check_sector_weight.py).
				_kquad(u - 0.95, u + 0.95, y + 0.12, y + 2.67, 0.03, JAM_RECESS, _lit_flat(u, y))
				_kquad(u - 0.95, u + 0.95, y + 0.12, y + 1.12, 0.055, JAM_RAIL)
			for i in bays.size():
				var u := bays[i]
				var side := -1.0 if (k + i + f) % 2 == 0 else 1.0
				_kquad(u + side * 0.35 - 0.75, u + side * 0.35 + 0.75, y, y + 0.86, 0.03,
						JAM_GREY if k % 2 == 0 else JAM_IVORY)
				# One wide window in its white frame, lit by its flat.
				_kquad(u - 1.19, u + 1.09, y + 0.88, y + 2.47, 0.055, JAM_FRAME)
				_kquad(u - 1.1, u + 1.0, y + 0.95, y + 2.4, 0.08, PAL_GLASS_DARK, _lit_flat(u, y))
	# The ground floor: shop glass in most units, a shade line under the first floor, the signs.
	kit_flat(0.0)
	for k in units:
		if k % 6 == 4:
			continue
		kit_shop_band(unit * k + 0.6, unit * (k + 1) - 0.6, g + 0.5, g + 2.55, 2.8, PAL_GLASS_DARK)
	# The pale railing along the walk at the foot: a top rail and a post every unit's third.
	_kquad(0.0, width, g + 1.0, g + 1.12, 1.6, JAM_WALK)
	_kquad(0.0, width, g + 0.55, g + 0.62, 1.6, JAM_WALK)
	for k in units:
		var u := width * (k + 0.5) / units
		_kquad(u - 0.05, u + 0.05, g, g + 1.0, 1.575, JAM_WALK)
	for sign: Array in [[0.06, "PRZYCHODNIA", Color("#2458a8")], [0.42, "APTEKA", Color("#2e8a57")],
			[0.78, "SKLEP 24H", Color("#b23a33")]]:
		var at: float = width * float(sign[0])
		_kquad(at - 3.6, at + 3.6, g + 2.6, g + 3.3, 0.2, sign[2])
		kit_face(0.22)
		kit_letters(sign[1], at, g + 2.72, 0.46, JAM_FRAME)
		kit_face(0.0)


## The courtyard face: the same bays as plain white-framed panes, a narrow stair window column
## and an entrance for each stairwell, and the raised walk on top of the plinth.
func _jamnik_yard(width: float, floor0: float, top: float) -> void:
	var g := _g
	var stairs := 43
	var bay := width / stairs
	kit_flat(3.6)  # Profile: panel_estate
	for k in stairs:
		var u0 := bay * k
		for f in JAM_FLOORS:
			var y := floor0 + JAM_FLOOR * f
			# A grey surround ties the pair of windows; the third stands alone.
			_kquad(u0 + bay * 0.2 - 1.0, u0 + bay * 0.47 + 1.0, y + 0.9, y + 2.4, 0.03, JAM_GREY)
			for u: float in [u0 + bay * 0.2, u0 + bay * 0.47, u0 + bay * 0.86]:
				kit_panes([u], [y + 1.05], 1.68, 1.2, PAL_GLASS_DARK, 0.06)
		var stair := u0 + bay * 0.67
		# The grey stair column with a window every second storey, each lit on its own.
		_kquad(stair - 0.78, stair + 0.78, floor0, top - JAM_PARAPET, 0.03, JAM_GREY)
		for i in 3:
			var y := floor0 + 0.35 + JAM_FLOOR * 2.0 * i
			_kquad(stair - 0.42, stair + 0.42, y, y + JAM_FLOOR * 2.0 - 0.5, 0.055, PAL_GLASS_DARK, _lit(stair + 3.1, y))
		# A bare canopy slab: kit_canopy's shade would lie in the stair column's own plane.
		_kbox(stair - 1.0, stair + 1.0, 0.01, 0.9, floor0 + 2.5, floor0 + 2.68, JAM_GREY)
		_kquad(stair - 0.6, stair + 0.6, floor0, floor0 + 2.2, 0.08, JAM_VENT)
	kit_balcony_run(0.0, width, floor0, Rail.SCREEN, JAM_VENT, JAM_PLINTH, 1.3)
	# Passages under the slab with a flight of steps up to the walk, and the dark garage windows.
	for at: float in [0.16, 0.5, 0.83]:
		_kquad(width * at - 2.2, width * at + 2.2, g, g + 2.9, 0.05, Color("#25282d"))
		_jamnik_stair(width * at + 2.6, 1.0, 1.32, g, floor0)
	for k in stairs:
		var u := bay * k + bay * 0.3
		if [0.16, 0.5, 0.83].all(func(at: float) -> bool: return absf(u - width * at) > 3.6):
			kit_panes([u], [g + 1.3], 2.4, 0.8, PAL_GLASS_DARK, 0.04, false)


## A flight of steps along the current front from the ground at u up to the walk at `top`, going
## the way `dir` says, `v` metres out: six treads, each a box down to the ground.
func _jamnik_stair(u: float, dir: float, v: float, g: float, top: float) -> void:
	for i in 6:
		var a := u + dir * 0.75 * (5 - i)
		var b := a + dir * 0.75
		_kbox(minf(a, b), maxf(a, b), v, v + 1.3, g, g + (top - g) * (i + 1) / 6.0, JAM_PLINTH)


## The west end: the dachshund mural, our own drawing of the long dog that winds up the gable.
func _jamnik_mural(width: float, floor0: float, top: float) -> void:
	# Below the mural: the steel stair to a landing and the print shop's board.
	var g := _g
	_kbox(width * 0.55, width - 0.4, 0.02, 1.3, floor0 - 0.18, floor0, JAM_PLINTH)
	_jamnik_stair(width * 0.55, -1.0, 0.02, g, floor0)
	_kquad(width * 0.12, width * 0.48, g + 1.5, g + 3.0, 0.12, Color("#e8c23a"))
	kit_face(0.14)
	kit_letters("FOTO", width * 0.3, g + 1.9, 0.7, Color("#b23a33"))
	kit_face(0.0)
	var h := top - JAM_PARAPET - floor0
	var path: Array[Vector2] = [Vector2(0.12, 0.10), Vector2(0.70, 0.10), Vector2(0.70, 0.30),
			Vector2(0.30, 0.30), Vector2(0.30, 0.52), Vector2(0.70, 0.52), Vector2(0.70, 0.74),
			Vector2(0.38, 0.74), Vector2(0.38, 0.86)]
	var hw := 0.95
	var at := func(p: Vector2) -> Vector2: return Vector2(p.x * width, floor0 + p.y * h)
	for i in path.size() - 1:
		var a: Vector2 = at.call(path[i])
		var b: Vector2 = at.call(path[i + 1])
		if absf(a.y - b.y) < 0.01:
			# A level length owns both its corners.
			_kquad(minf(a.x, b.x) - hw, maxf(a.x, b.x) + hw, a.y - hw, a.y + hw, 0.05, JAM_DOG)
		else:
			var last := i == path.size() - 2
			_kquad(a.x - hw, a.x + hw, minf(a.y, b.y) + hw, maxf(a.y, b.y) - (0.0 if last else hw), 0.05, JAM_DOG)
	var head: Vector2 = at.call(Vector2(0.38, 0.88))
	_kquad(head.x - 1.0, head.x + 1.6, head.y - 0.7, head.y + 1.1, 0.08, JAM_DOG)
	_kquad(head.x + 1.6, head.x + 3.0, head.y - 0.6, head.y + 0.25, 0.08, JAM_DOG)
	_kquad(head.x + 2.55, head.x + 3.2, head.y - 0.15, head.y + 0.4, 0.11, Color("#2a2420"))
	_kquad(head.x + 0.85, head.x + 1.2, head.y + 0.35, head.y + 0.7, 0.11, Color("#2a2420"))
	_kquad(head.x - 0.7, head.x + 0.5, head.y - 1.6, head.y + 0.9, 0.12, JAM_EAR)
	# The tail, the paws, and the little white houses round the dog.
	var tail: Vector2 = at.call(path[0])
	_kquad(tail.x - 1.6, tail.x - 0.95, tail.y + 0.2, tail.y + 2.2, 0.08, JAM_DOG)
	for p: Vector2 in [Vector2(0.2, 0.05), Vector2(0.62, 0.05)]:
		var q: Vector2 = at.call(p)
		_kquad(q.x - 0.45, q.x + 0.45, q.y - 0.75, q.y + 0.2, 0.08, JAM_EAR)
	for p: Vector2 in [Vector2(0.86, 0.14), Vector2(0.12, 0.34), Vector2(0.9, 0.4), Vector2(0.1, 0.63),
			Vector2(0.88, 0.66), Vector2(0.78, 0.9), Vector2(0.08, 0.92), Vector2(0.5, 0.41), Vector2(0.52, 0.63)]:
		var q: Vector2 = at.call(p)
		_kquad(q.x - 0.45, q.x + 0.45, q.y - 0.45, q.y + 0.3, 0.04, JAM_FRAME)
		_kquad(q.x - 0.6, q.x + 0.6, q.y + 0.3, q.y + 0.55, 0.04, JAM_DOG)
		_kquad(q.x - 0.12, q.x + 0.12, q.y - 0.45, q.y, 0.065, JAM_NAVY)


## The flat roof: pairs of vent caps down the middle, the joints between the slab's sections,
## a few stair and lift houses, and the parapet round the edge.
func _jamnik_roof(ring: PackedVector2Array, top: float) -> void:
	var width := kit_front(JAM_A, JAM_B)
	var mid := JAM_DEPTH * 0.5 * signf((ring[3] - ring[0]).dot(Vector2(-_a.y, _a.x)))
	_mode = M_STONE
	var vents := 24
	for k in vents:
		var u := width * (k + 0.5) / vents
		# No vents under a roof house.
		if JAM_HOUSES.any(func(at: float) -> bool: return absf(u - width * at) < 4.0):
			continue
		for du: float in [-0.7, 0.7]:
			_kbox(u + du - 0.4, u + du + 0.4, mid - 0.45, mid + 0.45, top - 0.15, top + 0.55, JAM_VENT)
	for k in range(1, 9):
		var u := width * k / 9.0
		_kbox(u - 0.15, u + 0.15, minf(0.0, mid * 2.0), maxf(0.0, mid * 2.0), top - 0.15, top - 0.02, JAM_RAIL)
	for at: float in JAM_HOUSES:
		_kbox(width * at - 2.8, width * at + 2.8, mid - 2.6, mid + 2.6, top - 0.15, top + 1.3, JAM_ROOF.darkened(0.12))
	var rim := ring.duplicate()
	if Geometry2D.is_polygon_clockwise(rim):
		rim.reverse()
	_ring_slab(rim, top - 0.2, top + 0.05, 0.14, JAM_CREAM.darkened(0.18))
