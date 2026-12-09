class_name ShopRules
extends RefCounted

# XP is awarded per completed receipt. Each threshold is the XP at a new level.
const LEVEL_XP := [0, 12, 36, 55, 105, 185, 300, 500]
const ROLES := {"cashier": 285, "stocker": 115, "warehouse": 140, "manager": 260}
const ROLE_LEVEL := {"cashier": 3, "stocker": 3, "warehouse": 4, "manager": 5}
const UPGRADES := {"stride": 45, "carry": 35, "shelf": 55, "scan": 55, "staff_stride": 70, "efficiency": 80, "traffic": 85, "depot": 60}
const WINGS := [["bread", "milk"], ["fruit", "eggs"], ["vegetables", "water", "chocolate"], ["juice", "coffee"], ["frozen", "electronics"]]
const WING_LEVEL := [1, 4, 5, 6, 7]
const WING_COST := [0, 500, 650, 980, 1600]
const MAX_UPGRADE := 4
const MAX_SKILL := 3
const FLOAT_CASH := 16

static func lane_head(wing: int) -> Vector2:
	# The last two lanes meet on the same front concourse.
	var local_x := 108 if wing == 4 else (594 if wing == 3 else 510)
	return DepartmentLayout.origin(wing) + Vector2(local_x,603)

static func queue_spot(wing: int, slot: int) -> Vector2:
	var direction := 1 if wing == 4 else -1
	return lane_head(wing) + Vector2(direction*51*(slot%8),34*mini(1,floori(slot/8.0)))

static func level_for(xp: int) -> int:
	var result := 1
	while result < LEVEL_XP.size() and xp >= int(LEVEL_XP[result]):
		result += 1
	return result

static func wing_for(id: String) -> int:
	for i in range(WINGS.size()):
		if WINGS[i].has(id):
			return i
	return -1
