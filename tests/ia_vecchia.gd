## L'intelligenza artificiale che gioca una potenza come un giocatore vero (con gli obiettivi segreti).
## Parte dalla logica dei bot ufficiali (priorità per regioni e paesi) ma sceglie le regioni dai propri
## obiettivi e valuta ogni mossa provandola su una copia della partita.
class_name IAVecchia
extends RefCounted

const PA := Dati.PAESI
const BL := Dati.BLOCCO
const AL := Dati.ALLEATO
const CA := Carte.C
const POT := Dati.POTENZE
var mo: Motore
var bot: Bot

## Stima a occhio del valore degli effetti particolari
const VAL_SP := {"avv_pv": -1.5, "abm": 1.0, "alqaeda": -3.0, "pv_o_prest": 3.0, "servizi": 1.5, "pace": 2.5, "missione": 3.0,
	"kashmir": -0.5, "ebola": -0.5, "cyber": 0.5, "corralito": -0.5, "boko": -0.5, "fakenews": 1.5, "primavera": 2.0,
	"populisti": 3.5, "brics": 3.5, "gazprom": 2.5, "petrolio": 3.0, "brexit": -1.5}

func _init(m: Motore, b: Bot) -> void:
	mo = m
	bot = b

func decidi(s: Dictionary) -> int:
	var a: Dictionary = s.att
	var p: String = a.p
	match a.tipo:
		"ob_scarta":
			return _ob_scarta(s, a)
		"schier":
			return _schier(s, a)
		"carta":
			return _carta(s, a)
		"veto":
			return _veto(s, a)
		"dichiara":
			return 0
		"scambio":
			return _scambio(s, a)
		"scambio_dai", "alleati", "regalo":
			return _peggiore(s, a)
		"op":
			return _op(s, a)
	return _prova(s, p)

# ---------------------------------------------------------------- obiettivi e regioni
## Regioni che servono agli obiettivi ancora da dichiarare
func regioni_utili(s: Dictionary, p: String) -> Dictionary:
	var out := {}
	for n in s.ob[p].mano:
		if n in s.ob[p].dich:
			continue
		for c in Dati.OBIETTIVI[n].c:
			if c[0] == "reg":
				out[c[1]] = float(out.get(c[1], 0.0)) + 1.0
			elif c[0] == "reg_o":
				for r in c[1]:
					out[r] = float(out.get(r, 0.0)) + 0.5
			elif c[0] == "tra":
				for r in c[1]:
					out[r] = float(out.get(r, 0.0)) + 0.6
	return out

## Quanto è difficile un obiettivo (più alto = più difficile)
func _difficolta(s: Dictionary, p: String, n: int) -> float:
	var d := 0.0
	for c in Dati.OBIETTIVI[n].c:
		match c[0]:
			"reg":
				d += _diff_reg(s, p, c[1])
			"reg_o":
				d += min(_diff_reg(s, p, c[1][0]), _diff_reg(s, p, c[1][1]))
			"paesi":
				d += 9.0
			"pr":
				d += 4.0
			"prest":
				d += max(0.0, float(int(c[1]) + 1 - int(s.prest[p]))) * 1.5
			"media":
				d += float(int(c[1]) + 1) * 1.5
			"geo_reg":
				d += 4.0
			"orbita":
				d += 7.0
			"ha", "uno":
				d += float(c[1].size()) * 1.2
			"tra":
				d += 6.0
	return d - float(Dati.OBIETTIVI[n].pv) * 0.25

func _diff_reg(s: Dictionary, p: String, reg: String) -> float:
	var d := float(Dati.REGIONI[reg].min)
	if not s.acc[p][reg]:
		d += 4.0
	for id in PA:
		if PA[id].reg == reg and PA[id].orb == p:
			d -= 0.7
	return d

func _ob_scarta(s: Dictionary, a: Dictionary) -> int:
	var peggio := 0
	var mv := -1e9
	for i in a.opz.size():
		var v := _difficolta(s, a.p, int(a.opz[i].ob))
		if v > mv:
			mv = v
			peggio = i
	return peggio

func _schier(s: Dictionary, a: Dictionary) -> int:
	var utili := regioni_utili(s, a.p)
	var meglio := 0
	var mv := -1e9
	for i in a.opz.size():
		var v := 0.0
		for id in a.opz[i].sch:
			v += float(utili.get(PA[id].reg, 0.0)) * 2.0 + float(PA[id].t)
		if v > mv:
			mv = v
			meglio = i
	return meglio

