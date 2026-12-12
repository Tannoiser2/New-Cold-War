## Il tabellone: la mappa originale con sopra le pedine. Si sposta trascinando (mouse o un dito),
## si ingrandisce con la rotella o pizzicando con due dita; un doppio tocco riporta alla vista intera.
class_name Mappa
extends Control

signal paese_scelto(id: String)
signal paese_sotto(id: String)

const PA := Dati.PAESI
const POT := Dati.POTENZE
const DIM := DatiGen.MAPPA_DIM
const ORD_REG := ["EU", "US", "RU", "CN"]  # ordine delle bandiere nei riquadri delle regioni

var mo: Motore
var s: Dictionary = {}
var tex_mappa: Texture2D
var pezzi := {}
var zoom := 0.4
var centro := Vector2(2048, 1360)
var evidenziati := {}   # id -> true: paesi fra cui si può scegliere
var scelto := ""
var lampeggi := {}      # id -> secondi rimasti
var tempo := 0.0
var font: Font
var font_b: Font

var _tocchi := {}
var tocco := ToccoMappa.new()
var _dist0 := 0.0
var _zoom0 := 1.0
var _trascina := false
var _mosso := 0.0
var _premuto := Vector2.ZERO
var _ult_tocco := 0.0

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	tex_mappa = load("res://assets/mappa/mappa.webp")
	var d := DirAccess.open("res://assets/pezzi")
	if d != null:
		for f in d.get_files():
			var nome := f.replace(".import", "").replace(".remap", "")
			if nome.ends_with(".png") and not pezzi.has(nome.get_basename()):
				pezzi[nome.get_basename()] = load("res://assets/pezzi/" + nome)
	resized.connect(vista_intera)

func zoom_min() -> float:
	return min(size.x / DIM.x, size.y / DIM.y) * 0.98

func vista_intera() -> void:
	zoom = zoom_min()
	centro = DIM / 2.0
	queue_redraw()

func _limita() -> void:
	zoom = clampf(zoom, zoom_min(), 2.2)
	var mezzo := size / zoom / 2.0
	centro.x = clampf(centro.x, min(mezzo.x, DIM.x / 2.0), max(DIM.x - mezzo.x, DIM.x / 2.0))
	centro.y = clampf(centro.y, min(mezzo.y, DIM.y / 2.0), max(DIM.y - mezzo.y, DIM.y / 2.0))

func a_schermo(p: Vector2) -> Vector2:
	return (p - centro) * zoom + size / 2.0

func a_mappa(p: Vector2) -> Vector2:
	return (p - size / 2.0) / zoom + centro

func _zoom_su(punto: Vector2, fattore: float) -> void:
	var prima := a_mappa(punto)
	zoom *= fattore
	_limita()
	centro += prima - a_mappa(punto)
	_limita()
	queue_redraw()

## Porta un paese al centro (se la vista è ingrandita)
func mostra_paese(id: String) -> void:
	if zoom > zoom_min() * 1.15:
		centro = _pp(id)
		_limita()
		queue_redraw()

func _pp(id: String) -> Vector2:
	var a: Array = DatiGen.PAESI[id]
	return Vector2(a[0], a[1])

func _v(a: Array) -> Vector2:
	return Vector2(a[0], a[1])

func paese_a(pm: Vector2) -> String:
	var meglio := ""
	var md := 42.0
	for id in DatiGen.PAESI:
		var d := _pp(id).distance_to(pm)
		if d < md:
			md = d
			meglio = id
	return meglio

