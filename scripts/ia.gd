## L'intelligenza artificiale che gioca una potenza come un giocatore vero (con gli obiettivi segreti).
## Parte dalla logica dei bot ufficiali (priorità per regioni e paesi) ma sceglie le regioni dai propri
## obiettivi e valuta ogni mossa provandola su una copia della partita.
class_name IA
extends RefCounted

const PA := Dati.PAESI
const BL := Dati.BLOCCO
const AL := Dati.ALLEATO
const CA := Carte.C
const POT := Dati.POTENZE
var mo: Motore
var bot: Bot
## Valore dato a ogni opzione nell'ultima decisione (serve al tutor per spiegare la scelta)
var ultimi: Array = []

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
	ultimi = []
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
## Conta paesi e PV di ogni potenza in ogni regione con una sola passata: {regione: {potenza: [paesi, pv]}}
func _conta(s: Dictionary) -> Dictionary:
	var cnt := {}
	for reg in Dati.REGIONI:
		var r := {}
		for q in POT:
			r[q] = [0, mo.mod_reg(s, reg, q)]
		cnt[reg] = r
	for id in s.ctrl:
		var c: String = s.ctrl[id]
		if c != "":
			var e: Array = cnt[PA[id].reg][c]
			e[0] += 1
			e[1] += mo.pv_paese(s, id, c)
	return cnt

func _ctrl_reg(cnt: Dictionary, q: String, reg: String) -> bool:
	if q == "CN" and reg == "EUR":
		return false
	var r: Dictionary = cnt[reg]
	if int(r[q][0]) < int(Dati.REGIONI[reg].min):
		return false
	for x in POT:
		if x != q and int(r[q][1]) <= int(r[x][1]):
			return false
	return true

## Quanto manca a un obiettivo, da 0 (lontanissimo) a 1 (realizzato)
func _progresso(s: Dictionary, p: String, n: int, cnt: Dictionary) -> float:
	var tot := 0.0
	var k := 0
	for c in Dati.OBIETTIVI[n].c:
		k += 1
		match c[0]:
			"reg":
				tot += _prog_reg(s, p, c[1], cnt)
			"reg_o":
				var m := 0.0
				for r in c[1]:
					m = max(m, _prog_reg(s, p, r, cnt))
				tot += m
			"paesi":
				tot += min(1.0, float(mo.n_paesi(s, p)) / float(c[1]))
			"pr":
				var x := 0
				for id in s.ctrl:
					if s.ctrl[id] == p and int(PA[id].t) == 3:
						x += 1
				tot += min(1.0, float(x) / float(c[1]))
			"prest":
				tot += clampf(float(int(s.prest[p]) + 5) / float(int(c[1]) + 6), 0.0, 1.0)
			"media":
				tot += clampf(float(mo.media_di(s, p) + 5) / float(int(c[1]) + 6), 0.0, 1.0)
			"geo_reg":
				var regs := {}
				for id in s.ctrl:
					if s.ctrl[id] == p and int(PA[id].t) >= 2:
						regs[PA[id].reg] = true
				tot += min(1.0, float(regs.size()) / float(c[1]))
			"orbita":
				var t2 := 0
				var miei := 0
				for id in PA:
					if PA[id].orb == p:
						t2 += 1
						if s.ctrl.get(id, "") == p:
							miei += 1
				var serve := t2 if int(c[1]) == 0 else int(c[1])
				tot += min(1.0, float(miei) / float(max(1, serve)))
			"ha":
				var h := 0
				for id in c[1]:
					if s.ctrl.get(id, "") == p:
						h += 1
				tot += float(h) / float(c[1].size())
			"uno":
				var u := 0.3
				for id in c[1]:
					if s.ctrl.get(id, "") == p:
						u = 1.0
				tot += u
			"tra":
				var k2 := 0
				var g := 0
				for id in s.ctrl:
					if s.ctrl[id] == p and PA[id].reg in c[1]:
						k2 += 1
						if int(PA[id].t) >= 2:
							g += 1
				tot += 0.5 * min(1.0, float(k2) / float(max(1, int(c[2])))) + 0.5 * min(1.0, float(g) / float(max(1, int(c[3]))))
	return tot / float(max(1, k))

