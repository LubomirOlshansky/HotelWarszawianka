extends RefCounted
## Who plays the 3D match: Kuba, the player's own pair and the five pairs of the cup (padel_pairs.gd), as
## little people of blocks (cube_cast.gd) on the club's four rigs, in the colours of the same people in the
## pixel match. Data only: what they wear, how broad they are, and how they take a point (athlete.gd EMOTES).

## `rig` the skeleton, `wear` shirt, shorts, hair and skin, `on` what sits on the head (a colour, or "" where
## the thing has its own), `wide` against 1, `win` and `lose` this person's own way of taking a point.
const PEOPLE := {
	"leo": {"rig": "leo", "wear": ["e05732", "1d2434", "2a1d18", "a9653f"], "win": &"fist", "lose": &"sulk"},
	"alex": {"rig": "alex", "wear": ["f9f3e5", "006c6e", "3a281d", "e5a784"], "win": &"dab", "lose": &"head_hands"},
	"mia": {"rig": "mia", "wear": ["0a8a86", "ffffeb", "4a2f20", "c98a62"], "wide": 0.9, "win": &"floss", "lose": &"shrug"},
	"ines": {"rig": "ines", "wear": ["122643", "ff683d", "a35f2f", "efb592"], "wide": 0.9, "win": &"fist", "lose": &"racket"},
	"kuba": {"rig": "leo", "wear": ["ff7a2a", "20283c", "c99a45", "e8b48e"], "on": {"quiff": ""}, "win": &"dab", "lose": &"shrug"},
	"prezes": {"rig": "leo", "wear": ["1fb2cb", "16324a", "7d8187", "d9a07c"], "on": {"glasses": "", "moustache": "5c6064", "bald": ""},
		"wide": 1.22, "win": &"belly", "lose": &"racket"},
	"zbyszek": {"rig": "alex", "wear": ["27c4dc", "f2f2ec", "5b5652", "cf8e6c"], "on": {"cap": "f4f4f0"}, "win": &"fist", "lose": &"head_hands"},
	"kasia": {"rig": "mia", "wear": ["ff8fc0", "ffffff", "7a3f24", "efbd98"], "on": {"bun": "6b3620"}, "wide": 0.9, "win": &"floss", "lose": &"shrug"},
	"tomek": {"rig": "alex", "wear": ["b9a4ea", "4a3f73", "4a3324", "eab892"], "on": {"glasses": ""}, "win": &"dab", "lose": &"cry"},
	"seba": {"rig": "leo", "wear": ["3f4452", "e8e8ea", "2a201a", "dfa27c"], "on": {"cap": "f0f0f0"}, "wide": 1.14, "win": &"muscles", "lose": &"tantrum"},
	"mati": {"rig": "leo", "wear": ["d8263c", "23262e", "8a5a2c", "e8b48e"], "on": {"cap_back": "17191f"}, "win": &"dab", "lose": &"tantrum"},
	"halina": {"rig": "ines", "wear": ["f7e7c4", "2fa894", "c9c6cf", "eab999"], "on": {"bun": "c4c1ca", "visor": "ff8fb1"}, "wide": 1.12,
		"win": &"floss", "lose": &"shrug"},
	"heniek": {"rig": "alex", "wear": ["e2c14a", "7a4a24", "b9b6b0", "d99873"], "on": {"bucket": "f6f1dc", "moustache": "d5d2ca"}, "wide": 1.2,
		"win": &"belly", "lose": &"sulk"},
	"oliwka": {"rig": "ines", "wear": ["39e0ff", "ff70c2", "f0cf7a", "e6a980"], "on": {"band": "39e0ff"}, "wide": 0.86, "win": &"floss", "lose": &"cry"},
	"kamerzysta": {"rig": "alex", "wear": ["26262e", "ff3f9e", "1b1614", "c98a64"], "on": {"band": "15161c", "camera": "15161c"},
		"win": &"dab", "lose": &"head_hands"},
}


static func person(key: String) -> Dictionary:
	return PEOPLE[key]


static func model(key: String) -> String:
	return str(PEOPLE[key]["rig"])


## How this person takes a point won or lost.
static func mood(key: String, won: bool) -> StringName:
	return PEOPLE[key]["win" if won else "lose"]
