extends SceneTree

## Original small-format enamelwork. Bake once in the editor toolchain, never on mobile.
## Rows follow BayFinish.Style. Three colors for the sign and three for the floor.
const PALETTES := [
	["e38a2f","92431f","ffc068","f0b466","c88142","885333"],
	["52b7dc","20558b","b1ecff","e2f6fa","b5e1eb","6899b3"],
	["89bd47","256132","ffee95","d1e68d","a4c367","588153"],
	["b3688d","60284b","f9b359","dfb58d","c9936c","884d44"],
	["30c2b4","126972","fff088","9bdfd5","6dbfbf","398f9b"],
	["b36b3e","592f27","ffd991","dca576","b0744f","76483a"],
	["649be2","32479d","d6faff","d8e6ff","aec5f3","788fc2"],
	["6966b4","302c66","9fefff","8584a9","696e90","45435f"],
	["7e92a8","354258","ffe47d","a4a8ae","808896","4c5565"],
	["31aa89","125755","ffe381","5aa795","348474","1b615a"]
]
const CELL := Vector2i(208,172)
const PATH := "res://assets/premium/interior/bays.png"

func material(index: int) -> String:
	var art := ""
	match index:
		0, 5:
			for i in range(5):
				var y := 11+i*17
				art += '<path stroke="#f" stroke-width="1.5" d="M11 %d h186 m-186 1.8 h186"/>' % y
				for x in range(22+((i*31)%56),193,61):
					art += '<path stroke="#f" d="M%d %d v17"/><path stroke="#fff8cc" stroke-opacity=".6" d="M%d %d q8 -2 20 0 t25 0"/>' % [x,y,mini(x,147),y+7]
			art += '<path fill="none" stroke="#fff2be" stroke-width="2" d="M18 88 q21 -8 34 0 M150 88 q15 -8 37 0"/>'
		1, 2, 6:
			for i in range(4):
				for j in range(8):
					var x := 12+j*23
					var y := 12+i*21
					var tone := "#d" if (i+j)%2==0 else "#e"
					art += '<rect x="%d" y="%d" width="22" height="20" rx="2" fill="%s"/>' % [x,y,tone]
					if index==1:
						art += '<path fill="#fffefd" d="M%d %d l4 -4 4 4 -4 4z"/>' % [x+7,y+10]
			for x in [26,180]:
				if index==2:
					art += '<path fill="#f" d="M%d 90 q0 -15 12 -17 q1 12 -12 17 q-12 -2 -10 -13 q9 0 10 13"/>' % x
				elif index==6:
					art += '<path stroke="#ffffff" stroke-width="3" d="M%d 72 v20 m-9 -15 l18 10 m-18 0 l18 -10"/>' % x
		3:
			for i in range(6):
				for j in range(3):
					art += '<rect x="%d" y="%d" width="28" height="25" rx="4" fill="#e" stroke="#f" stroke-width="2"/>' % [15+i*30,14+j*27]
			art += '<path stroke="#c" stroke-width="4" d="M16 18 h176 M16 90 h176"/>'
		4:
			for i in range(6):
				art += '<path fill="none" stroke="#d" stroke-width="5" d="M12 %d q12 -9 23 0 t23 0 t23 0 t23 0 t23 0 t23 0 t23 0 t23 0"/>' % [19+i*14]
		7:
			for x in [0,208]:
				art += '<g transform="translate(%d 0) scale(%d 1)" stroke="#c" stroke-width="2" fill="none"><path d="M18 18 v52 l14 14 h22 M32 16 v46 l12 12 h28"/><circle cx="58" cy="84" r="4"/><circle cx="76" cy="74" r="4"/></g>' % [x,1 if x==0 else -1]
		8:
			for x in range(20,192,14):
				art += '<rect x="%d" y="16" width="7" height="75" rx="3" fill="#f" stroke="#d"/>' % x
			for y in [8,87]:
				art += '<path fill="#f" d="M10 %d h188 v13 h-188z"/>' % y
				for x in range(13,186,21):
					art += '<path fill="#c" d="M%d %d h10 l-7 12 h-10z"/>' % [x+5,y]
		9:
			for x in range(15,196,7):
				art += '<path stroke="#f" stroke-width="2" d="M%d 13 v82"/>' % x
			art += '<rect x="12" y="12" width="184" height="84" rx="9" fill="none" stroke="#ffe7a6" stroke-width="2"/>'
			for x in [24,171]:
				art += '<path fill="none" stroke="#fff6bd" stroke-width="4" d="M%d 87 l6 -7 6 7"/>' % x
	return art

