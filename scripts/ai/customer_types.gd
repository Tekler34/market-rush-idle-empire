class_name CustomerTypes
extends RefCounted

# Weight, min/max budget bonus, speed, patience, maximum basket, favorite, portrait tint, badge, reaction.
const DATA := {
	"regular":[60,0,20,150,62,2,"","#ffffff","","♥"],
	"impatient":[9,2,13,181,39,1,"water","#ffe7dc","!","✓"],
	"bargain":[9,0,7,147,70,2,"bread","#dbf0dc","%","%"],
	"vip":[3,24,55,149,77,3,"coffee","#f4dcff","♛","★"],
	"millionaire":[1,150,500,142,110,6,"electronics","#ffedce","◆","♦"],
	"influencer":[2,15,40,164,72,3,"juice","#ffdbdf","@","♥"],
	"bulk":[6,40,85,136,87,5,"milk","#e0e7ff","×","+"],
	"mischief":[4,1,16,173,52,2,"chocolate","#d8ffeb","~","♪"],
	"confused":[5,0,20,132,84,2,"eggs","#fff4d0","?","!"],
	"golden":[0.45,55,120,163,92,4,"fruit","#ffdc82","★","★"]
}
const RARE := ["vip","millionaire","influencer","golden"]

static func choose(rng: RandomNumberGenerator, rep: int) -> String:
	var weight := 0.0
	var result := "regular"
	for id: String in DATA:
		var value := float(DATA[id][0]) * (1.0 + maxf(0,rep-65)/70.0 if id == "vip" else 1.0)
		weight += value
		if rng.randf()*weight < value: result = id
	return result