func _prog_reg(s: Dictionary, p: String, reg: String, cnt: Dictionary) -> float:
	if _ctrl_reg(cnt, p, reg):
		return 1.0
	var r: Dictionary = cnt[reg]
	var altri := 0
	for x in POT:
		if x != p:
			altri = max(altri, int(r[x][1]))
	var v: float = 0.5 * min(1.0, float(r[p][0]) / float(Dati.REGIONI[reg].min))
	v += 0.3 * clampf(float(int(r[p][1]) - altri + 4) / 5.0, 0.0, 1.0)
	if not s.acc[p][reg]:
		v *= 0.4
	return v

## Punti che ogni potenza si aspetta di avere a fine partita se le cose restano come sono:
## PV di adesso, più i Punteggi Globali e i controlli del Prestigio che mancano (pesati per quanto sono vicini),
## più sottoregioni e minacce di vittoria immediata.
func proiezione(s: Dictionary, cnt: Dictionary) -> Dictionary:
	var t: int = int(s.turno)
	var k := (t - 1) % 3
	var dec_dopo := 2 - (t - 1) / 3
	var wg: float = [0.6, 0.8, 1.0][k] + 0.4 * float(dec_dopo)
	var controlli := 3 if t <= 2 else (2 if t <= 5 else (1 if t <= 8 else 0))
	var wp := 0.0
	if controlli > 0:
		var dist: int = [1, 0, 2][k]
		wp = [1.0, 0.8, 0.55][dist] + 0.45 * float(controlli - 1)
	var out := {}
	var mx_prest := -99
	var pari := false
	for q in POT:
		if int(s.prest[q]) > mx_prest:
			mx_prest = int(s.prest[q])
			pari = false
		elif int(s.prest[q]) == mx_prest:
			pari = true
	for q in POT:
		var v := float(s.pv[q])
		# punteggio globale
		var g := 0.0
		for reg in Dati.REGIONI:
			g += float(cnt[reg][q][1])
			if _ctrl_reg(cnt, q, reg):
				g += float(mo.premio_reg(s, q, reg))
		v += wg * g
		# controllo del prestigio
		if wp > 0.0:
			var m: int = mo.media_di(s, q)
			var pos: int = clampi(int(s.prest[q]) + (0 if m <= 0 else (1 if m <= 3 else 2)), -5, 5)
			var riga: Array = Dati.PRESTIGIO[abs(pos)]
			var sg := 1.0 if pos > 0 else -1.0
			var pr := sg * float(riga[0])
			match riga[1]:
				"op":
					pr += sg * 1.0
				"mr":
					pr += sg * 0.8
				"op2":
					pr += sg * 3.0
			if not pari and int(s.prest[q]) == mx_prest:
				pr += 3.0
			v += wp * (pr + 0.6 * float(s.prest[q]))
		# vantaggio dei media al punteggio globale
		var md: int = mo.media_di(s, q)
		if md > 0:
			v += 0.9 * float(1 if md <= 2 else (2 if md <= 4 else 3)) * (1.0 + 0.5 * float(dec_dopo))
		# sottoregioni non ancora assegnate
		for id in Dati.SOTTO:
			if not s.sub.has(id):
				var d: Dictionary = Dati.SOTTO[id]
				if int(d.premio[q]) > 0:
					var n := 0
					for x in d.p:
						if s.ctrl.get(x, "") == q:
							n += 1
					if n > 0:
						var f := float(n) / float(d.p.size())
						v += 0.7 * float(d.premio[q]) * f * f
		# minacce di vittoria immediata
		if t <= 8:
			if mo.e_bot(s, q):
				var n3 := 0
				for reg in Dati.BOT_REG[q]:
					if _ctrl_reg(cnt, q, reg):
						n3 += 1
				v += [0.0, 4.0, 30.0, 300.0][n3]
			elif s.ob[q].dich.size() >= mo.soglia_ob(s) - 1 and s.ob[q].dich.size() > 0:
				# a un obiettivo dalla vittoria: ogni regione che controlla può essere quella che gli manca
				v += 10.0
				for reg in Dati.REGIONI:
					if _ctrl_reg(cnt, q, reg):
						v += 4.0
		out[q] = v
	return out