func fittings(i: int) -> String:
	if i==9:
		return """<rect x="3" y="2" width="68" height="50" rx="15" fill="url(#gloss9)" stroke="url(#trim9)" stroke-width="4"/>
		<path d="M14 10 H60" stroke="#d4f9dc" stroke-width="2"/>
		<rect x="82" y="5" width="116" height="42" rx="7" fill="#354052" stroke="#91a6b6" stroke-width="3"/>
		<path d="M95 16 l10 10 -10 10 M112 16 l10 10 -10 10 M185 16 l-10 10 10 10 M168 16 l-10 10 10 10" fill="none" stroke="#ffd15f" stroke-width="6"/>
		<path d="M128 19 l12 -6 12 6 v14 l-12 6 -12 -6z" fill="#ffdc86"/>
		<path d="M128 19 l12 6 12 -6 M140 25 v14" stroke="#784025" stroke-width="2" fill="none"/>"""
	var badges := [
		'<path fill="#fff5dc" d="M20 8 h10 v7 l5 7 v18 H15 V22 l5 -7z"/><path fill="#508fc2" d="M15 23 h20 v12 H15z"/><path fill="#fff" d="M25 25 q7 8 0 8 q-7 0 0 -8"/>',
		'<ellipse cx="18" cy="21" rx="11" ry="14" fill="#e5ad6d"/><ellipse cx="30" cy="27" rx="13" ry="15" fill="#fff7d7"/><circle cx="30" cy="28" r="8" fill="#f59b26"/>',
		'<path d="M25 6 C3 32 13 41 25 41 S47 32 25 6" fill="#ddfcff"/><path d="M21 22 Q14 30 21 34" stroke="#40a4e5" stroke-width="4" fill="none"/>',
		'<circle cx="25" cy="27" r="15" fill="#ff9923" stroke="#fff6cd" stroke-width="3"/><path d="M25 12 v30 M12 19 l26 16 M12 35 l26 -16" stroke="#fff6cd" stroke-width="2"/><path d="M24 12 Q28 2 40 6 Q35 15 24 12" fill="#a8ee6a"/>'
	]
	var colors := ["3875ac","8c4e2e","1d77a1","177e71"]
	var result := ""
	for j in range(4):
		result += '<g transform="translate(%d 2)"><circle cx="25" cy="25" r="24" fill="#23394b"/><circle cx="25" cy="24" r="21" fill="#%s" stroke="url(#trim8)" stroke-width="3"/>%s</g>' % [j*51,colors[j],badges[j]]
	return result

func cell(i: int) -> String:
	var shape := """<defs>
	<linearGradient id="gloss@" x2="0" y2="1"><stop stop-color="#a"/><stop offset=".55" stop-color="#b"/><stop offset="1" stop-color="#b"/></linearGradient>
	<linearGradient id="trim@" x2="0" y2="1"><stop stop-color="#fffce5"/><stop offset=".25" stop-color="#c"/><stop offset=".65" stop-color="#fff5ce"/><stop offset="1" stop-color="#bb7f42"/></linearGradient>
	<linearGradient id="wash@" x2=".3" y2="1"><stop stop-color="#fff6dc" stop-opacity=".35"/><stop offset="1" stop-color="#fffadf" stop-opacity="0"/></linearGradient>
	</defs>
	<rect x="3" y="5" width="202" height="102" rx="14" fill="#493323" opacity=".25"/>
	<rect x="3" y="3" width="202" height="101" rx="14" fill="#f"/>
	<rect x="5" y="5" width="198" height="96" rx="12" fill="#e" stroke="#fff6dc" stroke-width="2"/>
	{surface}
	<rect x="5" y="5" width="198" height="96" rx="12" fill="url(#wash@)"/>
	<g transform="translate(2 114)">
	<rect x="2" y="3" width="200" height="50" rx="17" fill="#483226"/>
	<rect x="3" y="1" width="198" height="49" rx="16" fill="url(#trim@)"/>
	<rect x="7" y="5" width="190" height="41" rx="13" fill="url(#gloss@)" stroke="#b" stroke-width="2"/>
	<path d="M14 10 H190" stroke="#fff5c6" stroke-opacity=".5" stroke-width="2"/>
	<circle cx="186" cy="26" r="4" fill="#b"/><circle cx="186" cy="25" r="3" fill="#c"/>
	</g>""".replace("{surface}",material(i)).replace("@",str(i))
	if i>=8: shape = shape.left(shape.find('<rect x="2" y="3"'))+fittings(i)+"</g>"
	for j in range(6):
		shape = shape.replace("#"+String.chr(97+j)+'"',"#"+PALETTES[i][j]+'"')
	return '<g transform="translate(%d %d)">' % [i%5*CELL.x,floori(i/5.0)*CELL.y] + shape + "</g>"

func _initialize() -> void:
	var size := CELL*Vector2i(5,2)
	var svg := '<svg width="%d" height="%d" xmlns="http://www.w3.org/2000/svg">' % [size.x,size.y]
	for i in PALETTES.size(): svg += cell(i)
	var sheet := Image.new()
	var error := sheet.load_svg_from_string(svg+"</svg>",3.0)
	if error==OK:
		sheet.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
		sheet.fix_alpha_edges()
		error = sheet.save_png(PATH)
	if error!=OK: push_error(error_string(error))
	quit(error)
