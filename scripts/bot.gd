## I bot ufficiali del regolamento (capitolo 6): decidono seguendo il diagramma di flusso,
## le tabelle di priorità e la tabella di interpretazione delle carte.
class_name Bot
extends RefCounted

const PA := Dati.PAESI
const BL := Dati.BLOCCO
const CA := Carte.C
var mo: Motore

## Ordini particolari della tabella di interpretazione (carta -> paesi in ordine di preferenza)
const ORDINI := {
	2: ["malaysia", "thailand", "laos", "cambodia", "myanmar"],
	6: ["indonesia", "malaysia", "thailand", "laos", "cambodia", "myanmar"],
	25: ["uruguay", "paraguay", "peru", "ecuador", "bolivia"],
	114: ["dominicana", "costarica", "haiti", "guatemala", "salvador", "honduras", "uruguay", "paraguay", "peru", "ecuador", "bolivia"],
	119: ["indonesia", "vietnam", "philippines", "malaysia", "thailand"],
	131: ["uruguay", "peru", "paraguay", "ecuador", "bolivia"],
}

func _init(m: Motore) -> void:
	mo = m

func decidi(s: Dictionary) -> int:
	var a: Dictionary = s.att
	match a.tipo:
		"op":
			return _op(s, a)
		"veto":
			return _veto(s, a)
		"paese":
			return _paese(s, a)
		"potenza":
			return _potenza(s, a)
		"ev_scelta":
			return _ev_scelta(s, a)
		"media_bonus":
			return _media_bonus(s, a)
		"paga":
			return _paga(s, a)
	return 0

# ---------------------------------------------------------------- utilità
## Posizione del paese nelle priorità del bot (più basso = prima)
func rango(p: String, id: String) -> int:
	var regs: Array = Dati.BOT_REG[p]
	var k: int = regs.find(PA[id].reg)
	if k < 0:
		return 900 + (3 - int(PA[id].t)) * 10
	var pos: int = Dati.BOT_ORD[p][regs[k]].find(id)
	return k * 100 + (pos if pos >= 0 else 90)

func _regioni_da_fare(s: Dictionary, p: String) -> Array:
	return Dati.BOT_REG[p].filter(func(r): return not mo.rinforzato(s, p, r))

