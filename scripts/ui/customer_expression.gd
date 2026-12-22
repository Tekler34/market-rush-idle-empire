class_name CustomerExpression
extends RefCounted

## Column order is fixed by tools/blender_reactions.py, independent of spawn weights.
const ART := "res://assets/premium/hud/expressions.png"
# Cell, peak lean (radians), half waves, accent duration.
const PROFILES := {
	"regular": [0, 0.057, 1, 0.52],
	"impatient": [1, -0.066, 2, 0.32],
	"bargain": [2, 0.076, 1, 0.38],
	"vip": [3, -0.046, 1, 0.72],
	"millionaire": [4, 0.065, 1, 0.68],
	"influencer": [5, 0.086, 2, 0.64],
	"bulk": [6, -0.048, 2, 0.56],
	"mischief": [7, -0.085, 3, 0.61],
	"confused": [8, 0.078, 2, 0.79],
	"golden": [9, 0.072, 3, 0.77]
}

static func cell(id: String) -> Rect2:
	var index: int = PROFILES[id][0]
	return Rect2(128*(index%5),128*floori(index/5.0),128,128)

static func lean(id: String, age: float) -> float:
	var profile: Array = PROFILES[id]
	var phase := age/float(profile[3])
	if phase<=0 or phase>=1: return 0.0
	return float(profile[1])*sin(PI*phase)*sin(PI*phase*int(profile[2]))
