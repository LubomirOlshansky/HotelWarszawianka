extends RefCounted
## Neon shop signs for the night: generic Polish shop words (no brands) in a tiny
## 5×7 pixel font, drawn into one atlas texture at build time, and placed on the
## ground floors of buildings that face a street. Each sign is one quad of a
## MultiMesh (neon.gdshader): the instance colour is the tube colour, the custom
## data picks the word and how it is mounted (on a dark plate or bare on the wall).
## The map builder adds them under a "Neon" node, which the game hides by day.
## A word with a letter this font lacks (the Polish ones: DO WYNAJĘCIA, ORANŻADA) is drawn with
## pixel_font.gd's glyphs instead, their accents in the row's top padding, as storefronts.gd's
## venue rows are.

const PixelFont := preload("res://scripts/pixel_font.gd")

const WORDS := ["KEBAB 24H", "BAR MLECZNY", "APTEKA", "KWIATY", "HOTEL", "KANTOR", "PIZZA", "KLUB", "NOCNY"]
## MDM storefronts use the baked landmark neon batch. Rows give the face, the fraction along
## it, the width, the fascia height above grade, the Polish word, its English gloss and colour.
const MDM_SHOPS := {
	"east_square": [
		[2, 0.72, 8.6, 6.46, "MIĘKKI LEN", "Soft Linen folk crafts", Color("#ffc184")],
		[2, 0.20, 7.1, 6.46, "KAWA POD ŁUKIEM", "Coffee under the Arch", Color("#ff8f9a")],
	],
	"west_square": [[9, 0.61, 8.5, 5.98, "BAR ZSIADŁE", "Sour Milk Bar", Color("#ff977e")]],
	"southeast_gate": [[2, 0.52, 9.1, 6.46, "KINO PÓŁKLATKA", "Half-frame Cinema", Color("#ff91c1")]],
	"west_marszalkowska": [[2, 0.39, 7.0, 6.05, "+ APTEKA NAPAR", "Infusion Pharmacy", Color("#78ffaf")]],
	"east_marszalkowska": [[5, 0.63, 7.3, 6.05, "KANTOR DROBNE", "Loose Change Bureau", Color("#b0e5ff")]],
}
## The landmarks loop: words only the landmarks wear (never a shop's), after WORDS in the atlas:
## the parody of the brand on Warsaw Spire's crown, the mall by Rondo Radosława's.
const LANDMARK_WORDS := ["GROSIK", "NIKS", "SAMSONG", "ARKADKA", "PREZYDENT", "NOWOTEL", "WESTYNKA", "CHILTON", "INTERKONTI", "N", "O", "W", "T", "E", "L", "BANK POLSKA", "PEPEO ŻUBR", "ŻUBR", "ERZATZ",
		# BGK's roof (F, 2026-11-20): the energy group as the parody PEGE, its name in two words.
		"PEGE", "POLSKA GRUPA", "ENERGICZNA",
		# Elektrownia's two kiosks (works.gd), 2026-12-23.
		"PALCE LIZAĆ", "ZUPA MOC",
		"METROPOLKA", "MAJAMI", "HOTEL AHOJ", "PORT PRASKI", "STATKI WKRÓTCE", "ENELMEDIK", "ACORN", "HOTELS", "--",
		# First scene item 3: the Eastern Wall's stores (parodies of their roof names).
		"JUNIOREK", "SAWKA", "WARSIK", "WARSIK SAWKA", "ATOMIK 24H",
		# Junior's hanging cube and the rooftop box beside it (F's photos, 2026-11-15).
		"JUNIOR", "CITY",
		# The stores' printed ad banners (the Mac photo check, 2026-11-01).
		"PROMOCJA", "LODY",
		# Aleje Jerozolimskie between the Rotunda and the Palm (aleje_mid.gd, 2026-12-25).
		"BULDOŻEK", "BUŁA", "CHEMIA", "CYGARA", "DELIKATESY", "FARAON", "FRYTKI", "KREDYCIK", "KSIĘGI", "KURAK", "MASAŻ", "MECZE", "PIEROGI", "PĄCZEK", "RYBA", "ZEGARY",
		# The tower and the slab behind the stores (specs C and D): a parody and a drink.
		"KOKA-KOLKA", "ORANŻADA",
		# The tower75 crown from F's photos (2026-11-05): the appliance maker as a parody.
		"PRALKA PLUS",
		# MDM's roofs (F's Street View shots, 2026-11-05; 2026-12-18 pass A): warm-orange MDM,
		# vertical HOTEL letters on the corner block ("H" joins "O", "T", "E", "L" above), parodies
		# of the phone/car makers, the hotel entry sign, and the SW corner pub parody ("U SZWAGRA"
		# — "At the Brother-in-Law's", parody of U Szwejka).
		"MDM", "XIAOMY", "BYDŁO", "HOTEL MDM", "H", "U SZWAGRA",
		# Flisac's shops on Tamka (F's photos, 2026-11-13): parodies of a coffee chain, a grocer and a wine shop.
		"KAWOBIURKO", "KAROLEK", "WINOSTORY",
		# The Jerozolimskie row (F's photos, 2026-11-15): a lounge and a coffee house, invented names.
		"TUTAJ", "PARZYBUDA",
		# The Palace's own name over its main portico (F's photos, 2026-11-13).
		"PAŁAC", "KULTURY", "NAUKI",
		# The Pawilony (2026-10-31): the bars' little words and the gate's name.
		"PIWO", "BAR", "SHOTY", "DISCO", "KARAOKE", "OTWARTE", "PAWILONY",
		# The start area as real Warsaw (R1, docs/design/start-area-real.md, 2026-11-01): the
		# Eastern Wall as it is in 2025/26, half empty after H&M, Zara and C&A left, the H&M
		# corner turning into a two-storey Frogs, a shoe chain on Zara's floor.
		"WYPRZEDAŻ", "DO WYNAJĘCIA", "DO", "WYNAJĘCIA", "FROGS XXL", "FROGS", "XXL", "KAPCIE", "SCENA RELAX",
		# R5: the Cepelia pavilion's book and vinyl store (a parody) and Zodiak.
		"EMPIRYK", "ZODIAK",
		# TR Warszawa's site board and the Christmas market's board on Plac Defilad (F's photos, 2026-11-15).
		"TEATR TR", "BUDOWA", "JARMARK",
		# The cherry-liqueur kiosk in the park by Emilii Plater (a parody; F, 2026-11-08).
		"PIJANA", "CZEREŚNIA",
		# Dom pod Orłami's metal letters over Złota's square (a parody of the council's name).
		"KRAJOWA", "RADA SPÓŁDZIELNI ORŁÓW",
		# Gdański Business Center: parodies of two tenants' logos on the tower and the blocks.
		"AWIWA", "NIELZEN",
		# Dom Partii's roof sign (docs/design/gaulle-and-food-hype.md G2): the oak in Latin again.
		"ROBUR",
		# Its front's roof letters from F's photos (2026-11-11): the menswear maker's name spelt the
		# Polish way (the bank's board is PEPEO ŻUBR, already in the list).
		"WISTULA",
		# Its arcade's cafés and bars (parodies, F 2026-11-19): the bakery-bistro, the cocktail
		# bar (its neon Z is the "Z" below) and the craft-beer bar.
		"SZARLOTKA", "ZAMIESZAJ", "OLDTWICE", "CUDA NA PATYKU",
		# Pałac Kossakowskich's bar front on Nowy Świat (a parody of the vodka-and-beer chain, 2026-12-18).
		"PIJALNIA", "WÓDKI", "I PIANY",
		# The power company's red roof sign on Wybrzeże Kościuszkowskie 41 (F's photos, 2026-11-13).
		"ELEKTRON",
		# HOTEL PIURE's rooftop date bar (G3).
		"LORETKA",
		# Nowy Świat 4A's band (F's photo, 2026-11-26): the arms group's three letters as the old
		# state farm's.
		"PGR",
		# Arkadka from F's photos (2026-11-03): Westfield as "west field" in Polish, the
		# hypermarket, the DIY store and the cinema on the sign tower.
		"ZACHODNIE", "POLE", "KARFUREK", "GEOBENT",
		# The railway (docs/design/railway.md, S2): the round pavilion's letters at Powiśle.
		"WARSZAWA", "POWIŚLE",
		# F's photos (2026-11-06): the round pavilion's letters one box each (the ones N, O, W, T, E, L
		# don't give), and the jazz stage's valance.
		"A", "R", "S", "Z", "P", "I", "Ś", "JAZZ",
		# THE TAPCZAN, the craft-beer pub's sign on Sienkiewicza 4 (F's photos, 2026-11-24).
		"THE", "TAPCZAN", "CRAFT BEER",
		# Smolna 11 (F's photos, 2026-12-14). The facade uses merged letters.
		"SZMARAGD", "PUB", "SPOKO",
		# Kamienica Harczyka's ground floor (F's photos, 2026-11-24): parodies of a restaurant and a café.
		"REJNA", "LIMONKA",
		# S3a: Warszawa Stadion's roof letters.
		"STADION",
		# S3e: Warszawa Wschodnia's fascia letters (with WARSZAWA above).
		"WSCHODNIA",
		# The river's bar barges (docs/landmarks/specs/barki.md): parodies of their names.
		"WIECZOREK", "BARKA", "MARINKA", "KASKADKA", "PRZYSTAŃ",
		# S3b: Warszawa Śródmieście's pavilions.
		"ŚRÓDMIEŚCIE", "LUZIK",
		# The Mac photo check (2026-11-01): Ochota's letters by the entrance.
		"OCHOTA",
		# Spektrum Tower from F's photos (2026-11-13): the tower's name and its rooftop club, as parodies.
		"SPEKTRAL", "THE WJU",
		# The Old Town hotels' names (parodies of Castle Inn and Hotel Bellotto, an aparthotel).
		"KASZTEL INN", "CANALETTO", "STARÓWKA",
		# Level 26, the rooftop club on the Atlas Tower.
		"LEVEL 26",
		# The hotel on Plac Zawiszy (a parody of the Radisson Blu Sobieski).
		"RADYSŁAW BLU",
		# Varso Place's name stone on the corner plaza (Krajobraz K3; a parody, never the real mark).
		"VERSO PLACE",
		# The Skyliner's crown (docs/design/city-life-satire.md #12): a small agency with a large nose.
		"NOSE AGENCY", "NOSE", "AGENCY",
		# Złote Tarasy (F, 2026-11-11): the mall's gold name on its grey box as a parody (big and
		# small word, as the real box), and the guitar café's parody name on the badge and the door.
		"ZŁOTE", "TARASKI", "HARD BLOK", "CAFE",
		# The mall's shops as parodies (F, 2026-11-11: the whole complex): the fashion corner and the cinema.
		"ZARAZA", "H·M·M", "MULTIKINKO",
		# Złote Tarasy 3D Tiles detail & ads pass (2026-11-28): parody electronics, fast food, cinema, fashion, billboards.
		"PLUTON RTV", "MAKBUŁA", "KINO 4D", "STYLÓWKA", "5F SPORT", "MEGA RABAT", "NOWA KOLEKCJA", "GALERIA",
		# Warsaw Unit's crown (the photo report, 2026-11-03): a parody of the insurer's logo.
		"WARTKA", "MBĄK",
		# Bracka and Plac Trzech Krzyży (photo builds, 2026-11-03): Vitkac's and the Sheraton's
		# names as parodies, a generic word over Jabłkowski's door.
		"VIPKAC", "SZERATON", "DOM MODY",
		# Filharmonia Narodowa's own green neon on its corner (the institution's name, not a brand;
		# SALA KONCERTOWA in two rows, as one it is wider than the atlas).
		"FN", "SALA", "KONCERTOWA",
		# Poczta Główna's red band over the colonnade (a parody of the operator's own band).
		"POCZTA",
		# The Vistula boulevards' bar pavilions and containers (docs/landmarks/specs/bulwary.md):
		# parody bar names and what the hatches sell.
		"CUDAK", "POMOSTEK", "RZECZKA", "LEMONIADA", "ZAPIEKANKI",
		# Phase C (2026-11-19): the kiosk row before Pawilon Tańca, Palomka (a parody of Paloma)
		# and the bar barges' parody names (the pavilion's TANIEC and Zachodni Brzeżek's letters are geometry).
		"GOFRY", "KAWA", "PALOMKA", "NOWA FALKA", "ZANURZENIE", "WIREK", "KALMAR", "BARKAS", "POMOST 411", "FALKA", "WODNIK",
		# Towarowa 22 built as finished (2026-11-03): the address and the gilded last crane's plaque.
		"TOWAROWA 22", "OSTATNI ŻURAW WOLI",
		# Wola's 19. Dzielnica (F's photos, 2026-11-07): parodies of the building site's name on its
		# hoarding, the contractor's on its cabins and the developer's on the towers' crown.
		"OHO ONE", "ATLAS WIATR", "ASBUDKA",
		# Emilii Plater 53 (F's photos, 2026-11-08): the shisha lounge's parody name in gold, the
		# address on the plinth and the parody coffee shop on the ground floor.
		"SENATOREK", "EMILII PLATER 53", "COFFEECHAIR",
		# Stacja Muzeum's gold letters over its canopy and the night market on the old platform.
		"WARSZAWA GŁÓWNA", "NOCNY TARG",
		# Kolejowa: parodies of the pinball museum's and the teal club's names.
		"FLIPEROWNIA", "ODESSKA",
		# Prosta 32, Prosta 28 and Łucka City from F's photos (2026-11-06): parodies of the
		# developer's red roof letters, a tenant's small red logo and the printer's roof board.
		"MARZYPOL", "PROSTO", "INTERBRUK",
		# SOWA CLUB and CITY 25 (F's photos, 2026-11-06): the pavilion's parody names, its menu
		# words, the soda's and the beer's parodies on its panel and terrace banners.
		"DOM CHMUR",
		"SOWA", "CLUB", "CITY", "25", "RESTAURANT", "GRILL BAR", "CITY 25", "PEPSZY", "STEKI", "BURGERY",
		"ZAPRASZAMY", "24H", "KACBERG",
		# Centrum LIM's podium from F's night photos (2026-11-06): parodies of the tenants' signs
		# (the casino chain, the small casino, the airline, the clinic, the frozen-food maker, the
		# design shop, the chemist, the bank), the roof screens' adverts and the car maker's name
		# on the Chałubińskiego 8 tower behind.
		"KASYNOS", "WAWKA", "KASYNKO", "LOD", "LINIE LODOWE", "LUZMED", "MROSTA", "TYGRYS", "KOPENHAGA",
		"ROSZMAN", "MILENIUSZ", "PALUSZKI", "HYM", "LEKSUS", "CZERY",
		# The Palace of Culture's venues (F, 2026-11-07): its stages, cinema, bars, museum and terrace.
		"KINOTEKA", "KULTURALNA", "TEATR", "DRAMATYCZNY", "MUZEUM", "TECHNIKI", "KONGRESOWA", "STUDIO",
		"TARAS", "30 PIĘTRO", "LALKA", "THE FUTURE", "SHOULD", "ALWAYS BE", "BETTER",
		# Nowogrodzka 31 (F's photos, 2026-11-07): the offices-to-let banners, two shops' neon, the
		# cat-food advert on the end wall and the rooftop billboard (a parody, MRAU).
		"BIURA", "RESTAURACJA", "BUM BAR", "SZTUKA", "UKŁADANIA", "MISKI", "MRAU", "DLA KOTÓW",
		# The car park behind the Novotel (F's photos, 2026-11-07): the corner bar's parody names.
		"KLUBOLEJNIA", "LEJALNIA", "DRINK BAR",
		# Elektrownia Powiśle, the whole complex (F, 2026-11-13): its own name on the Dobra gable,
		# the food hall, the brewery, the shops and bars (parodies with a power-station pun).
		"ELEKTROWNIA", "HALA TURBIN", "BROWAR KOMIN", "ROSOMAK", "KAWA 220V", "AMPERIK", "FAZA",
		"BEZPIECZNIK", "PIEROGARNIA", "SPOŻYWCZAK", "WATOWNIA", "ZWARCIE",
		# Landmarks' own signs that were never given a row here, so they drew nothing (found
		# 2026-11-15; check_mesh_quality now fails a sign whose word is missing): the towers'
		# crowns (Q22, Babka, the EJ on its crown), the stadium, the hotels, the river's bars
		# and Śródmieście's cafés.
		"DELOJT", "EJ", "WEKTRA", "LEGUMINA", "BRISTOL", "HOTEL EUROPEJSKI", "POLONIA PALACE",
		"POLONIA PALACE HOTEL", "MAŁPI LOVE", "MAJAMI WAWA", "WTW", "WIEŻYCZKA", "CHARLOTTA MENORKA",
		"SEZON", "HEJ!", "SPACJE", "DESKA", "KOSZYKI",
		# Rondo Daszyńskiego (F, 2026-11-19): Warsaw UNIT's corner café and the tenant's red name on
		# the Dragon Skin (parodies of a coffee chain and a drug maker), the towers' ground-floor shops.
		"STARY BAKS", "MODERATO", "SUSHI", "BISTRO", "LUNCH", "PIEKARNIA", "RAMEN", "KAWA",
		# The HUB (F's photos, 2026-11-19): The Roof bar ("on the roof"), the hotels and the
		# office tenants as parodies, and the HUB's own name at its door.
		"NA DACHU", "KORONA PLAZA", "KORONA", "PLAZA", "HOLIDEJ INN", "ORAKEL", "STANDARD CZARTER", "HUB",
		# The University Library's pizzeria under the lookout (F, 2026-11-20): a parody of its name.
		"BOSKAJOLA",
		# The ice-cream café in the Wybrzeże block (F, 2026-12-11, v4 pin 4): a parody of the mermaid's name.
		"SYRENKA",
		# Pasaż Wiecha's cafés and shops (F, 2026-11-22: OSM and the photos), parodies: the loft
		# restaurant, the vegan bar, the bubble tea, the grill, the jars, the pierogi, the sushi, the
		# Czech pub, Scena Relax's café and pizzeria, the café on Zgoda.
		"STRYCH", "WEGE FUD", "AUREOLA TEA", "BLISKI ZACHÓD", "SŁOICZEK", "PIEROŻKARNIA", "KISIEL SUSHI",
		"PO CZESKU", "KAWIARNIA RELAKS", "WŁOSKI ZASTÓJ", "KOSMOSIK",
		# Warsztat u Mirka on Emilii Plater (F, 2026-12-22): the portal, the tower, the hall, the lot.
		"WARSZTAT U MIRKA", "WARSZTAT", "U MIRKA", "CHIP TUNING", "OLEJ DO BAWARKI", "ZROBI SIĘ!", "KOMIS",
		# Polskie Radio on Myśliwiecka: plain RADIO sign over the main entrance (no brand logo).
		"RADIO",
		# Wiejska 12A: one glass panel for each letter of the publisher parody.
		"C", "Y", "J", "i", "K", "RZECZNA",
		# Hotel Saski (Plac Bankowy 1): parody of the ground-floor Italian restaurant.
		"OTTO PIZZIERI",
		# Bielańska 1 modernist bar pavilion: parody sign on its corner roof pylon.
		"RESORTO",
		# Padel hall on the Błonia north of Stadion Narodowy: clubhouse sign and parody name.
		"PALETY", "PADEL", "KORTY DO PADLA",
		# The game's own radio station on the roof beside Hotel Warszawa (powstancow.gd).
		"KEBAB FM 87,3",
		# Świętokrzyska 30, the shops behind the first customer (first_route.gd): parodies of the photos' shops.
		"KANTYNA", "NAPOLI Z WOLI", "VELVET RYJ", "JAMNIK", "KSIĘGARNIA POD PÓŁKĄ", "FRYZJER GRZYWKA",
		# The two northern towers' roof names (28 November 2026 photos), parodies.
		"HAJSENSE", "WACZEK"]