# ---------------------------------------------------------------- valutazione di una posizione
func valuta(s: Dictionary, p: String) -> float:
	if s.fine != null:
		return 1000.0 if p in s.fine.vince else -1000.0
	var v := float(s.pv[p])
	var mx := 0
	for q in POT:
		if q != p:
			mx = max(mx, int(s.pv[q]))
	v -= 0.35 * float(mx)
	var utili := regioni_utili(s, p)
	var prossimo: float = 1.0 + 0.5 * float((int(s.turno) - 1) % 3)  # il Punteggio Globale si avvicina
	for reg in Dati.REGIONI:
		var c := mo.conta_reg(s, reg)
		var mio: Array = c[p]
		var altri := 0
		for q in POT:
			if q != p:
				altri = max(altri, int(c[q][1]))
		var w := 1.0 + 1.6 * float(utili.get(reg, 0.0))
		var mn := float(Dati.REGIONI[reg].min)
		v += w * (2.2 * min(float(mio[0]), mn + 1.0) / mn + 0.4 * clampf(float(int(mio[1]) - altri), -4.0, 4.0))
		v += 0.45 * prossimo * float(mio[1])
		if mo.controlla_reg(s, p, reg):
			v += 0.5 * prossimo * float(Dati.REGIONI[reg].premio[p]) + 5.0 * float(utili.get(reg, 0.0))
		for q in POT:
			if q != p and mo.controlla_reg(s, q, reg):
				v -= 0.25 * prossimo * float(Dati.REGIONI[reg].premio[q])
	v += float(s.prest[p]) * 1.2 + float(mo.media_di(s, p)) * 0.7
	v += float(s.opris[p]) * 0.7 + float(s.mris[p]) * 0.5
	for id in s.stab:
		var tk: Dictionary = s.stab[id]
		var c := mo.ctrl(s, id)
		if tk.t == "S" and c == p:
			v += 0.2 * float(PA[id].t)
		elif tk.t == "D" and c == p:
			v -= 0.3 * float(PA[id].t)
		elif tk.t == "D" and tk.b == BL[p] and c != "":
			v += 0.12
	for n in s.ob[p].mano:
		if n in s.ob[p].dich:
			v += 12.0
		elif mo.ob_ok(s, p, n):
			v += 9.0
	for id in Dati.SOTTO:
		if not s.sub.has(id):
			var d: Dictionary = Dati.SOTTO[id]
			var k := 0
			for q in d.p:
				if mo.ctrl(s, q) == p:
					k += 1
			var f := float(k) / float(d.p.size())
			v += 0.6 * float(d.premio[p]) * f * f
	return v

func _copia(s: Dictionary) -> Dictionary:
	return s.duplicate(true)

## Prova ogni opzione su una copia e sceglie quella che lascia la posizione migliore
func _prova(s: Dictionary, p: String) -> int:
	var opz: Array = s.att.opz
	if opz.size() == 1:
		return 0
	var lg: Array = s.log
	s.log = []
	var meglio := 0
	var mv := -1e9
	for i in opz.size():
		var c := _copia(s)
		mo.applica(c, i)
		var v := valuta(c, p) + 0.001 * float(opz.size() - i)
		if v > mv:
			mv = v
			meglio = i
	s.log = lg
	return meglio

