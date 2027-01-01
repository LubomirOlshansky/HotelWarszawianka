extends RefCounted
## Original poster shapes in a unit rectangle, y up. Equal-layer polygons have disjoint interiors.
## Four paint levels keep the broad silhouette legible where it crosses the background shapes.

const MOTIFS := ["heron", "gables", "tram", "pigeon", "leaves", "skewer"]
const DEPTH := [0.037, 0.061, 0.085, 0.109]
const PALETTES := [
	["29464c", "e0c7a0", "b56b55", "547c79", "9db3a2"],
	["423f58", "ead5ae", "bd745e", "76667e", "a0a28b"],
	["324452", "decea4", "a95a4b", "527b7c", "96a3a2"],
	["494050", "e1c1a0", "b27564", "776781", "a8aaa0"],
	["364e44", "dac8a1", "aa6f58", "71947a", "a5ad87"],
	["513e4b", "e4c292", "b56b55", "875d64", "a29a85"],
]


static func paint(motif: String, seed: int) -> Array:
	var id := MOTIFS.find(motif)
	if id < 0:
		return []
	var shapes: Array = []
	shapes.append(_shape(0, 0, [0, 0, 1, 0, 1, 1, 0, 1]))
	match motif:
		"heron": _heron(shapes)
		"gables": _gables(shapes)
		"tram": _tram(shapes)
		"pigeon": _pigeon(shapes)
		"leaves": _leaves(shapes)
		"skewer": _skewer(shapes)
	var palette: Array = PALETTES[id]
	var warmth := (float(posmod(seed / 2, 7)) - 3.0) * 0.01
	for shape: Array in shapes:
		var points: PackedVector2Array = shape[2]
		if posmod(seed, 2) == 1:
			for i in points.size():
				points[i].x = 1.0 - points[i].x
		var colour := Color.html(palette[shape[1]])
		shape[1] = Color(colour.r + warmth, colour.g, colour.b - warmth)
		shape[2] = points
	return shapes


static func _shape(layer: int, colour: int, flat: Array) -> Array:
	var points := PackedVector2Array()
	for i in range(0, flat.size(), 2):
		points.append(Vector2(flat[i], flat[i + 1]))
	return [layer, colour, points]


static func _disc(layer: int, colour: int, x: float, y: float, rx: float, ry: float, sides: int) -> Array:
	var points := PackedVector2Array()
	for i in sides:
		var d := Vector2.from_angle(TAU * i / sides)
		points.append(Vector2(x + rx * d.x, y + ry * d.y))
	return [layer, colour, points]


static func _heron(s: Array) -> void:
	s.append(_disc(1, 2, 0.29, 0.72, 0.145, 0.215, 16))
	s.append(_shape(1, 3, [0,0, 1,0, 1,.29, .87,.28, .76,.34, .63,.30, .52,.36, .39,.30, .23,.33, .10,.28, 0,.31]))
	s.append(_shape(2, 4, [0,.11,.17,.14,.25,.12,.38,.15,.48,.13,.60,.17,.73,.15,.90,.18,1,.16,1,.21,.9,.225,.73,.19,.60,.215,.48,.17,.38,.20,.25,.16,.17,.18,0,.15]))
	s.append(_shape(2, 1, [.383,.45,.445,.53,.562,.58,.606,.71,.584,.79,.608,.88,.678,.90,.724,.86,.863,.84,.716,.81,.661,.82,.64,.775,.66,.70,.639,.58,.601,.485,.531,.407,.426,.405,.345,.355,.28,.356,.332,.405]))
	s.append(_shape(3, 1, [.51,.407,.529,.408,.51,.245,.462,.149,.431,.146,.484,.25]))
	s.append(_shape(3, 1, [.548,.414,.566,.432,.581,.29,.63,.20,.617,.18,.555,.277]))
	s.append(_shape(3, 4, [.395,.445,.463,.519,.563,.548,.607,.53,.545,.47,.479,.434]))
	s.append(_disc(3, 0, .683,.855,.010,.016, 8))


static func _gables(s: Array) -> void:
	s.append(_disc(1, 2, .50,.63,.29,.31, 22))
	s.append(_shape(1, 3, [0,0,1,0,1,.21,.74,.26,.43,.22,.19,.26,0,.23]))
	s.append(_shape(2, 1, [.06,.16,.06,.52,.105,.52,.105,.61,.151,.61,.151,.52,.174,.52,.174,.38,.226,.38,.226,.595,.30,.68,.387,.59,.387,.31,.425,.31,.425,.49,.479,.49,.479,.57,.527,.57,.527,.65,.57,.65,.57,.57,.62,.57,.62,.49,.675,.49,.675,.35,.71,.35,.71,.49,.795,.60,.882,.49,.882,.32,.942,.32,.942,.16]))
	for x: float in [.103,.274,.335,.473,.548,.779,.826]:
		s.append(_shape(3, 0, [x,.25,x+.026,.25,x+.026,.38,x,.38]))
	s.append(_shape(3, 4, [.075,.177,.925,.177,.925,.193,.075,.193]))