## Landmark sign variant for a backlit glass panel. Its anchor sits on the panel face.
const LANTERN_PANEL := 3.0
## Tube colours (linear, bright): pink, cyan, violet, and a few words' usual colours.
const PINK := Color(1.0, 0.1, 0.55)
const CYAN := Color(0.1, 0.9, 1.0)
const VIOLET := Color(0.62, 0.25, 1.0)
const WORD_COLOURS := {"APTEKA": Color(0.2, 1.0, 0.45), "KANTOR": Color(1.0, 0.72, 0.12), "HOTEL": Color(1.0, 0.22, 0.25)}
## Font pixel size in metres, and the atlas row layout (pixels).
const PIXEL := 0.2
const WALL_OFFSET := 0.14
const PAD := 2
const GLYPH_H := 7
const ROW_H := GLYPH_H + 2 * PAD
## 128 px holds the longest word (RADA SPÓŁDZIELNI ORŁÓW, 127 px with its pads); at 72 ten
## landmark words were cut off (2026-11-15). check_mesh_quality fails a sign wider than this.
const ATLAS_W := 128

const FONT := {
	"A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
	"C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
	"D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
	"E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
	"H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"I": [".###.", "..#..", "..#..", "..#..", "..#..", "..#..", ".###."],
	"i": ["..#..", ".....", ".##..", "..#..", "..#..", "..#..", ".###."],
	"J": ["..###", "...#.", "...#.", "...#.", "#..#.", "#..#.", ".##.."],
	"K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
	"L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
	"M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
	"N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
	"O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
	"G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".####"],
	"P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
	"R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
	"T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
	"U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#"],
	"Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
	"Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
	"-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
	"2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
	"4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
	"5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
}