func valuta(s: Dictionary, p: String) -> float:
	if s.fine != null:
		return 1000.0 if p in s.fine.vince else -1000.0
	var cnt := _conta(s)
	var pr := proiezione(s, cnt)
	var mx := -1e9
	var somma := 0.0
	for q in POT:
		if q != p:
			mx = max(mx, float(pr[q]))
			somma += float(pr[q])
	var v: float = float(pr[p]) - 0.75 * mx - 0.08 * somma
	v += float(s.opris[p]) * 0.8 + float(s.mris[p]) * 0.5
	for id in s.stab:
		var tk: Dictionary = s.stab[id]
		var c: String = s.ctrl.get(id, "")
		if tk.t == "S" and c == p:
			v += 0.25 * float(PA[id].t)
		elif tk.t == "D" and c == p:
			v -= 0.35 * float(PA[id].t)
		elif tk.t == "D" and tk.b == BL[p] and c != "":
			v += 0.15
	if mo.e_bot(s, p):
		return v
	# obiettivi segreti: quelli realizzati valgono i loro PV (e forse la partita), gli altri in proporzione
	var t: int = int(s.turno)
	var fatti: int = s.ob[p].dich.size()
	var pronti := 0
	for n in s.ob[p].mano:
		if n in s.ob[p].dich:
			continue
		var pv := float(Dati.OBIETTIVI[n].pv)
		if mo.ob_ok(s, p, n):
			pronti += 1
			v += 0.9 * pv
		else:
			var pg := _progresso(s, p, n, cnt)
			var spinta := 0.45 if t <= 8 else 0.15
			if fatti >= mo.soglia_ob(s) - 1 and fatti > 0 and t <= 8:
				spinta = 1.1
			v += spinta * pv * pg * pg
	if t <= 8 and pronti > 0 and fatti + 1 >= mo.soglia_ob(s):
		v += 120.0
	return v

func _copia(s: Dictionary) -> Dictionary:
	return s.duplicate(true)

## Copia senza diario, per le prove
func _leggera(s: Dictionary) -> Dictionary:
	var lg: Array = s.log
	s.log = []
	var c: Dictionary = s.duplicate(true)
	s.log = lg
	return c

## Porta avanti una copia finché ci sono decisioni, scegliendo per ogni potenza dal suo punto di vista
func _gira(c: Dictionary) -> void:
	mo.avanza(c)
	var n := 0
	while c.att != null and c.fine == null and n < 40:
		n += 1
		var i := 0
		match c.att.tipo:
			"op":
				i = _op(c, c.att)
			"veto":
				i = 0
			_:
				i = _prova(c, c.att.p)
		mo.applica(c, i)

## La partita com'è dopo che p ha speso n punti operazione nel modo migliore
func prova_op(s: Dictionary, p: String, n: int) -> Dictionary:
	var c := _leggera(s)
	c.att = null
	c.pila = [mo._fr_op(p, n, {"libero": true}, true, false)]
	_gira(c)
	return c

## La partita com'è dopo l'evento della carta, eseguito da P (giocata da g)
func prova_evento(s: Dictionary, carta: int, P: String, g: String) -> Dictionary:
	var c := _leggera(s)
	c.att = null
	c.pila = [{"f": "evento", "c": carta, "P": P, "g": g, "i": 0, "st": {}}]
	_gira(c)
	return c

## Prova ogni opzione su una copia e sceglie quella che lascia la posizione migliore
func _prova(s: Dictionary, p: String) -> int:
	var opz: Array = s.att.opz
	if opz.size() == 1:
		return 0
	var lg: Array = s.log
	s.log = []
	var meglio := 0
	var mv := -1e9
	var val := []
	for i in opz.size():
		var c := _copia(s)
		mo.applica(c, i)
		var v := valuta(c, p) + 0.001 * float(opz.size() - i)
		val.append(v)
		if v > mv:
			mv = v
			meglio = i
	s.log = lg
	ultimi = val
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

## Guadagno (nella valutazione di p) di giocare la carta in un certo modo, misurato provandola su una copia.
## mem conserva le prove già fatte in questa decisione.
func valore_giocata(s: Dictionary, p: String, c: int, m: String, r: bool, mem := {}) -> float:
	var d: Dictionary = CA[c]
	if not mem.has("base"):
		mem["base"] = valuta(s, p)
	var base: float = mem.base
	var v := 0.0
	if m == "ev":
		v = _guad_evento(s, p, c, p if d.p == "N" else d.p, mem)
		if r:
			v += _guad_op(s, p, 1, mem)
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
		if ev and d.has("req") and not mo._fatto(s, d.req):
			ev = false
		if ev and c == 96 and s.perm.has("sanzioni"):
			ev = false
		v = _guad_op(s, p, min(4, ops + (1 if r else 0)), mem)
		if ev:
			v += _guad_evento(s, p, c, d.p if d.p != "N" else p, mem)
	if r:
		v -= 0.8  # la riserva spesa non c'è più
	return v

