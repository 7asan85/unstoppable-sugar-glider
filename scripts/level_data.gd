extends RefCounted
class_name CanopyLevels

static func all() -> Array[Dictionary]:
	return [
		{"name":"Dawn Canopy","subtitle":"Learn to leap, cling and glide","theme":Color(0.18,0.48,0.27),"length":48.0,"platforms":9,"hazards":2,"thermals":1,"nectar":8,"wind":0.0,"kind":"dew"},
		{"name":"Giant Pitcher Swamp","subtitle":"Ride the warm updrafts","theme":Color(0.12,0.39,0.34),"length":54.0,"platforms":10,"hazards":4,"thermals":3,"nectar":10,"wind":0.3,"kind":"pitcher"},
		{"name":"Strangling Vine Maze","subtitle":"Outrun the thorny vines","theme":Color(0.20,0.34,0.19),"length":58.0,"platforms":12,"hazards":5,"thermals":1,"nectar":9,"wind":0.4,"kind":"chase"},
		{"name":"Crushing Trap Valley","subtitle":"Read the rhythm of the jaws","theme":Color(0.42,0.29,0.16),"length":56.0,"platforms":11,"hazards":6,"thermals":2,"nectar":10,"wind":0.8,"kind":"flytrap"},
		{"name":"Luminous Spore Jungle","subtitle":"Light the hidden dangers","theme":Color(0.16,0.19,0.38),"length":58.0,"platforms":11,"hazards":5,"thermals":2,"nectar":12,"wind":0.2,"kind":"spore"},
		{"name":"Pollen Storm","subtitle":"Dive through the crosswinds","theme":Color(0.48,0.37,0.18),"length":62.0,"platforms":12,"hazards":7,"thermals":2,"nectar":12,"wind":1.4,"kind":"storm"},
		{"name":"Rising Roots Peak","subtitle":"Climb above the rising roots","theme":Color(0.27,0.36,0.20),"length":64.0,"platforms":13,"hazards":6,"thermals":3,"nectar":12,"wind":0.5,"kind":"roots"},
		{"name":"Toxic Bloom Greenhouse","subtitle":"Dash through poisonous clouds","theme":Color(0.39,0.20,0.31),"length":62.0,"platforms":12,"hazards":8,"thermals":2,"nectar":15,"wind":0.7,"kind":"toxic"},
		{"name":"Dark Heart of the Forest","subtitle":"Combine every flight skill","theme":Color(0.10,0.15,0.20),"length":72.0,"platforms":15,"hazards":10,"thermals":4,"nectar":16,"wind":1.0,"kind":"gauntlet"},
		{"name":"Throne of the Mother Tree","subtitle":"Strike the glowing heart and escape","theme":Color(0.30,0.12,0.17),"length":70.0,"platforms":13,"hazards":8,"thermals":4,"nectar":18,"wind":0.6,"kind":"boss"}
	]