## Width of a word in font pixels (5 per letter, 1 between letters, 3 for a space).
static func word_width(word: String) -> int:
	if not own_font(word):
		return PixelFont.width(word)
	var w := 0
	for i in word.length():
		if i > 0:
			w += 1
		w += 2 if word[i] == " " else 5
	return w


## The atlas: one row per word, red = the tube, green = its glow (the tube grown by
## a pixel or two and faded), so the shader can draw a pixel-art halo.
static func atlas() -> ImageTexture:
	var all := all_words()
	var h := ROW_H * all.size()
	var img := Image.create_empty(ATLAS_W, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 1))
	var px := img.get_data()
	for r in all.size():
		var word: String = all[r]
		var x := PAD
		var tube: Array[Vector2i] = []
		if not own_font(word):
			PixelFont.each_pixel(word, PAD, func(at: int, row: int) -> void:
				if at < ATLAS_W:
					tube.append(Vector2i(at, r * ROW_H + row)))
			word = ""
		for i in word.length():
			if i > 0:
				x += 1
			var ch := word[i]
			if ch == " ":
				x += 2
				continue
			var rows: Array = FONT[ch]
			for gy in GLYPH_H:
				var line: String = rows[gy]
				for gx in 5:
					if line[gx] == "#":
						tube.append(Vector2i(x + gx, r * ROW_H + PAD + gy))
			x += 5
		light(px, tube, r * ROW_H, true)
	img.set_data(ATLAS_W, h, false, Image.FORMAT_RGBA8, px)
	return ImageTexture.create_from_image(img)