func _guad_op(s: Dictionary, p: String, n: int, mem: Dictionary) -> float:
	if n <= 0:
		return 0.0
	var k := "op%d" % n
	if not mem.has(k):
		mem[k] = valuta(prova_op(s, p, n), p) - float(mem.base)
	return mem[k]

func _guad_evento(s: Dictionary, p: String, c: int, P: String, mem: Dictionary) -> float:
	var k := "ev%d%s" % [c, P]
	if not mem.has(k):
		mem[k] = valuta(prova_evento(s, c, P, p), p) - float(mem.base)
	return mem[k]

func _carta(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var meglio := 0
	var mv := -1e9
	var t: int = int(s.turno)
	var fine_decennio: bool = t in [3, 6, 9]
	var mem := {}
	var val := []
	for i in a.opz.size():
		var o: Dictionary = a.opz[i]
		var c: int = int(o.c)
		var v := valore_giocata(s, p, c, o.m, o.r, mem)
		if o.r and fine_decennio:
			v += 0.8 + (0.6 if int(s.round) == 3 else 0.0)  # la riserva scadrebbe comunque
		# prima di un Punteggio Globale le carte con più punti si tengono per l'ultimo round
		if fine_decennio and int(s.round) < 3 and o.m == "op" and CA[c].k != "crisi":
			v -= 0.5 * float(Carte.op_alto(c) - 2)
		v += 0.01 * float(mo.rnd({"rng": int(s.rng) + i * 77 + int(s.nd)}, 20))
		val.append(v)
		if v > mv:
			mv = v
			meglio = i
	ultimi = val
	return meglio

func valore_carta(s: Dictionary, p: String, c: int, mem := {}) -> float:
	var v := -1e9
	for m in mo.modi_carta(s, p, c):
		v = max(v, valore_giocata(s, p, c, m, false, mem))
	return v

func _peggiore(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var peggio := 0
	var mv := 1e9
	var mem := {}
	var fra_alleati: bool = a.tipo == "alleati" or a.tipo == "regalo"
	for i in a.opz.size():
		var c: int = int(a.opz[i].c)
		var v := valore_carta(s, p, c, mem)
		# da metà partita non si regalano all'alleato i suoi eventi migliori
		if fra_alleati and int(s.turno) >= 4 and CA[c].p == AL[p] and CA[c].k != "neg":
			v += 0.5 * max(0.0, stima(s, c, AL[p]))
		if v < mv:
			mv = v
			peggio = i
	return peggio

func _scambio(s: Dictionary, a: Dictionary) -> int:
	var p: String = a.p
	var mem := {}
	var peggio := 1e9
	for c in s.mano[p]:
		if CA[c].k != "crisi":
			peggio = min(peggio, valore_carta(s, p, c, mem))
	var meglio := 0
	var mv := peggio + 1.0
	for i in range(1, a.opz.size()):
		var v := valore_carta(s, p, int(a.opz[i].c), mem)
		if v > mv:
			mv = v
			meglio = i
	return meglio

## Veto: si prova l'evento su una copia e si guarda quanto peggiora la propria posizione
func _veto(s: Dictionary, a: Dictionary) -> int:
	var q: String = a.p
	var fr: Dictionary = s.pila.back()
	var c: int = int(fr.e.c)
	var danno := valuta(s, q) - valuta(prova_evento(s, c, fr.P, fr.e.p), q)
	var scelta := 0
	var mc := 99.0
	for i in range(1, a.opz.size()):
		var costo := float(a.opz[i].costo)
		# i segnalini normali si usano una volta sola: più la partita è lunga, più valgono
		var soglia := 1.5 + 0.4 * float(9 - int(s.turno))
		if str(a.opz[i].v) in ["X", "P"]:
			soglia = 1.5
		if danno > costo + soglia and costo < mc:
			mc = costo
			scelta = i
	return scelta