static func _tram(s: Array) -> void:
	s.append(_disc(1, 1, .68,.74,.15,.225, 20))
	s.append(_shape(1, 3, [0,0,1,0,1,.26,.83,.29,.56,.24,.35,.29,0,.23]))
	s.append(_shape(2, 2, [.095,.27,.075,.34,.075,.56,.126,.65,.819,.65,.895,.60,.925,.515,.925,.28]))
	s.append(_shape(2, 4, [.48,.67,.556,.762,.509,.782,.545,.799,.625,.769,.538,.67]))
	for x: float in [.15,.28,.41,.54,.67,.80]:
		s.append(_shape(3, 0, [x,.40,x+.09,.40,x+.09,.565,x,.565]))
	s.append(_shape(3, 1, [.10,.583,.90,.583,.86,.604,.13,.604]))
	## Cream lower half, the joint between two cars, low bogies on a rail and the wire: a tram, not a bus.
	s.append(_shape(3, 1, [.095,.285,.505,.285,.505,.375,.085,.375]))
	s.append(_shape(3, 1, [.535,.285,.915,.285,.915,.375,.535,.375]))
	s.append(_shape(3, 0, [.512,.275,.528,.275,.528,.575,.512,.575]))
	for x: float in [.18,.42,.70]:
		s.append(_shape(2, 0, [x,.19,x+.14,.19,x+.14,.269,x,.269]))
		for w: float in [.035,.105]:
			s.append(_disc(3, 4, x+w,.19,.026,.042, 10))
	s.append(_shape(2, 4, [0,.125,1,.125,1,.15,0,.15]))
	s.append(_shape(2, 4, [0,.80,1,.80,1,.81,0,.81]))


static func _pigeon(s: Array) -> void:
	s.append(_disc(1, 2, .49,.63,.35,.33, 22))
	s.append(_shape(1, 3, [0,0,1,0,1,.18,.82,.22,.63,.19,.3,.24,0,.19]))
	s.append(_shape(2, 1, [.13,.46,.215,.505,.303,.549,.399,.581,.503,.604,.563,.72,.606,.842,.666,.886,.727,.869,.765,.795,.86,.762,.765,.736,.735,.645,.74,.533,.697,.421,.62,.338,.494,.306,.375,.35,.271,.392,.146,.364,.182,.421]))
	s.append(_shape(3, 1, [.476,.31,.496,.31,.49,.221,.431,.197,.405,.204,.468,.232]))
	s.append(_shape(3, 1, [.563,.31,.58,.32,.59,.235,.642,.204,.633,.186,.571,.222]))
	s.append(_shape(3, 3, [.253,.461,.352,.527,.485,.568,.587,.567,.63,.503,.583,.441,.49,.396,.398,.405,.309,.426]))
	s.append(_shape(3, 4, [.584,.657,.618,.772,.662,.812,.708,.788,.732,.699,.671,.66]))
	s.append(_disc(3, 0, .709,.836,.013,.019, 10))


static func _leaves(s: Array) -> void:
	s.append(_disc(1, 1, .74,.78,.127,.18, 18))
	s.append(_shape(1, 2, [0,0,1,0,1,.32,.83,.31,.69,.39,.54,.44,.40,.40,.25,.47,.13,.51,0,.45]))
	s.append(_shape(2, 3, [0,0,.68,0,.614,.14,.54,.29,.428,.41,.32,.48,.206,.50,.095,.53,.04,.63,
			.052,.54,.023,.48,0,.391]))
	s.append(_shape(2, 4, [.70,0,1,0,1,.53,.89,.61,.81,.58,.744,.51,.692,.426,.66,.34,.59,.25,.631,.14]))
	s.append(_shape(3, 1, [.061,.57,.158,.483,.28,.412,.411,.30,.60,.048,.579,.057,.395,.286,.266,.396,.144,.47]))
	s.append(_shape(3, 0, [.908,.555,.836,.47,.795,.398,.746,.305,.683,.171,.698,.164,.765,.294,.813,.39,.854,.46]))
	s.append(_shape(3, 0, [.221,.378,.176,.416,.131,.426,.149,.403,.186,.383,.247,.357]))
	s.append(_shape(3, 1, [.735,.225,.824,.247,.855,.294,.836,.294,.806,.261,.747,.24]))


static func _skewer(s: Array) -> void:
	s.append(_disc(1, 2, .49,.60,.40,.30, 24))
	s.append(_shape(1, 3, [0,0,1,0,1,.22,.78,.29,.67,.22,.51,.265,.39,.24,.16,.32,0,.26]))
	s.append(_shape(2, 1, [.48,.21,.48,.30,.434,.35,.382,.43,.351,.55,.341,.65,.365,.738,.44,.776,.485,.791,.482,.897,.49,.942,.504,.897,.504,.79,.575,.771,.634,.722,.65,.659,.628,.544,.602,.459,.558,.386,.504,.31,.504,.21]))
	s.append(_shape(3, 2, [.355,.658,.397,.668,.454,.646,.52,.655,.610,.692,.627,.675,.559,.626,.47,.613,.397,.634,.355,.626]))
	s.append(_shape(3, 2, [.364,.551,.437,.561,.494,.533,.55,.552,.612,.576,.601,.535,.555,.509,.497,.496,.439,.525,.376,.52]))
	s.append(_shape(3, 4, [.41,.455,.464,.47,.502,.455,.576,.481,.556,.435,.502,.407,.457,.426]))
	s.append(_shape(3, 0, [.305,.08,.67,.08,.67,.115,.625,.115,.625,.155,.65,.155,.63,.20,.36,.20,.33,.155,.355,.155,.355,.115,.305,.115]))