## The glow's green, 0 to 4 pixels from a tube (steps across plus steps down).
const GLOW: Array[int] = [255, 191, 127, 63, 0]


## Lights the tubes `tube` (red and green full) in an atlas's bytes `px`, in the row starting at pixel
## row `top`; with `glow`, light falls off around them in the green, two pixels far, inside the row.
## Bytes, not Image calls: a colour read and written per pixel was 0.6 s of the launch (2026-12-22).
static func light(px: PackedByteArray, tube: Array[Vector2i], top: int, glow: bool) -> void:
	if glow:
		for p in tube:
			for y in range(maxi(p.y - 2, top), mini(p.y + 3, top + ROW_H)):
				var dy := absi(y - p.y)
				for x in range(maxi(p.x - 2, 0), mini(p.x + 3, ATLAS_W)):
					var at := (y * ATLAS_W + x) * 4 + 1
					px[at] = maxi(px[at], GLOW[absi(x - p.x) + dy])
	for p in tube:
		var at := (p.y * ATLAS_W + p.x) * 4
		px[at] = 255
		px[at + 1] = 255


## Whether every letter of `word` is in this file's FONT (else pixel_font.gd draws it).
static func own_font(word: String) -> bool:
	for ch in word:
		if ch != " " and not FONT.has(ch):
			return false
	return true