# ---------------------------------------------------------------- punti operazione: il diagramma di flusso
func _op(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var opz: Array = a.opz
	var fr: Dictionary = s.pila.back()
	var libero: bool = fr.vinc.get("libero", false)
	var n: int = int(fr.n)
	var per := {}
	for i in opz.size():
		per[str(opz[i].a) + ":" + str(opz[i].get("paese", ""))] = i
		if opz[i].a == "golpe":
			return i  # completa il colpo di stato cominciato
	var da_fare := _regioni_da_fare(s, p)
	for reg in da_fare:
		var tab: Array = Dati.BOT_ORD[p][reg]
		# 1. controllo nei paesi non controllati
		for id in tab:
			if per.has("ctrl:" + id):
				return per["ctrl:" + id]
		# 2. eliminare il controllo dei rivali: A colpo di stato, B togliere il controllo,
		#    C destabilizzare chi non ha segnalini, D togliere la stabilità
		for id in tab:
			if per.has("via:" + id) and _attaccabile(s, p, id, fr) and _golpe_fattibile(s, p, id, fr):
				return per["via:" + id]
		for id in tab:
			if per.has("via:" + id) and _attaccabile(s, p, id, fr):
				return per["via:" + id]
		for id in tab:
			if per.has("destab:" + id) and mo.ctrl(s, id) != "" and _attaccabile(s, p, id, fr):
				return per["destab:" + id]
		for id in tab:
			var c := mo.ctrl(s, id)
			if per.has("togli:" + id) and c != "" and BL[c] != BL[p] and _attaccabile(s, p, id, fr):
				return per["togli:" + id]
	if not libero:
		# punti di un evento fuori dalle tre regioni (o con controllo già rinforzato): si segue l'elenco della carta
		for az in ["ctrl", "via"]:
			for i in opz.size():
				if opz[i].a == az and (az == "ctrl" or (mo.ctrl(s, opz[i].paese) != Dati.ALLEATO[p])):
					return i
	else:
		# 4. riserva OP
		var ultimo: bool = int(s.round) == 3 and int(s.turno) in [3, 6, 9]
		if per.has("opris:") and (not ultimo or int(s.opris[p]) < 0):
			return per["opris:"]
		# 5. prestigio (non al turno 9)
		if per.has("prest:") and int(s.turno) != 9:
			return per["prest:"]
		# 6. media
		if per.has("media:"):
			return per["media:"]
		if per.has("mris:"):
			return per["mris:"]
	# 7. segnalini stabilità sui propri paesi
	var ord: Array = da_fare.duplicate()
	for r in Dati.BOT_REG[p]:
		if not (r in ord):
			ord.append(r)
	for az in ["togli", "stab"]:
		for reg in ord:
			for id in Dati.BOT_ORD[p][reg]:
				if per.has(az + ":" + id) and mo.ctrl(s, id) == p:
					return per[az + ":" + id]
	return opz.size() - 1

## Regola 6.5: un bot attacca un altro bot una sola volta per regione e per turno (con le carte giocate per OP)
func _attaccabile(s: Dictionary, p: String, id: String, fr: Dictionary) -> bool:
	var c := mo.ctrl(s, id)
	if c == "" or not fr.carta:
		return true
	if mo.e_bot(s, c) and s.attacchi.has(p + str(PA[id].reg)) and not fr.tolti.has(id):
		return false
	return true

func _golpe_fattibile(s: Dictionary, p: String, id: String, fr: Dictionary) -> bool:
	if int(s.colpi[p]) <= 0:
		return false
	var cp := mo.costo_pos(s, p, id)
	var base := mo.stab(s, id, BL[p])
	var tk = s.stab.get(id)
	var destab: bool = (cp[1] and tk != null and tk.t == "D") or (mo.dest_perm(s, id) and BL[p] == "R")
	if not (base <= 2 or (base == 3 and mo.orbita(s, id) != "" and destab)):
		return false
	var o := mo.orbita(s, id)
	var secondo: int = min(PA[id].sb, PA[id].sr) if (o != "" and BL[o] != BL[p]) else base
	return int(cp[0]) + secondo <= int(fr.n)

# ---------------------------------------------------------------- veto
func _veto(s: Dictionary, a: Dictionary) -> int:
	var q: String = a.p
	var fr: Dictionary = s.pila.back()
	var c: int = int(fr.e.c)
	var d: Dictionary = CA[c]
	var scelta := 0
	if d.p == q and d.k == "neg":
		# prima il veto del primo decennio, poi il più piccolo che basta
		var meglio := 99
		for i in range(1, a.opz.size()):
			var v = a.opz[i].v
			if str(v) == "X" and q == "US":
				return i
			if str(v) != "X" and str(v) != "P" and int(v) < meglio:
				meglio = int(v)
				scelta = i
	elif q == "RU" and d.p == "US" and c in [29, 30, 32] and mo.decennio(s) == 1:
		# il bot russo usa il veto del primo decennio sulla prima fra Mubarak, Monarchie del Golfo e Guerra del Golfo
		var gia := {29: ["egypt"], 30: ["arabia", "golfo"], 32: ["iraq"]}
		var tutti_usa := true
		for id in gia[c]:
			if mo.ctrl(s, id) != "US":
				tutti_usa = false
		if not tutti_usa:
			for i in range(1, a.opz.size()):
				if str(a.opz[i].v) == "X":
					return i
	return scelta

# ---------------------------------------------------------------- scelte degli eventi
func _paese(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var fr: Dictionary = s.pila.back()
	var c: int = int(fr.get("c", 0))
	var opz: Array = a.opz
	if ORDINI.has(c):
		for id in ORDINI[c]:
			for i in opz.size():
				if opz[i].paese == id:
					return i
	var meglio := 0
	var mv := -1e9
	for i in opz.size():
		var id: String = opz[i].paese
		var cc := mo.ctrl(s, id)
		var v := -float(rango(p, id)) * 0.01
		match opz[i].az:
			"ctrl", "pos":
				v += mo.pv_paese(s, id, p) * 2.0 + (3.0 if PA[id].reg in Dati.BOT_REG[p] else 0.0)
				if c == 14:
					v += mo.stab(s, id, BL[p]) * 3.0
				if c == 25 and cc == "":
					v += 5.0 + mo.stab(s, id, BL[p])
				if cc != "" and BL[cc] != BL[p]:
					v += 1.0
				if cc == Dati.ALLEATO[p]:
					v -= 4.0
			"libera":
				if cc == p:
					v -= 20.0 + mo.pv_paese(s, id, p)
				elif cc == Dati.ALLEATO[p]:
					v -= 8.0
				else:
					v += mo.pv_paese(s, id, cc) * 2.0 + (3.0 if PA[id].reg in Dati.BOT_REG[p] else 0.0)
			"destab":
				v += (2.0 if cc != "" else 0.0) + int(PA[id].t) + (3.0 if PA[id].reg in Dati.BOT_REG[p] else 0.0)
			"stab":
				v += (4.0 if cc == p else 0.0) + int(PA[id].t)
			"alq":
				v += -10.0 if cc == p else 5.0
		if v > mv:
			mv = v
			meglio = i
	return meglio

func _potenza(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var fr: Dictionary = s.pila.back()
	var meglio := 0
	var mv := -1e9
	for i in a.opz.size():
		var q: String = a.opz[i].q
		var v := 0.0
		match fr.az:
			"pv1":  # carenza di materie prime: i due con meno PV
				v = -float(s.pv[q])
			_:
				v = float(s.pv[q]) + (10.0 if BL[q] != BL[p] else 0.0)
		if v > mv:
			mv = v
			meglio = i
	return meglio

func _ev_scelta(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	for i in a.opz.size():
		var o: Dictionary = a.opz[i]
		match str(o.get("sp", "")):
			"pv_o_prest":
				if (o.x == "pr") == (p == "RU"):
					return i
			"regione":
				if o.reg == ("AFR" if p == "CN" else "SAM"):
					return i
			"fakenews":
				if (o.x == "glob") == (p in ["CN", "RU"]):
					return i
			"mod_scelta":
				if o.reg == "SAM":
					return i
	return 0

## Regola 6.7: vantaggio dei media prima del Punteggio Globale
func _media_bonus(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var ord: Array = _regioni_da_fare(s, p)
	for r in Dati.BOT_REG[p]:
		if not (r in ord):
			ord.append(r)
	for reg in ord:
		for passo in 3:
			var meglio := -1
			var mv := -1e9
			for i in a.opz.size():
				var o: Dictionary = a.opz[i]
				if not o.has("paese") or PA[o.paese].reg != reg:
					continue
				var c := mo.ctrl(s, o.paese)
				var ok: bool = (passo == 0 and o.a == "pos" and c == "") or (passo == 1 and o.a == "pos" and c != "") or (passo == 2 and o.a == "via")
				if not ok:
					continue
				var v := float(PA[o.paese].t) * 100.0 - float(rango(p, o.paese))
				if v > mv:
					mv = v
					meglio = i
			if meglio >= 0:
				return meglio
	for id in Dati.BOT_ORBITA_EXTRA[p]:
		for i in a.opz.size():
			if a.opz[i].get("paese", "") == id and a.opz[i].a == "pos":
				return i
	return a.opz.size() - 1

func _paga(_s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var meglio := 0
	var mv := -1e9
	for i in a.opz.size():
		var v := float(rango(p, a.opz[i].paese))
		if v > mv:
			mv = v
			meglio = i
	return meglio