func _gui_input(ev: InputEvent) -> void:
	# dita (iPad): un dito sposta, due dita pizzicano; dopo un gesto a due dita il dito rimasto non sposta
	# la mappa finché non si alzano tutte le dita
	var g := tocco.evento(ev)
	if not g.is_empty():
		if g["clic"]:
			_clic(g["centro"])
		if g["sposta"] != Vector2.ZERO or g["zoom"] != 1.0:
			# il punto della mappa sotto le dita resta sotto le dita
			var prima := a_mappa(g["centro"] - g["sposta"])
			zoom *= g["zoom"]
			_limita()
			centro += prima - a_mappa(g["centro"])
			_limita()
			queue_redraw()
		accept_event()
		return
	# eventi del mouse simulati dal tocco: il tocco è già gestito sopra
	if ToccoMappa.mouse_finto(ev):
		accept_event()
		return
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
			_zoom_su(ev.position, 1.12)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
			_zoom_su(ev.position, 1.0 / 1.12)
		elif ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_trascina = true
				_mosso = 0.0
				_premuto = ev.position
			else:
				_trascina = false
				if _mosso < 12.0 and _tocchi.size() < 2:
					_clic(ev.position)
		accept_event()
	elif ev is InputEventMouseMotion:
		if _trascina and _tocchi.size() < 2:
			centro -= ev.relative / zoom
			_mosso += ev.relative.length()
			_limita()
			queue_redraw()
		else:
			paese_sotto.emit(paese_a(a_mappa(ev.position)))
	elif ev is InputEventMagnifyGesture:
		_zoom_su(ev.position, ev.factor)
	elif ev is InputEventPanGesture:
		centro += ev.delta * 12.0 / zoom
		_limita()
		queue_redraw()

## Clic (o tocco semplice): sceglie il paese; un doppio tocco fuori dai paesi ingrandisce o torna alla vista intera.
func _clic(pos: Vector2) -> void:
	var ora := Time.get_ticks_msec() / 1000.0
	var id := paese_a(a_mappa(pos))
	if id != "":
		paese_scelto.emit(id)
	elif ora - _ult_tocco < 0.35:
		if zoom > zoom_min() * 1.2:
			vista_intera()
		else:
			_zoom_su(pos, 2.4)
	_ult_tocco = ora

func _process(dt: float) -> void:
	tempo += dt
	var ridisegna := not evidenziati.is_empty()
	for id in lampeggi.keys():
		lampeggi[id] -= dt
		ridisegna = true
		if lampeggi[id] <= 0.0:
			lampeggi.erase(id)
	if ridisegna:
		queue_redraw()

func _pezzo(nome: String, pm: Vector2, lato: float, alfa := 1.0) -> void:
	if not pezzi.has(nome):
		return
	var t: Texture2D = pezzi[nome]
	var dim := Vector2(lato, lato * t.get_height() / t.get_width()) * zoom
	draw_texture_rect(t, Rect2(a_schermo(pm) - dim / 2.0, dim), false, Color(1, 1, 1, alfa))