## Punti operazione: guadagno per punto speso, guardando anche al colpo di stato in due mosse
func _op(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var opz: Array = a.opz
	var lg: Array = s.log
	s.log = []
	var base := valuta(s, p)
	var meglio := opz.size() - 1
	var mv := 0.02
	for i in opz.size() - 1:
		var o: Dictionary = opz[i]
		if o.a == "golpe":
			meglio = i
			break
		var c := _copia(s)
		mo.applica(c, i)
		var costo := float(max(1, int(o.costo)))
		var g := (valuta(c, p) - base) / costo
		if o.a == "via" and c.att != null and c.att.tipo == "op" and c.att.p == p:
			for j in c.att.opz.size():
				var o2: Dictionary = c.att.opz[j]
				if o2.a == "golpe" and o2.paese == o.paese:
					var c2 := _copia(c)
					mo.applica(c2, j)
					g = max(g, (valuta(c2, p) - base) / (costo + float(o2.costo)))
			if mo.ctrl(s, o.paese) == AL[p] and int(s.turno) <= 6:
				g -= 0.6  # nei primi decenni non si attacca volentieri l'alleato
		if o.a == "opris":
			g = 0.25 if int(s.round) < 3 or not (int(s.turno) in [3, 6, 9]) else -1.0
		if g > mv:
			mv = g
			meglio = i
	s.log = lg
	return meglio

# ---------------------------------------------------------------- carte
## Valore stimato dell'evento per chi lo esegue
func stima(s: Dictionary, c: int, P: String) -> float:
	var v := 0.0
	for e in CA[c].ev:
		match e[0]:
			"pv":
				v += float(e[1])
			"prest":
				v += 1.6 * float(e[1])
			"media":
				v += 1.2 * float(e[1])
			"mris":
				v += 0.7 * float(e[1])
			"pv_a", "prest_a":
				v -= 0.4 * float(e[2])
			"ctrl", "ctrl_stab", "ctrl_o_stab":
				for id in e[1]:
					if mo.ctrl(s, id) != P:
						v += 1.2 + float(mo.pv_paese(s, id, P))
					else:
						v += 0.3
			"pos":
				for id in e[1]:
					if mo.ctrl(s, id) != P:
						v += 0.7 * (1.0 + float(mo.pv_paese(s, id, P)))
			"libera_se":
				for id in e[2]:
					if mo.ctrl(s, id) == e[1]:
						v -= (1.0 + float(PA[id].t)) * (1.0 if e[1] == P else -0.5)
			"destab_per":
				v -= 0.4 * float(e[1].size())
			"destab_se":
				v += 0.4 * float(e[1].size())
			"scegli", "scegli_reg":
				v += float(e[1]) * float({"ctrl": 2.0, "pos": 1.3, "libera": 0.9, "destab": 0.4, "stab": 0.4}.get(e[3], 0.5))
			"op":
				v += 1.5 * float(e[1])
			"mod":
				v += float(e[2]) * (1.0 if e[3] == "P" or e[3] == P else -0.5)
			"perm":
				v += -1.0 if CA[c].k == "neg" else 1.0
			"pv_se_reg":
				v += 0.4 * float(e[2])
			"sp":
				v += float(VAL_SP.get(e[1], 0.0))
	return v

## Valore di giocare la carta in un certo modo
func valore_giocata(s: Dictionary, p: String, c: int, m: String, r: bool) -> float:
	var d: Dictionary = CA[c]
	var v := 0.0
	if m == "ev":
		v = stima(s, c, p if d.p == "N" else d.p)
		if d.p != "N" and d.p != p:
			v = -0.7 * v if BL[d.p] != BL[p] else -0.2 * v
		if r:
			v += 1.0
	else:
		var ops := Carte.op_alto(c)
		var ev := false
		if d.k == "neg":
			ev = true
			if d.p != "N" and d.p != p:
				ops = Carte.op_basso(c)
		elif d.k == "guerra" and d.p != p:
			ev = mo.guerra_possibile(s, c)
			if not ev:
				ops = Carte.op_basso(c)
		elif d.p != "N" and d.p != p:
			ev = true
		v = 1.7 * float(min(4, ops + (1 if r else 0)))
		if ev:
			var e := stima(s, c, d.p if d.p != "N" else p)
			if d.p == p or d.p == "N":
				v += e
			elif BL[d.p] != BL[p]:
				v -= 0.7 * e
			else:
				v -= 0.2 * e
	return v

func _carta(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var meglio := 0
	var mv := -1e9
	var fine_decennio: bool = int(s.turno) in [3, 6, 9] and int(s.round) == 3
	for i in a.opz.size():
		var o: Dictionary = a.opz[i]
		var v := valore_giocata(s, p, int(o.c), o.m, o.r)
		if o.r and not fine_decennio and Carte.op_alto(int(o.c)) >= 4:
			v -= 2.0
		if o.r and fine_decennio:
			v += 2.0
		if not o.r and int(s.opris[p]) > 0 and not fine_decennio:
			v += 0.3
		v += 0.01 * float(mo.rnd({"rng": int(s.rng) + i * 77 + int(s.nd)}, 20))
		if v > mv:
			mv = v
			meglio = i
	return meglio

func valore_carta(s: Dictionary, p: String, c: int) -> float:
	var v := -1e9
	for m in mo.modi_carta(s, p, c):
		v = max(v, valore_giocata(s, p, c, m, false))
	return v

func _peggiore(s: Dictionary, a: Dictionary) -> int:
	var peggio := 0
	var mv := 1e9
	for i in a.opz.size():
		var v := valore_carta(s, a.p, int(a.opz[i].c))
		if v < mv:
			mv = v
			peggio = i
	return peggio

func _scambio(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var peggio := 1e9
	for c in s.mano[p]:
		if CA[c].k != "crisi":
			peggio = min(peggio, valore_carta(s, p, c))
	var meglio := 0
	var mv := peggio + 1.0
	for i in range(1, a.opz.size()):
		var v := valore_carta(s, p, int(a.opz[i].c))
		if v > mv:
			mv = v
			meglio = i
	return meglio

func _veto(s: Dictionary, a: Dictionary) -> int:
	var q: String = a.p
	var fr: Dictionary = s.pila.back()
	var c: int = int(fr.e.c)
	var P: String = fr.P
	var e := stima(s, c, P)
	var danno := 0.0
	if P == q:
		danno = -e
	elif BL[P] != BL[q]:
		danno = 0.7 * e
	else:
		danno = 0.2 * e
	var scelta := 0
	var mc := 99.0
	for i in range(1, a.opz.size()):
		var costo := float(a.opz[i].costo)
		if danno > costo + 1.6 and costo < mc:
			mc = costo
			scelta = i
	return scelta
