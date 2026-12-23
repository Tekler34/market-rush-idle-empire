class_name MarketKit
extends RefCounted

## Mirrors the named assemblies in tools/blender_architecture.py.
const ART := "res://assets/premium/environment/architecture.png"
const GLASS := Rect2(8,8,320,200)
const INSIDE := Rect2(344,8,320,200)
const SHUTTER := Rect2(680,8,320,200)
const CANOPY := Rect2(8,224,320,80)
const LOGO := Rect2(344,224,404,128)
const DOORS := Rect2(8,324,300,140)
const FLOWERS := Rect2(324,370,320,60)
const CART := Rect2(764,224,248,244)
const MAT := Rect2(8,486,320,140)
const TITLE := Rect2(348,484,320,140)
const FRUIT := Rect2(688,488,312,140)
const LANTERN := Rect2(656,362,72,108)
const BORDER := Rect2(328,440,320,32)

static func piece(area: Rect2) -> AtlasTexture:
	var tile := AtlasTexture.new()
	tile.atlas = load(ART)
	tile.region = area
	tile.filter_clip = true
	return tile