func _testo(pm: Vector2, t: String, dim: float, col := Color.WHITE, f: Font = null) -> void:
	var ff := f if f != null else font_b
	if ff == null:
		return
	var px := int(max(8.0, dim * zoom))
	var w := ff.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var p := a_schermo(pm) + Vector2(-w / 2.0, px * 0.36)
	draw_string_outline(ff, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, max(2, int(px / 6.0)), Color(0.04, 0.07, 0.12, 0.9))
	draw_string(ff, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.1, 0.17))
	draw_texture_rect(tex_mappa, Rect2(a_schermo(Vector2.ZERO), DIM * zoom), false)
	if s.is_empty():
		return
	# sottoregioni
	for id in DatiGen.SUB:
		var pm := _v(DatiGen.SUB[id])
		if s.sub.has(id):
			_pezzo("sub_presa", pm, 196.0)
			_pezzo("ctrl_" + str(s.sub[id]), pm + Vector2(0, 24), 34.0)
		else:
			_pezzo("sub_" + id, pm, 196.0)
	# lucchetti
	for k in DatiGen.LUCCHETTI:
		var reg: String = k.get_slice("_", 0)
		var p: String = k.get_slice("_", 1)
		if not s.acc[p][reg]:
			_pezzo("lucch_%s%d" % [p, Dati.LUCCHETTI[k]], _v(DatiGen.LUCCHETTI[k]), 50.0)
	# eventi permanenti
	for k in DatiGen.EVENTI:
		if s.perm.has(k):
			_pezzo("ev_" + k, _v(DatiGen.EVENTI[k]), 64.0)
	if s.perm.has("pace"):
		_pezzo("ev_pace", _v(DatiGen.REGIONI[s.perm.pace.reg][0]) + Vector2(-70, 0), 60.0)
	# modificatori di PV nelle regioni
	for reg in DatiGen.REGIONI:
		for k in 4:
			var m: int = mo.mod_reg(s, reg, ORD_REG[k])
			if m != 0:
				var pm := _v(DatiGen.REGIONI[reg][k]) + Vector2(0, -34)
				_pezzo("mod_piu" if m > 0 else "mod_meno", pm, 34.0)
				if abs(m) > 1:
					_testo(pm + Vector2(22, -10), str(abs(m)), 22.0)
	# paesi
	var puls := 0.5 + 0.5 * sin(tempo * 5.0)
	for id in DatiGen.PAESI:
		var pm := _pp(id)
		var c: String = s.ctrl.get(id, "")
		if lampeggi.has(id):
			draw_circle(a_schermo(pm), (40.0 + 14.0 * puls) * zoom, Color(1, 1, 1, 0.55 * min(1.0, lampeggi[id])))
		if c != "":
			_pezzo("ctrl_" + c, pm, 50.0)
		if s.stab.has(id):
			var tk: Dictionary = s.stab[id]
			var ps := pm + Vector2(25, -24)
			_pezzo("stab_" + str(tk.b), ps, 30.0)
			_testo(ps, "S" if tk.t == "S" else "D", 20.0)
		elif mo.dest_perm(s, id):
			var ps := pm + Vector2(25, -24)
			_pezzo("stab_R", ps, 30.0, 0.75)
			_testo(ps, "D", 20.0)
		if int(s.modp.get(id, 0)) > 0:
			_pezzo("mod_meno", pm + Vector2(-25, -24), 30.0)
		if evidenziati.has(id):
			draw_arc(a_schermo(pm), (36.0 + 5.0 * puls) * zoom, 0, TAU, 40, Color(1.0, 0.62, 0.25, 0.75 + 0.25 * puls), max(2.0, 6.0 * zoom), true)
		if id == scelto:
			draw_arc(a_schermo(pm), 44.0 * zoom, 0, TAU, 40, Color(1, 1, 1, 0.95), max(2.0, 5.0 * zoom), true)
	# tracciato dei turni
	if int(s.turno) >= 1:
		_pezzo("turno", _v(DatiGen.TURNI[int(s.turno) - 1]) + Vector2(0, -4), 52.0)
	# prestigio
	var per_casella := {}
	for p in POT:
		var k: int = int(s.prest[p]) + 5
		per_casella[k] = per_casella.get(k, [])
		per_casella[k].append(p)
	for k in per_casella:
		var l: Array = per_casella[k]
		for j in l.size():
			_pezzo("prest_" + str(l[j]), _v(DatiGen.PRESTIGIO[k]) + Vector2((j - (l.size() - 1) / 2.0) * 30.0, j * 5.0), 40.0)
	# media
	_pezzo("media", _v(DatiGen.MEDIA[5 + int(s.media)]), 46.0)
	for p in POT:
		if int(s.mris[p]) != 0:
			_pezzo(("mris_" if int(s.mris[p]) > 0 else "mneg_") + p, _v(DatiGen.MRIS[p]), 40.0)
		if int(s.opris[p]) != 0:
			_pezzo(("op_" if int(s.opris[p]) > 0 else "opneg_") + p, _v(DatiGen.OPRIS[p]), 40.0)
	# punti vittoria (sul bordo)
	var per_pv := {}
	for p in POT:
		var k: int = int(s.pv[p]) % 100
		per_pv[k] = per_pv.get(k, [])
		per_pv[k].append(p)
	for k in per_pv:
		var l: Array = per_pv[k]
		var base := _v(DatiGen.PV[k])
		var dentro := (DIM / 2.0 - base).normalized()
		var dir := Vector2(1, 0) if abs(dentro.y) > abs(dentro.x) else Vector2(0, 1)
		for j in l.size():
			var pm := base + dir * ((j - (l.size() - 1) / 2.0) * 30.0)
			if abs(dentro.y) > abs(dentro.x):
				pm.y += (-34.0 if dentro.y < 0 else 30.0) * 0.0
			_pezzo(("cento_" if int(s.pv[l[j]]) >= 100 else "pv_") + str(l[j]), pm, 42.0)