## The atlas rows: the shop words, the landmarks' words, then the Eastern Wall stores' shop and
## ad words from data/eastern_wall_shops.json (swapped there as the shops change; landmarks.gd
## _dtc_banners), each once.
static var _all: Array = []
static func all_words() -> Array:
	if not _all.is_empty():
		return _all
	var out: Array = WORDS + LANDMARK_WORDS
	var f := FileAccess.get_file_as_string("res://data/eastern_wall_shops.json")
	var json: Variant = JSON.parse_string(f) if f != "" else null
	if json is Dictionary and (json as Dictionary).get("stores") is Dictionary:
		var stores: Dictionary = json["stores"]
		for k: String in stores.keys():
			for list: String in ["banners", "fronts"]:
				for spec: Variant in (stores[k] as Dictionary).get(list, []):
					if spec is Dictionary:
						for l: Variant in (spec as Dictionary).get("lines", []):
							if not str(l) in out:
								out.append(str(l))
	for shops: Array in MDM_SHOPS.values():
		for shop: Array in shops:
			out.append(shop[4])
	_all = out
	return _all


## The tube colour for a word, varied by a 0..1 pick.
static func colour_for(word: String, pick: float) -> Color:
	if WORD_COLOURS.has(word) and pick < 0.7:
		return WORD_COLOURS[word]
	var choices := [PINK, CYAN, VIOLET]
	return choices[int(pick * 30.0) % 3]


## The quad every sign uses: 1 × 1, facing +Z, UV.y = 0 at the top.
static func quad() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector3(-0.5, 0.5, 0), Vector3(0.5, 0.5, 0), Vector3(0.5, -0.5, 0), Vector3(-0.5, -0.5, 0)]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_normal(Vector3.BACK)
		st.set_uv(uvs[k])
		st.add_vertex(corners[k])
	return st.commit()


## A sign's transform on a wall: `at` is the middle of its bottom edge on the
## wall face, `out` the wall's outward normal. Text reads left to right from
## outside: the quad's +X is (out.z, 0, -out.x).
static func place(word: String, at: Vector3, out: Vector3, scale := 1.0) -> Transform3D:
	var length := (word_width(word) + 2 * PAD) * PIXEL * scale
	var height := ROW_H * PIXEL * scale
	var right := Vector3(out.z, 0.0, -out.x).normalized()
	var basis := Basis(right * length, Vector3.UP * height, out.normalized())
	return Transform3D(basis, at + Vector3.UP * height * 0.5 + basis.z * WALL_OFFSET)


static func length_of(word: String) -> float:
	return (word_width(word) + 2 * PAD) * PIXEL
