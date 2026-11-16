## Le regole di New Cold War. Tutto lo stato della partita sta in un dizionario (s);
## il motore chiede una decisione alla volta (s.att) con un elenco di opzioni numerate:
## la stessa sequenza di scelte dà sempre la stessa partita (serve per online, salvataggi, bot e IA).
##
## Linguaggio degli effetti delle carte (Carte.C[n].ev), eseguiti dalla potenza P (la proprietaria della carta,
## o chi la gioca se è neutrale):
##   ["pv", n] ["prest", n] ["media", n] ["mris", n]          a P;  ["pv_a", pot, n] ecc. a un'altra potenza
##   ["ctrl", [paesi]] passano sotto il controllo di P;  ["ctrl_stab", ...] e vengono stabilizzati;
##   ["ctrl_o_stab", ...] se già di P vengono stabilizzati;  ["pos", [paesi]] +1 POS per P;  ["pos_a", pot, [paesi]]
##   ["libera", [paesi]] diventano non controllati;  ["libera_se", pot, [paesi]] solo se di quella potenza
##   ["destab_se", [paesi]] destabilizzati per il blocco di P se non controllati o del blocco avversario
##   ["destab_per", [paesi], blocco] destabilizzati a favore di quel blocco
##   ["scegli", k, [paesi], azione, filtro]  ["scegli_reg", k, [regioni o "*"], azione, filtro]  P ne sceglie k
##   ["op", n, vincoli] P gioca n punti operazione;  ["mod", reg, +1/-1, pot o "P"] modificatore di PV
##   ["perm", nome] evento permanente;  ["annulla", nome];  ["sp", nome] effetti particolari
class_name Motore
extends RefCounted

const PA := Dati.PAESI
const POT := Dati.POTENZE
const BL := Dati.BLOCCO
const AL := Dati.ALLEATO
const NB := Dati.NOME_BREVE
const CA := Carte.C

# ---------------------------------------------------------------- caso e diario
func rnd(s: Dictionary, n: int) -> int:
	s.rng = (int(s.rng) * 1103515245 + 12345) & 0x7fffffff
	return (int(s.rng) >> 8) % max(1, n)

func mescola(s: Dictionary, a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rnd(s, i + 1)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func nota(s: Dictionary, t: String) -> void:
	s.log.append(t)
	if s.log.size() > 500:
		s.log = s.log.slice(s.log.size() - 400)

## Dopo un caricamento da JSON i numeri interi tornano come decimali: li riporta a interi.
static func normalizza(v):
	if v is float and v == floor(v) and abs(v) < 1e15:
		return int(v)
	if v is Array:
		for i in v.size():
			v[i] = normalizza(v[i])
	elif v is Dictionary:
		for k in v.keys():
			v[k] = normalizza(v[k])
	return v

# ---------------------------------------------------------------- nuova partita
## cfg: modo ("4", "3", "2", "solo"), tipi {potenza: "U" umano, "IA", "BOT"}, diff (0-2), scen (scenario a due)
func nuova(cfg: Dictionary, seme: int) -> Dictionary:
	var s := {"v": 1, "cfg": cfg, "rng": (seme & 0x7fffffff) | 1, "turno": 0, "round": 0, "fase": "inizio",
		"ctrl": {}, "stab": {}, "pv": {}, "prest": {}, "media": 0, "mris": {}, "opris": {}, "acc": {}, "colpi": {},
		"veti": {}, "veto_usato": {}, "mano": {}, "mazzo": [], "scarti": [], "avanzi": [], "avanzi_prox": [], "rimossi": [],
		"ob": {}, "sub": {}, "modr": {}, "modp": {}, "perm": {}, "giocate": [], "pila": [], "att": null, "fine": null,
		"log": [], "nd": 0, "attacchi": {}, "no_ev": {}, "dich_turno": {}, "ult": {}}
	var modo: String = cfg.modo
	var diff: int = int(cfg.get("diff", 0))
	for p in POT:
		s.pv[p] = 20
		s.prest[p] = Dati.PREST_INIZ[p]
		s.mris[p] = 0
		s.opris[p] = 0
		s.colpi[p] = 3
		s.veto_usato[p] = false
		s.mano[p] = []
		s.acc[p] = {}
		for r in Dati.REGIONI:
			s.acc[p][r] = not (r in Dati.CHIUSE[p])
		s.veti[p] = [1, 2, 3]
		if p == "US" or p == "RU":
			s.veti[p].append("X")
		s.ob[p] = {"mano": [], "dich": [], "mazzo": []}
		s.no_ev[p] = []
	for r in Dati.REGIONI:
		s.modr[r] = {"US": 0, "EU": 0, "CN": 0, "RU": 0}
	# varianti con i bot
	var via := []
	if modo == "solo":
		for p in POT:
			if not e_bot(s, p):
				via = Dati.VIA_SOLO[p]
	elif modo == "2":
		var sc: Dictionary = Dati.SCENARI[int(cfg.get("scen", 0))]
		via = sc.via
		for p in sc.apre:
			for r in sc.apre[p]:
				s.acc[p][r] = true
		for p in POT:
			if e_bot(s, p):
				s.veti[p].erase(3)
				s.veti[AL[p]].append(3)
	elif modo == "3":
		for p in POT:
			if e_bot(s, p):
				via = [16] if p == "CN" else [24]
				s.veti[p] = [1]
				s.veti[AL[p]].append_array([2, 3])
	if modo != "4" and e_bot(s, "CN"):
		s.acc["CN"]["AFR"] = true
	for n in Dati.OBIETTIVI:
		var p: String = Dati.OBIETTIVI[n].p
		if not e_bot(s, p) and not (n in via):
			s.ob[p].mazzo.append(n)
	for p in POT:
		mescola(s, s.ob[p].mazzo)
	for n in CA:
		if CA[n].d == 1:
			s.mazzo.append(n)
	mescola(s, s.mazzo)
	for p in POT:
		if e_bot(s, p):
			for id in Dati.SCHIER_BOT[p][diff]:
				s.ctrl[id] = p
	nota(s, "1989: cade il Muro di Berlino. Comincia la Nuova Guerra Fredda.")
	s.pila.append({"f": "partita", "passo": 0, "i": 0})
	avanza(s)
	return s

func e_bot(s: Dictionary, p: String) -> bool:
	return s.cfg.tipi.get(p, "U") == "BOT"

func giocatori(s: Dictionary) -> Array:
	var out := []
	for p in POT:
		if not e_bot(s, p):
			out.append(p)
	return out

func decennio(s: Dictionary) -> int:
	return clampi((int(s.turno) - 1) / 3 + 1, 1, 3)

# ---------------------------------------------------------------- consultazione
func ctrl(s: Dictionary, id: String) -> String:
	return s.ctrl.get(id, "")

func orbita(s: Dictionary, id: String) -> String:
	if id == "turkey" and s.perm.has("kurd"):
		return ""
	return PA[id].orb

## Stabilità di base del paese per un blocco (senza segnalini)
func stab(s: Dictionary, id: String, blocco: String) -> int:
	if id == "turkey" and s.perm.has("kurd"):
		return PA[id].sb
	return PA[id].sb if blocco == "B" else PA[id].sr

## Destabilizzazione permanente a favore del blocco rosso (Israele, Colombia)
func dest_perm(s: Dictionary, id: String) -> bool:
	return (id == "israel" and s.perm.has("isrpal")) or (id == "colombia" and s.perm.has("farc"))

## Costo per muovere di una posizione: [costo, il segnalino stabilità è stato usato]
func costo_pos(s: Dictionary, p: String, id: String) -> Array:
	var c := stab(s, id, BL[p])
	var tk = s.stab.get(id)
	var usato := false
	if tk != null:
		if tk.t == "S" and tk.b != BL[p] and ctrl(s, id) != "" and BL[ctrl(s, id)] == tk.b:
			c += 1
			usato = true
		elif tk.t == "D" and tk.b == BL[p] and c > 1:
			c -= 1
			usato = true
	if not usato and dest_perm(s, id) and BL[p] == "R" and c > 1:
		c -= 1
	return [c, usato]

## PV del paese per una potenza (+1 se è nell'ORBITA del blocco avversario)
func pv_paese(s: Dictionary, id: String, p: String) -> int:
	var o := orbita(s, id)
	return int(PA[id].t) + (1 if o != "" and BL[o] != BL[p] else 0)

func mod_reg(s: Dictionary, reg: String, p: String) -> int:
	var m: int = int(s.modr[reg][p])
	if p == "US" and reg == "MEA" and s.perm.has("isrpal"):
		m -= 1
	if p == "US" and reg == "SAM" and s.perm.has("farc"):
		m -= 1
	return m

## Paesi e PV di ogni potenza in una regione: {potenza: [paesi, pv]}
func conta_reg(s: Dictionary, reg: String) -> Dictionary:
	var out := {}
	for p in POT:
		out[p] = [0, mod_reg(s, reg, p)]
	for id in PA:
		if PA[id].reg == reg:
			var c := ctrl(s, id)
			if c != "":
				out[c][0] += 1
				out[c][1] += pv_paese(s, id, c)
	return out

func controlla_reg(s: Dictionary, p: String, reg: String, margine := 0) -> bool:
	if p == "CN" and reg == "EUR":
		return false
	var c := conta_reg(s, reg)
	if c[p][0] < int(Dati.REGIONI[reg].min) + (1 if margine > 0 else 0):
		return false
	for q in POT:
		if q != p and c[p][1] < c[q][1] + 1 + margine:
			return false
	return true

## Controllo rinforzato (bot): un paese più del minimo e almeno 2 PV più di ogni rivale
func rinforzato(s: Dictionary, p: String, reg: String) -> bool:
	return controlla_reg(s, p, reg, 1)

func n_paesi(s: Dictionary, p: String) -> int:
	var n := 0
	for id in s.ctrl:
		if s.ctrl[id] == p:
			n += 1
	return n

func media_di(s: Dictionary, p: String) -> int:
	return int(s.media) if BL[p] == "B" else -int(s.media)

## Ordine di gioco e spareggi: PV, poi prestigio, poi media, poi ordine iniziale
func ordine(s: Dictionary) -> Array:
	var a := POT.duplicate()
	a.sort_custom(func(x, y):
		if s.pv[x] != s.pv[y]:
			return s.pv[x] > s.pv[y]
		if s.prest[x] != s.prest[y]:
			return s.prest[x] > s.prest[y]
		if media_di(s, x) != media_di(s, y):
			return media_di(s, x) > media_di(s, y)
		return POT.find(x) < POT.find(y))
	return a

func dissenso(s: Dictionary, p: String) -> bool:
	return p == "CN" and s.perm.has("dissenso") and int(s.turno) <= int(s.perm.dissenso)

## Il paese può essere toccato da P con un evento
func ev_ok(s: Dictionary, p: String, id: String) -> bool:
	if id == "taiwan" and s.perm.has("cons1992") and p != "CN":
		return false
	if id == "japan" and s.perm.has("cinagiap") and p == "CN":
		return false
	return true

## Il paese può essere influenzato da P con punti operazione (carta = giocata per i suoi OP)
func op_ok(s: Dictionary, p: String, id: String, carta: bool) -> bool:
	var reg: String = PA[id].reg
	if not s.acc[p][reg] or not ev_ok(s, p, id):
		return false
	if carta:
		if s.perm.has("pace") and s.perm.pace.reg == reg and int(s.perm.pace.turno) == int(s.turno):
			return false
		if s.perm.has("sumatra") and reg == "SEA" and s.perm.sumatra.p != p and int(s.perm.sumatra.turno) == int(s.turno):
			return false
		if s.perm.has("netanyahu") and p != "US" and (id == "iran" or id == "syria") and int(s.perm.netanyahu) == int(s.turno):
			return false
	return true

## Condizioni di un obiettivo
func ob_ok(s: Dictionary, p: String, n: int) -> bool:
	for c in Dati.OBIETTIVI[n].c:
		match c[0]:
			"reg":
				if not controlla_reg(s, p, c[1]):
					return false
			"reg_o":
				var ok := false
				for r in c[1]:
					if controlla_reg(s, p, r):
						ok = true
				if not ok:
					return false
			"paesi":
				if n_paesi(s, p) < int(c[1]):
					return false
			"pr":
				var k := 0
				for id in PA:
					if PA[id].t == 3 and ctrl(s, id) == p:
						k += 1
				if k < int(c[1]):
					return false
			"prest":
				if int(s.prest[p]) <= int(c[1]):
					return false
			"media":
				if media_di(s, p) <= int(c[1]):
					return false
			"geo_reg":
				var regs := {}
				for id in PA:
					if PA[id].t >= 2 and ctrl(s, id) == p:
						regs[PA[id].reg] = true
				if regs.size() < int(c[1]):
					return false
			"orbita":
				var tot := 0
				var miei := 0
				for id in PA:
					if PA[id].orb == p:
						tot += 1
						if ctrl(s, id) == p:
							miei += 1
				if miei < (tot if int(c[1]) == 0 else int(c[1])):
					return false
			"ha":
				for id in c[1]:
					if ctrl(s, id) != p:
						return false
			"uno":
				var ok2 := false
				for id in c[1]:
					if ctrl(s, id) == p:
						ok2 = true
				if not ok2:
					return false
			"tra":
				var k2 := 0
				var g := 0
				for id in PA:
					if PA[id].reg in c[1] and ctrl(s, id) == p:
						k2 += 1
						if PA[id].t >= 2:
							g += 1
				if k2 < int(c[2]) or g < int(c[3]):
					return false
	return true

# ---------------------------------------------------------------- effetti di base
func _pv(s: Dictionary, p: String, n: int, perche := "") -> void:
	if n == 0:
		return
	s.pv[p] = max(0, int(s.pv[p]) + n)
	nota(s, "%s: %s%d PV%s (ora %d)." % [NB[p], "+" if n > 0 else "", n, (" " + perche) if perche != "" else "", s.pv[p]])

func _prest(s: Dictionary, p: String, n: int) -> void:
	if n > 0 and dissenso(s, p):
		nota(s, "Dissenso cinese: la Cina non può avanzare sul Prestigio.")
		return
	for k in abs(n):
		var d := 1 if n > 0 else -1
		var fermo: bool = (d > 0 and int(s.prest[p]) >= 5) or (d < 0 and int(s.prest[p]) <= -5)
		if not fermo:
			s.prest[p] = int(s.prest[p]) + d
		if fermo or int(s.turno) == 9:
			s.pv[p] = max(0, int(s.pv[p]) + 2 * d)
	nota(s, "%s: Prestigio %s%d (ora %s, %d PV)." % [NB[p], "+" if n > 0 else "", n, _segno(s.prest[p]), s.pv[p]])

static func _segno(n) -> String:
	return ("+%d" % int(n)) if int(n) > 0 else str(int(n))

## Sposta il segnalino dei media di n verso il blocco (n negativo: verso l'altro)
func _media(s: Dictionary, blocco: String, n: int) -> void:
	var d := n if blocco == "B" else -n
	s.media = clampi(int(s.media) + d, -5, 5)
	nota(s, "Media: %s." % testo_media(s))

func testo_media(s: Dictionary) -> String:
	if int(s.media) == 0:
		return "in equilibrio (0)"
	return "%d a favore del %s" % [abs(int(s.media)), Dati.NOME_BLOCCO["B" if int(s.media) > 0 else "R"]]

## Riserva media: n = +1 segnalino, -1 segnalino negativo
func _mris(s: Dictionary, p: String, n: int) -> void:
	var cur: int = int(s.mris[p])
	if n > 0:
		if dissenso(s, p):
			nota(s, "Dissenso cinese: niente riserva media per la Cina.")
			return
		if cur < 0:
			s.mris[p] = 0
			nota(s, "%s toglie il suo segnalino media negativo." % NB[p])
		elif cur == 0:
			if int(s.mris[AL[p]]) > 0 and not dissenso(s, AL[p]):
				s.mris[AL[p]] = 0
				nota(s, "%s e %s uniscono le riserve media." % [NB[p], NB[AL[p]]])
				_media(s, BL[p], 1)
			else:
				s.mris[p] = 1
				nota(s, "%s mette una riserva media." % NB[p])
	else:
		if cur > 0:
			s.mris[p] = 0
			nota(s, "%s perde la sua riserva media." % NB[p])
		elif cur == 0:
			s.mris[p] = -1
			nota(s, "%s riceve un segnalino media negativo." % NB[p])
		else:
			s.mris[p] = 0
			nota(s, "%s: secondo segnalino media negativo." % NB[p])
			_media(s, BL[p], -1)

func _opris(s: Dictionary, p: String, n: int) -> void:
	var cur: int = int(s.opris[p])
	if n > 0:
		if cur < 0:
			s.opris[p] = 0
			nota(s, "%s toglie la sua riserva OP negativa." % NB[p])
		elif cur == 0:
			s.opris[p] = 1
			nota(s, "%s mette un punto in riserva OP." % NB[p])
	else:
		if cur > 0:
			s.opris[p] = 0
			nota(s, "%s perde la sua riserva OP." % NB[p])
		elif cur == 0:
			s.opris[p] = -1
			nota(s, "%s riceve una riserva OP negativa." % NB[p])

func _ctrl_set(s: Dictionary, id: String, nuovo: String) -> void:
	var vecchio := ctrl(s, id)
	if vecchio == nuovo:
		return
	if nuovo == "":
		s.ctrl.erase(id)
		nota(s, "%s: non più controllato (era %s)." % [PA[id].n, NB[vecchio]])
	else:
		s.ctrl[id] = nuovo
		nota(s, "%s passa sotto il controllo di %s." % [PA[id].n, NB[nuovo]])
		if int(s.modp.get(id, 0)) > 0:
			_pv(s, nuovo, -int(s.modp[id]), "per il segnalino su " + PA[id].n)
			s.modp.erase(id)
	_verifica_stab(s, id)
	s.ult[id] = int(s.nd)

## Un segnalino stabilità resta solo finché la sua funzione ha senso
func _verifica_stab(s: Dictionary, id: String) -> void:
	var tk = s.stab.get(id)
	if tk == null:
		return
	var c := ctrl(s, id)
	var tiene: bool = (c != "" and BL[c] == tk.b) if tk.t == "S" else (c == "" or BL[c] != tk.b)
	if not tiene:
		s.stab.erase(id)

func _pos(s: Dictionary, p: String, id: String) -> void:
	var c := ctrl(s, id)
	if c == p:
		return
	_ctrl_set(s, id, p if c == "" else "")

func _destab(s: Dictionary, id: String, blocco: String) -> void:
	var tk = s.stab.get(id)
	if tk == null:
		if blocco == "B" and dest_perm(s, id):
			return
		s.stab[id] = {"b": blocco, "t": "D"}
		nota(s, "%s destabilizzato a favore del %s." % [PA[id].n, Dati.NOME_BLOCCO[blocco]])
	elif tk.b != blocco:
		s.stab.erase(id)
		nota(s, "%s: tolto il segnalino stabilità del %s." % [PA[id].n, Dati.NOME_BLOCCO[tk.b]])

func _stabilizza(s: Dictionary, id: String, blocco: String) -> void:
	var tk = s.stab.get(id)
	if tk == null:
		if blocco == "B" and dest_perm(s, id):
			return
		s.stab[id] = {"b": blocco, "t": "S"}
		nota(s, "%s stabilizzato dal %s." % [PA[id].n, Dati.NOME_BLOCCO[blocco]])
	elif tk.b != blocco:
		s.stab.erase(id)
		nota(s, "%s: tolto il segnalino stabilità del %s." % [PA[id].n, Dati.NOME_BLOCCO[tk.b]])

func _mod(s: Dictionary, reg: String, n: int, p: String) -> void:
	s.modr[reg][p] = int(s.modr[reg][p]) + n
	nota(s, "Modificatore %s PV per %s in %s." % [_segno(n), NB[p], Dati.REGIONI[reg].n])

func _pv_paese(s: Dictionary, id: String) -> void:
	var c := ctrl(s, id)
	if c != "":
		_pv(s, c, -1, "per " + PA[id].n)
	else:
		s.modp[id] = int(s.modp.get(id, 0)) + 1
		nota(s, "Segnalino -1 PV su %s: lo pagherà chi lo controllerà." % PA[id].n)

func _scarta(s: Dictionary, c: int) -> void:
	if CA[c].u or decennio(s) == 3:
		s.rimossi.append(c)
	else:
		s.scarti.append(c)

func _pesca(s: Dictionary):
	if s.mazzo.is_empty():
		s.mazzo = s.scarti
		s.scarti = []
		mescola(s, s.mazzo)
	return s.mazzo.pop_back() if not s.mazzo.is_empty() else null

# ---------------------------------------------------------------- ciclo delle decisioni
func avanza(s: Dictionary) -> void:
	var guardia := 0
	while s.att == null and s.fine == null and not s.pila.is_empty():
		guardia += 1
		if guardia > 20000:
			push_error("motore: ciclo senza decisioni, pila " + str(s.pila.back()))
			break
		var fr: Dictionary = s.pila.back()
		call("_f_" + str(fr.f), s, fr)

func applica(s: Dictionary, i: int) -> void:
	var a = s.att
	if a == null or i < 0 or i >= a.opz.size():
		return
	var o: Dictionary = a.opz[i]
	s.att = null
	s.nd = int(s.nd) + 1
	var fr: Dictionary = s.pila.back()
	call("_s_" + str(fr.f), s, fr, o)
	avanza(s)

## Chiede una decisione. Con una sola opzione (e auto) la applica subito.
func _chiedi(s: Dictionary, tipo: String, p: String, testo: String, opz: Array, auto := true) -> void:
	if opz.is_empty():
		push_error("decisione senza opzioni: " + tipo)
		return
	if auto and opz.size() == 1:
		var fr: Dictionary = s.pila.back()
		call("_s_" + str(fr.f), s, fr, opz[0])
		return
	s.att = {"tipo": tipo, "p": p, "t": testo, "opz": opz}

func _via(s: Dictionary, fr: Dictionary) -> void:
	s.pila.erase(fr)

# ---------------------------------------------------------------- partita
func _f_partita(s: Dictionary, fr: Dictionary) -> void:
	var g := giocatori(s)
	match int(fr.passo):
		0:  # obiettivi iniziali: tre a caso, se ne tengono due
			s.fase = "obiettivi"
			if int(fr.i) >= g.size():
				fr.passo = 1
				fr.i = 0
				return
			var p: String = g[int(fr.i)]
			var o: Dictionary = s.ob[p]
			if o.mano.is_empty():
				for k in 3:
					if not o.mazzo.is_empty():
						o.mano.append(o.mazzo.pop_back())
			var opz := []
			for n in o.mano:
				opz.append({"ob": n, "t": "Scarta: " + Dati.OBIETTIVI[n].t})
			_chiedi(s, "ob_scarta", p, "Obiettivi segreti: scegli quello da scartare (ne tieni due)", opz, false)
		1:  # schieramento iniziale: USA, UE, Cina, Russia
			s.fase = "schieramento"
			if int(fr.i) >= 4:
				fr.passo = 2
				return
			var p: String = POT[int(fr.i)]
			if e_bot(s, p):
				fr.i = int(fr.i) + 1
				return
			var liste: Array = _schieramenti(s, p)
			var opz := []
			for k in liste.size():
				var nomi := []
				for id in liste[k]:
					nomi.append(PA[id].n)
				opz.append({"sch": liste[k], "t": "Opzione %s: %s" % ["AB"[k], ", ".join(nomi) if not nomi.is_empty() else "nessun paese"]})
			_chiedi(s, "schier", p, "Schieramento iniziale", opz)
		2:
			if int(s.turno) >= 9:
				_fine_pv(s)
				return
			s.turno = int(s.turno) + 1
			s.pila.append({"f": "turno", "passo": 0, "i": 0})

func _schieramenti(s: Dictionary, p: String) -> Array:
	var modo: String = s.cfg.modo
	if modo == "solo":
		var out := []
		for opt in Dati.SCHIER_SOLO[p]:
			out.append(opt[int(s.cfg.get("diff", 0))])
		return out
	if modo == "2":
		return Dati.SCENARI[int(s.cfg.get("scen", 0))].sch[p]
	return Dati.SCHIER[p]

func _s_partita(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var g := giocatori(s)
	if int(fr.passo) == 0:
		var p: String = g[int(fr.i)]
		s.ob[p].mano.erase(o.ob)
		fr.i = int(fr.i) + 1
	else:
		var p: String = POT[int(fr.i)]
		for id in o.sch:
			s.ctrl[id] = p
		var nomi := []
		for id in o.sch:
			nomi.append(PA[id].n)
		nota(s, "%s si schiera in: %s." % [NB[p], ", ".join(nomi) if not nomi.is_empty() else "nessun paese"])
		fr.i = int(fr.i) + 1

# ---------------------------------------------------------------- turno
const FASI_TURNO := ["inizio", "avanzi", "regali", "alleati", "round", "round", "round", "resto", "controllo", "sotto", "obiettivi", "fine"]

func _f_turno(s: Dictionary, fr: Dictionary) -> void:
	var t: int = int(s.turno)
	var passo: int = int(fr.passo)
	if passo >= FASI_TURNO.size():
		_via(s, fr)
		return
	fr.passo = passo + 1
	match FASI_TURNO[passo]:
		"inizio":
			_inizio_turno(s)
		"avanzi":
			if t in [3, 6, 9] and s.cfg.modo != "solo":
				s.fase = "scambio"
				var g := giocatori(s)
				var ord := ordine(s).filter(func(x): return x in g)
				var tab: Array = Dati.SCAMBIO[g.size()][t]
				for k in ord.size():  # comincia chi ha meno PV
					if int(tab[k]) > 0:
						s.pila.append({"f": "scambio", "p": ord[k], "n": int(tab[k]), "presa": 0})
		"regali":
			if s.cfg.modo == "3":
				for p in giocatori(s):
					s.pila.append({"f": "regalo", "p": p, "bot": _il_bot(s)})
			elif s.cfg.modo == "solo":
				var io: String = giocatori(s)[0]
				var bots := POT.filter(func(x): return x != io)
				s.pila.append({"f": "regalo", "p": io, "bot": bots[(t - 1) % 3]})
		"alleati":
			if t in [1, 2, 4, 5, 7, 8]:
				for coppia in [["US", "EU"], ["CN", "RU"]]:
					if not e_bot(s, coppia[0]) and not e_bot(s, coppia[1]):
						s.pila.append({"f": "alleati", "a": coppia[0], "b": coppia[1], "da": {}})
		"round":
			if s.cfg.modo == "3" and int(s.round) == 0:
				var b := _il_bot(s)  # il bot completa la mano con una carta del mazzo
				var c = _pesca(s)
				if c != null:
					s.mano[b].append(c)
			s.round = int(s.round) + 1
			s.fase = "round"
			s.giocate = []
			s.pila.append({"f": "round", "passo": 0, "i": 0})
		"resto":
			s.fase = "fine turno"
			for p in POT:
				for c in s.mano[p]:
					if t == 9 or (s.cfg.modo == "solo" and e_bot(s, p)):
						_scarta(s, c)
					elif t == 3 or t == 6:
						s.avanzi_prox.append(c)
					else:
						s.avanzi.append(c)
				s.mano[p] = []
		"controllo":
			if t in [2, 5, 8]:
				s.pila.append({"f": "prestigio", "passo": 0, "i": 0, "ord": ordine(s)})
			elif t in [3, 6, 9]:
				s.pila.append({"f": "globale", "passo": 0, "i": 0, "ord": ordine(s)})
		"sotto":
			_sottoregioni(s)
		"obiettivi":
			s.fase = "obiettivi"
			s.dich_turno = {}
			s.pila.append({"f": "dichiara", "i": 0})
		"fine":
			_fine_turno(s)

func _il_bot(s: Dictionary) -> String:
	for p in POT:
		if e_bot(s, p):
			return p
	return ""

func _s_turno(_s: Dictionary, _fr: Dictionary, _o: Dictionary) -> void:
	pass

func _inizio_turno(s: Dictionary) -> void:
	var t: int = int(s.turno)
	var diff: int = int(s.cfg.get("diff", 0))
	s.round = 0
	s.fase = "inizio turno"
	nota(s, "TURNO %d (%s decennio)" % [t, ["primo", "secondo", "terzo"][decennio(s) - 1]])
	for p in POT:
		s.colpi[p] = 3
		s.veto_usato[p] = false
	s.attacchi = {}
	if t == 5:
		s.acc["CN"]["AFR"] = true
		s.acc["EU"]["SAM"] = true
		nota(s, "Turno 5: la Cina ha accesso all'Africa e l'UE al Sud America.")
	if t == 4 or t == 7:
		for n in CA:
			if CA[n].d == decennio(s):
				s.mazzo.append(n)
		s.mazzo.append_array(s.scarti)
		s.mazzo.append_array(s.avanzi)
		s.scarti = []
		s.avanzi = s.avanzi_prox
		s.avanzi_prox = []
		mescola(s, s.mazzo)
		for p in POT:
			if int(s.opris[p]) > 0:
				s.opris[p] = 0
		nota(s, "Nuovo decennio: entrano nel mazzo le carte del %s decennio." % ["", "secondo", "terzo"][decennio(s) - 1])
	# vantaggi dei bot
	for p in ordine(s):
		if not e_bot(s, p):
			continue
		if t in [3, 6, 9]:
			_mris(s, p, 1)
		if diff >= 1 and t in [2, 5, 8]:
			_prest(s, p, 1)
		if diff >= 2 and t in [1, 4, 7]:
			_opris(s, p, 1)
	# carte
	var modo: String = s.cfg.modo
	for p in POT:
		var n := 4
		if e_bot(s, p):
			n = 0 if modo == "3" else 3
		elif modo == "3":
			n = 5
		for k in n:
			var c = _pesca(s)
			if c != null:
				s.mano[p].append(c)
	if t == 5:
		for p in giocatori(s):
			if not s.ob[p].mazzo.is_empty():
				s.ob[p].mano.append(s.ob[p].mazzo.pop_back())
		nota(s, "Turno 5: ogni giocatore pesca un terzo obiettivo.")

func _fine_turno(s: Dictionary) -> void:
	var t: int = int(s.turno)
	if t in [3, 6, 9]:
		for r in s.modr:
			for p in POT:
				s.modr[r][p] = 0
	for k in ["pace", "sumatra", "netanyahu"]:
		if s.perm.has(k):
			s.perm.erase(k)
	if s.perm.has("dissenso") and t >= int(s.perm.dissenso):
		s.perm.erase("dissenso")
	# vittoria
	var vinc := []
	var motivi := {}
	for p in POT:
		if e_bot(s, p):
			if t <= 8:
				var tutte := true
				for r in Dati.BOT_REG[p]:
					if not controlla_reg(s, p, r):
						tutte = false
				if tutte:
					vinc.append(p)
					motivi[p] = "controlla le sue tre regioni"
		elif t >= 2 and t <= 8 and s.ob[p].dich.size() >= soglia_ob(s):
			vinc.append(p)
			motivi[p] = "ha realizzato %d obiettivi" % s.ob[p].dich.size()
	if not vinc.is_empty():
		var ord := ordine(s).filter(func(x): return x in vinc)
		var primi := [ord[0]]
		for k in range(1, ord.size()):
			if s.pv[ord[k]] == s.pv[ord[0]] and s.prest[ord[k]] == s.prest[ord[0]] and media_di(s, ord[k]) == media_di(s, ord[0]):
				primi.append(ord[k])
		s.fine = {"vince": primi, "motivo": "Vittoria automatica al turno %d: %s %s." % [t, NB[primi[0]], motivi[primi[0]]]}
		nota(s, s.fine.motivo)

func soglia_ob(s: Dictionary) -> int:
	return [2, 3, 4][int(s.cfg.get("diff", 0))] if s.cfg.modo == "solo" else 2

func _fine_pv(s: Dictionary) -> void:
	var ord := ordine(s)
	var primi := [ord[0]]
	for k in range(1, 4):
		if s.pv[ord[k]] == s.pv[ord[0]] and s.prest[ord[k]] == s.prest[ord[0]] and media_di(s, ord[k]) == media_di(s, ord[0]):
			primi.append(ord[k])
	s.fine = {"vince": primi, "motivo": "Fine del turno 9: %s ha più Punti Vittoria (%d)." % [NB[primi[0]], s.pv[primi[0]]]}
	nota(s, s.fine.motivo)

# ---------------------------------------------------------------- scambi di carte
func _f_scambio(s: Dictionary, fr: Dictionary) -> void:
	var p: String = fr.p
	if int(fr.n) <= 0 or s.avanzi.is_empty():
		_via(s, fr)
		return
	if int(fr.presa) == 0:
		var opz := [{"a": "basta", "t": "Non scambiare"}]
		if s.mano[p].any(func(c): return CA[c].k != "crisi"):
			for c in s.avanzi:
				opz.append({"a": "prendi", "c": c, "t": "Prendi: " + CA[c].it})
		_chiedi(s, "scambio", p, "Scambio con la pila degli avanzi (ancora %d)" % int(fr.n), opz)
	else:
		var opz := []
		for c in s.mano[p]:
			if CA[c].k != "crisi":
				opz.append({"a": "dai", "c": c, "t": "Scarta: " + CA[c].it})
		_chiedi(s, "scambio_dai", p, "Scegli la carta da scartare in cambio di «%s»" % CA[int(fr.presa)].it, opz, false)

func _s_scambio(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var p: String = fr.p
	match o.a:
		"basta":
			fr.n = 0
		"prendi":
			fr.presa = o.c
		"dai":
			s.avanzi.erase(fr.presa)
			s.mano[p].append(fr.presa)
			s.mano[p].erase(o.c)
			_scarta(s, o.c)
			nota(s, "%s scambia una carta con la pila degli avanzi." % NB[p])
			fr.presa = 0
			fr.n = int(fr.n) - 1

func _f_regalo(s: Dictionary, fr: Dictionary) -> void:
	var p: String = fr.p
	var opz := []
	for c in s.mano[p]:
		if CA[c].k != "crisi":
			opz.append({"c": c, "t": "Dai: " + CA[c].it})
	if opz.is_empty():
		_via(s, fr)
		return
	_chiedi(s, "regalo", p, "Scegli la carta da dare al bot %s" % NB[fr.bot], opz, false)

func _s_regalo(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	s.mano[fr.p].erase(o.c)
	s.mano[fr.bot].append(o.c)
	nota(s, "%s passa una carta al bot %s." % [NB[fr.p], NB[fr.bot]])
	_via(s, fr)

func _f_alleati(s: Dictionary, fr: Dictionary) -> void:
	for p in [fr.a, fr.b]:
		if not fr.da.has(p):
			var opz := []
			for c in s.mano[p]:
				if CA[c].k != "crisi":
					opz.append({"c": c, "p": p, "t": "Dai: " + CA[c].it})
			if opz.is_empty():
				fr.da[p] = 0
				continue
			_chiedi(s, "alleati", p, "Scambio fra alleati: scegli la carta da dare a %s" % NB[AL[p]], opz, false)
			return
	for p in [fr.a, fr.b]:
		var c: int = int(fr.da[p])
		if c != 0:
			s.mano[p].erase(c)
			s.mano[AL[p]].append(c)
	nota(s, "%s e %s si scambiano una carta." % [NB[fr.a], NB[fr.b]])
	_via(s, fr)

func _s_alleati(_s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	fr.da[o.p] = o.c

# ---------------------------------------------------------------- round: scelta e ordine delle carte
## Opzioni di gioco di una carta per un giocatore: "ev" evento, "op" punti operazione
func modi_carta(s: Dictionary, p: String, c: int) -> Array:
	var d: Dictionary = CA[c]
	if d.k == "crisi":
		return ["ev"]
	if d.k == "neg" or (d.p != "N" and d.p != p):
		return ["op"]
	var out := []
	if puo_evento(s, p, c):
		out.append("ev")
	out.append("op")
	return out

func guerra_possibile(s: Dictionary, c: int) -> bool:
	var d: Dictionary = CA[c]
	if d.has("req") and not _fatto(s, d.req):
		return false
	for id in d.gp:
		if ctrl(s, id) != d.p:
			return true
	return false

## Il giocatore può scegliere di giocare la carta (sua o neutrale) come evento
func puo_evento(s: Dictionary, p: String, c: int) -> bool:
	var d: Dictionary = CA[c]
	if p in d.get("non", []) or c in s.no_ev[p]:
		return false
	if d.has("req") and not _fatto(s, d.req):
		return false
	if d.k == "guerra":
		return guerra_possibile(s, c)
	if c == 96 and s.perm.has("sanzioni"):
		return false
	if c == 73 and not s.acc[p]["SEA"]:
		return false
	if c == 64 and not s.acc[p]["AFR"]:
		return false
	if c == 62:
		for r in Dati.REGIONI:
			if not s.acc[p][r] and not (p == "CN" and r == "EUR"):
				return true
		return false
	return true

func _fatto(s: Dictionary, nome: String) -> bool:
	return s.perm.has(nome) or s.perm.has("f_" + nome)

func _f_round(s: Dictionary, fr: Dictionary) -> void:
	match int(fr.passo):
		0:
			if int(fr.i) >= 4:
				fr.passo = 1
				return
			var p: String = POT[int(fr.i)]
			if s.mano[p].is_empty():
				fr.i = int(fr.i) + 1
				return
			if e_bot(s, p):
				_bot_gioca(s, p)
				fr.i = int(fr.i) + 1
				return
			var rimasti: int = 4 - int(s.round)
			var crisi := 0
			for c in s.mano[p]:
				if CA[c].k == "crisi":
					crisi += 1
			var obbligo: bool = crisi >= rimasti or crisi >= s.mano[p].size()
			var opz := []
			for c in s.mano[p]:
				if obbligo and CA[c].k != "crisi":
					continue
				for m in modi_carta(s, p, c):
					opz.append({"c": c, "m": m, "r": false, "t": "%s: %s" % [CA[c].it, "evento" if m == "ev" else "punti operazione"]})
					if int(s.opris[p]) > 0:
						opz.append({"c": c, "m": m, "r": true, "t": "%s: %s + riserva OP" % [CA[c].it, "evento" if m == "ev" else "punti operazione"]})
			_chiedi(s, "carta", p, "Round %d: scegli la carta da giocare e come" % int(s.round), opz, false)
		1:
			# ordine: prima gli eventi (crisi in testa), poi le carte per OP; dal valore più alto
			var ord := ordine(s)
			var g: Array = s.giocate
			g.sort_custom(func(a, b):
				var ka := _chiave(a, ord)
				var kb := _chiave(b, ord)
				for k in ka.size():
					if ka[k] != kb[k]:
						return ka[k] < kb[k]
				return false)
			var righe := []
			for e in g:
				righe.append("%s «%s» (%s)" % [NB[e.p], CA[int(e.c)].it, "evento" if e.m == "ev" else "OP"])
			nota(s, "Round %d. Carte rivelate: %s." % [int(s.round), "; ".join(righe)])
			fr.passo = 2
			fr.i = 0
		2:
			if int(fr.i) >= s.giocate.size():
				_via(s, fr)
				return
			var e: Dictionary = s.giocate[int(fr.i)]
			fr.i = int(fr.i) + 1
			s.pila.append({"f": "risolvi", "e": e, "passo": 0, "vi": 0})

func _chiave(e: Dictionary, ord: Array) -> Array:
	var c: int = int(e.c)
	var val: int = Carte.op_alto(c) + (1 if e.r else 0)
	return [0 if e.m == "ev" else 1, 0 if CA[c].k == "crisi" else 1, -val, ord.find(e.p)]

func _s_round(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var p: String = POT[int(fr.i)]
	_metti_giocata(s, p, int(o.c), o.m, o.r)
	fr.i = int(fr.i) + 1

func _metti_giocata(s: Dictionary, p: String, c: int, m: String, r: bool) -> void:
	s.mano[p].erase(c)
	if r:
		s.opris[p] = 0
	s.giocate.append({"p": p, "c": c, "m": m, "r": r, "fatta": false})

## I bot giocano una carta a caso; il modo dipende dalla carta (regola 6.4)
func _bot_gioca(s: Dictionary, p: String) -> void:
	var mano: Array = s.mano[p]
	var rimasti: int = 4 - int(s.round)
	var crisi := mano.filter(func(c): return CA[c].k == "crisi")
	var c: int
	if crisi.size() >= rimasti or crisi.size() >= mano.size():
		c = crisi[rnd(s, crisi.size())]
	else:
		c = mano[rnd(s, mano.size())]
	var d: Dictionary = CA[c]
	var m := "op"
	if d.k == "crisi":
		m = "ev"
	elif d.k == "neg":
		m = "op"
	elif d.p == p:
		m = "ev" if puo_evento(s, p, c) and evento_utile(s, p, c) else "op"
	elif d.p == "N":
		if c in Dati.BOT_EVENTO_N[p] and puo_evento(s, p, c) and evento_utile(s, p, c):
			m = "ev"
			if c == 62 and decennio(s) > 1:
				m = "op"
	_metti_giocata(s, p, c, m, int(s.opris[p]) > 0)

## Almeno un effetto dell'evento si può applicare (i bot altrimenti giocano la carta per i punti)
func evento_utile(s: Dictionary, p: String, c: int) -> bool:
	for e in CA[c].ev:
		match e[0]:
			"ctrl", "ctrl_stab", "pos":
				for id in e[1]:
					if ctrl(s, id) != p and ev_ok(s, p, id):
						return true
			"ctrl_o_stab":
				return true
			"scegli":
				if not _eleggibili(s, p, e[2], e[3], e[4]).is_empty():
					return true
			"scegli_reg":
				if not _eleggibili(s, p, _paesi_reg(s, p, e[2]), e[3], e[4]).is_empty():
					return true
			"destab_se", "destab_per", "libera", "libera_se", "annulla":
				pass
			"prest", "media", "mris":
				if int(e[1]) > 0 and not dissenso(s, p):
					return true
			_:
				return true
	return false

# ---------------------------------------------------------------- risoluzione di una carta
func _f_risolvi(s: Dictionary, fr: Dictionary) -> void:
	var e: Dictionary = fr.e
	var p: String = e.p
	var c: int = int(e.c)
	var d: Dictionary = CA[c]
	match int(fr.passo):
		0:
			s.fase = "carta"
			fr.P = p if d.p == "N" else d.p
			fr.ev = false
			fr.ops = 0
			fr.vetata = false
			if e.m == "ev":
				fr.ev = true
			else:
				fr.ops = Carte.op_alto(c)
				if d.k == "guerra":
					if d.p == p:
						fr.ev = false
					else:
						fr.ev = guerra_possibile(s, c)
						if not fr.ev:
							fr.ops = Carte.op_basso(c)
				elif d.k == "neg":
					fr.ev = true
					if d.p != "N" and d.p != p:
						fr.ops = Carte.op_basso(c)
				elif d.p != "N" and d.p != p:
					fr.ev = true
				if fr.ev and d.has("req") and not _fatto(s, d.req):
					fr.ev = false
				if fr.ev and c == 96 and s.perm.has("sanzioni"):
					fr.ev = false
			s.carta_att = {"p": p, "c": c, "m": e.m, "r": e.r}
			nota(s, "%s gioca «%s» %s." % [NB[p], d.it, ("come evento" if e.m == "ev" else "per %d OP" % (min(4, int(fr.ops) + (1 if e.r else 0)))) + (", poi l'evento (%s)" % NB[fr.P] if e.m == "op" and fr.ev else "")])
			fr.passo = 1
			fr.vord = ordine(s)
			fr.vi = 0
		1:  # veto
			if not fr.ev or d.k == "crisi" or Carte.op_alto(c) >= 4 or d.get("nv", false):
				fr.passo = 2
				return
			while int(fr.vi) < 4:
				var q: String = fr.vord[int(fr.vi)]
				fr.vi = int(fr.vi) + 1
				if q == p and e.m == "ev":
					continue
				var segn := veti_usabili(s, q, c)
				if segn.is_empty():
					continue
				if fr.P == q and d.k != "neg":
					continue  # nessuno blocca un proprio evento favorevole
				var opz := [{"v": "", "q": q, "t": "Nessun veto"}]
				for m in segn:
					opz.append({"v": m, "q": q, "costo": costo_veto(m, c), "t": "Veto (%s): %s" % [nome_veto(m), ("-%d PV" % costo_veto(m, c)) if costo_veto(m, c) > 0 else "senza costo"]})
				_chiedi(s, "veto", q, "Vuoi porre il veto all'evento «%s» (giocato da %s)?" % [d.it, NB[p]], opz, false)
				return
			fr.passo = 2
		2:  # punti operazione
			fr.passo = 3
			if e.m == "op":
				var n: int = int(fr.ops)
				if d.k == "guerra" and d.p != p and fr.vetata:
					n = Carte.op_basso(c)
				n = min(4, n + (1 if e.r else 0))
				if n > 0:
					s.pila.append(_fr_op(p, n, {"libero": true}, true, e.r))
		3:  # evento
			fr.passo = 4
			if fr.ev:
				s.pila.append({"f": "evento", "c": c, "P": fr.P, "g": p, "i": 0, "st": {}})
		4:  # punto di riserva dopo un evento
			fr.passo = 5
			if e.m == "ev" and e.r:
				s.pila.append(_fr_op(p, 1, {"libero": true}, true, true))
		5:
			e.fatta = true
			if not fr.get("tieni", false):
				_scarta(s, c)
			s.erase("carta_att")
			_via(s, fr)

func _s_risolvi(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	if str(o.v) == "":
		return
	var q: String = o.q
	var c: int = int(fr.e.c)
	var m = o.v
	if str(m) == "P":
		s.perm.erase("unsc")
	else:
		s.veti[q].erase(m)
		s.veto_usato[q] = true
	fr.ev = false
	fr.vetata = true
	fr.passo = 2
	nota(s, "%s pone il veto all'evento «%s» (%s)." % [NB[q], CA[c].it, nome_veto(m)])
	_pv(s, q, -int(o.costo), "costo politico del veto")

func nome_veto(m) -> String:
	if str(m) == "X":
		return "veto del primo decennio"
	if str(m) == "P":
		return "veto della Presidenza"
	return "veto da %d" % int(m)

func costo_veto(m, c: int) -> int:
	if str(m) == "P":
		return 0
	if str(m) == "X":
		return max(0, Carte.op_alto(c) - (1 if CA[c].p in ["CN", "EU"] else 0))
	return int(m)

## Segnalini veto che la potenza può usare contro la carta
func veti_usabili(s: Dictionary, q: String, c: int) -> Array:
	var d: Dictionary = CA[c]
	var out := []
	if d.k == "crisi" or Carte.op_alto(c) >= 4 or d.get("nv", false):
		return out
	if not s.veto_usato[q]:
		for m in s.veti[q]:
			if str(m) == "X":
				if decennio(s) == 1:
					out.append(m)
			elif int(m) >= Carte.op_alto(c):
				out.append(m)
	if s.perm.get("unsc", "") == q:
		out.append("P")
	return out

# ---------------------------------------------------------------- punti operazione
func _fr_op(p: String, n: int, vinc: Dictionary, carta: bool, con_ris: bool) -> Dictionary:
	return {"f": "op", "p": p, "n": n, "tot": n, "vinc": vinc, "carta": carta, "con_ris": con_ris, "tolti": {}, "presi": [],
		"spesi": {}, "regs": {}, "prest": false, "mdir": false, "mris": false, "opris": false}

func _f_op(s: Dictionary, fr: Dictionary) -> void:
	if int(fr.n) <= 0:
		_via(s, fr)
		return
	var opz := opz_op(s, fr)
	if opz.size() <= 1:
		nota(s, "%s non può spendere %d OP: perduti." % [NB[fr.p], int(fr.n)])
		_via(s, fr)
		return
	_chiedi(s, "op", fr.p, "%s: %d punti operazione da spendere" % [NB[fr.p], int(fr.n)], opz, false)

func _paesi_op(s: Dictionary, fr: Dictionary) -> Array:
	var v: Dictionary = fr.vinc
	if v.has("paesi"):
		return v.paesi
	if v.has("orbita"):
		return Dati.orbita_di(v.orbita)
	var out := []
	for id in PA:
		if not v.has("reg") or PA[id].reg in v.reg:
			out.append(id)
	return out

func _op_permesso(s: Dictionary, fr: Dictionary, id: String, costo: int) -> bool:
	var v: Dictionary = fr.vinc
	var n: int = int(fr.n)
	if costo > n:
		return false
	var reg: String = PA[id].reg
	if v.get("stab1", false) and stab(s, id, BL[fr.p]) != 1:
		return false
	if v.get("non_tutti", false):
		var qui: int = int(fr.spesi.get(id, 0))
		var altrove: int = int(fr.tot) - n - qui
		if altrove == 0 and qui + costo >= int(fr.tot):
			return false
	if v.get("ogni_reg", false):
		var servono := 0
		for r in ["EUR", "AFR"]:
			if r != reg and not fr.regs.has(r):
				servono += 1
		if n - costo < servono:
			return false
	if v.get("uno_per_reg", false) and (costo != 1 or fr.regs.has(reg)):
		return false
	return true

## Tutte le azioni possibili con i punti rimasti. L'ultima opzione è sempre "fine".
func opz_op(s: Dictionary, fr: Dictionary) -> Array:
	var p: String = fr.p
	var b: String = BL[p]
	var n: int = int(fr.n)
	var opz := []
	for id in _paesi_op(s, fr):
		if not op_ok(s, p, id, fr.carta):
			continue
		var c := ctrl(s, id)
		var tk = s.stab.get(id)
		var nome: String = PA[id].n
		var cp := costo_pos(s, p, id)
		if c == p:
			if not (id in fr.presi):
				if tk == null:
					if not (b == "B" and dest_perm(s, id)) and _op_permesso(s, fr, id, 1):
						opz.append({"a": "stab", "paese": id, "costo": 1, "t": "Stabilizza %s (1)" % nome})
				elif tk.b != b and _op_permesso(s, fr, id, 1):
					opz.append({"a": "togli", "paese": id, "costo": 1, "t": "Togli la destabilizzazione da %s (1)" % nome})
		elif c == "":
			if fr.tolti.has(id):
				# seconda posizione sulla stessa carta: colpo di stato
				var cg := _costo_golpe(s, p, id)
				if _golpe_lecito(s, fr, id) and _op_permesso(s, fr, id, cg):
					opz.append({"a": "golpe", "paese": id, "costo": cg, "t": "Colpo di stato in %s (%d)" % [nome, cg]})
			else:
				if _op_permesso(s, fr, id, cp[0]):
					opz.append({"a": "ctrl", "paese": id, "costo": cp[0], "t": "Controlla %s (%d)" % [nome, cp[0]]})
				if tk == null:
					if stab(s, id, b) >= 2 and not (b == "B" and dest_perm(s, id)) and not (b == "R" and dest_perm(s, id)) and _op_permesso(s, fr, id, 1):
						opz.append({"a": "destab", "paese": id, "costo": 1, "t": "Destabilizza %s (1)" % nome})
				elif tk.b != b and _op_permesso(s, fr, id, 1):
					opz.append({"a": "togli", "paese": id, "costo": 1, "t": "Togli la destabilizzazione da %s (1)" % nome})
		else:
			if _op_permesso(s, fr, id, cp[0]):
				opz.append({"a": "via", "paese": id, "costo": cp[0], "di": c, "t": "Togli il controllo di %s su %s (%d)" % [NB[c], nome, cp[0]]})
			if BL[c] != b:
				if tk == null:
					if stab(s, id, b) >= 2 and not dest_perm(s, id) and _op_permesso(s, fr, id, 1):
						opz.append({"a": "destab", "paese": id, "costo": 1, "di": c, "t": "Destabilizza %s (1)" % nome})
				elif tk.b != b and _op_permesso(s, fr, id, 1):
					opz.append({"a": "togli", "paese": id, "costo": 1, "di": c, "t": "Togli la stabilità da %s (1)" % nome})
			else:
				if tk == null:
					if not (b == "B" and dest_perm(s, id)) and _op_permesso(s, fr, id, 1):
						opz.append({"a": "stab", "paese": id, "costo": 1, "t": "Stabilizza %s dell'alleato (1)" % nome})
				elif tk.b != b and _op_permesso(s, fr, id, 1):
					opz.append({"a": "togli", "paese": id, "costo": 1, "t": "Togli la destabilizzazione da %s (1)" % nome})
	if fr.vinc.get("libero", false):
		var pr: int = int(s.prest[p])
		var cpr := 3 if (abs(pr) >= 4 or abs(pr + 1) >= 4) else 2
		if not fr.prest and pr < 5 and n >= cpr and not dissenso(s, p):
			opz.append({"a": "prest", "costo": cpr, "t": "Aumenta il Prestigio (%d)" % cpr})
		if not dissenso(s, p):
			if not fr.mdir and n >= 2 and media_di(s, p) < 5:
				opz.append({"a": "media", "costo": 2, "t": "Sposta i media di una posizione (2)"})
			if not fr.mris and int(s.mris[p]) <= 0:
				var txt := "Togli il segnalino media negativo (1)" if int(s.mris[p]) < 0 else ("Riserva media: con quella dell'alleato sposta i media (1)" if int(s.mris[AL[p]]) > 0 else "Metti una riserva media (1)")
				if not (int(s.mris[p]) == 0 and int(s.mris[AL[p]]) > 0 and media_di(s, p) >= 5):
					opz.append({"a": "mris", "costo": 1, "t": txt})
		if not fr.con_ris and not fr.opris and int(s.opris[p]) <= 0:
			opz.append({"a": "opris", "costo": 1, "t": "Togli la riserva OP negativa (1)" if int(s.opris[p]) < 0 else "Metti 1 punto in riserva OP (1)"})
	opz.append({"a": "fine", "costo": 0, "t": "Termina (rinuncia ai punti rimasti)"})
	return opz

func _costo_golpe(s: Dictionary, p: String, id: String) -> int:
	var o := orbita(s, id)
	if o != "" and BL[o] != BL[p]:
		return min(PA[id].sb, PA[id].sr)
	return costo_pos(s, p, id)[0]

func _golpe_lecito(s: Dictionary, fr: Dictionary, id: String) -> bool:
	var p: String = fr.p
	if int(s.colpi[p]) <= 0:
		return false
	var base := stab(s, id, BL[p])
	if base <= 2:
		return true
	return base == 3 and orbita(s, id) != "" and fr.tolti[id].get("destab", false)

func _s_op(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var p: String = fr.p
	var b: String = BL[p]
	var costo: int = int(o.costo)
	fr.n = int(fr.n) - costo
	if o.has("paese"):
		var id: String = o.paese
		fr.spesi[id] = int(fr.spesi.get(id, 0)) + costo
		fr.regs[PA[id].reg] = true
	match o.a:
		"fine":
			fr.n = 0
		"ctrl":
			var id: String = o.paese
			var usato: bool = costo_pos(s, p, id)[1]
			if usato:
				s.stab.erase(id)
			_ctrl_set(s, id, p)
			fr.presi.append(id)
		"via":
			var id: String = o.paese
			var q := ctrl(s, id)
			var cp := costo_pos(s, p, id)
			var tk = s.stab.get(id)
			var destab: bool = (cp[1] and tk != null and tk.t == "D") or (dest_perm(s, id) and b == "R")
			if cp[1]:
				s.stab.erase(id)
			_ctrl_set(s, id, "")
			fr.tolti[id] = {"q": q, "destab": destab}
			if e_bot(s, p) and e_bot(s, q):
				s.attacchi[p + PA[id].reg] = true
		"golpe":
			var id: String = o.paese
			var q: String = fr.tolti[id].q
			_ctrl_set(s, id, p)
			fr.presi.append(id)
			s.colpi[p] = int(s.colpi[p]) - 1
			nota(s, "Colpo di stato di %s in %s." % [NB[p], PA[id].n])
			var orb := orbita(s, id)
			if orb == "":
				_pv(s, p, 1 if stab(s, id, b) == 1 else 2, "per il colpo di stato")
			else:
				_pv(s, p, 2, "per il colpo di stato")
				if min(PA[id].sb, PA[id].sr) >= 2:
					if q == orb:
						_prest(s, orb, -1)
					if p == orb:
						_mris(s, p, 1)
			if int(s.colpi[p]) == 0:
				nota(s, "Terzo colpo di stato del turno per %s." % NB[p])
				_mris(s, p, -1)
		"stab":
			_stabilizza(s, o.paese, b)
		"destab":
			_destab(s, o.paese, b)
			if o.has("di") and e_bot(s, p) and e_bot(s, o.di):
				s.attacchi[p + PA[o.paese].reg] = true
		"togli":
			s.stab.erase(o.paese)
			nota(s, "%s toglie il segnalino stabilità da %s." % [NB[p], PA[o.paese].n])
			if o.has("di") and e_bot(s, p) and e_bot(s, o.di):
				s.attacchi[p + PA[o.paese].reg] = true
		"prest":
			fr.prest = true
			_prest(s, p, 1)
		"media":
			fr.mdir = true
			_media(s, b, 1)
		"mris":
			fr.mris = true
			_mris(s, p, 1)
		"opris":
			fr.opris = true
			_opris(s, p, 1)

# ---------------------------------------------------------------- eventi
func _f_evento(s: Dictionary, fr: Dictionary) -> void:
	var c: int = int(fr.c)
	var d: Dictionary = CA[c]
	var P: String = fr.P
	var ev: Array = d.ev
	if int(fr.i) == 0 and not fr.st.has("aperto"):
		fr.st.aperto = true
		for r in d.get("apre", []):
			_accesso(s, P, r)
	if int(fr.i) >= ev.size():
		s.perm["f_" + str(c)] = true
		_via(s, fr)
		return
	var e: Array = ev[int(fr.i)]
	fr.i = int(fr.i) + 1
	match e[0]:
		"pv":
			_pv(s, P, e[1])
		"pv_a":
			_pv(s, e[1], e[2])
		"prest":
			_prest(s, P, e[1])
		"prest_a":
			_prest(s, e[1], e[2])
		"media":
			if int(e[1]) > 0 and dissenso(s, P):
				nota(s, "Dissenso cinese: la Cina non può avanzare sui media.")
			else:
				_media(s, BL[P], e[1])
		"mris":
			_mris(s, P, e[1])
		"mris_a":
			_mris(s, e[1], e[2])
		"pv_se_reg":
			if controlla_reg(s, P, e[1]):
				_pv(s, P, e[2], "perché controlla " + Dati.REGIONI[e[1]].n)
		"pv_se_p":
			if fr.g == e[1]:
				_pv(s, fr.g, e[2])
		"pv_se_dec":
			if decennio(s) == int(e[1]):
				_pv(s, P, e[2])
		"pv_paese":
			_pv_paese(s, e[1])
		"ctrl":
			for id in e[1]:
				if ev_ok(s, P, id):
					_ctrl_set(s, id, P)
		"ctrl_stab":
			for id in e[1]:
				if ev_ok(s, P, id):
					_ctrl_set(s, id, P)
					s.stab.erase(id)
					_stabilizza(s, id, BL[P])
		"ctrl_o_stab":
			for id in e[1]:
				if ctrl(s, id) == P:
					if s.stab.get(id) == null or s.stab[id].b != BL[P]:
						_stabilizza(s, id, BL[P])
				elif ev_ok(s, P, id):
					_ctrl_set(s, id, P)
		"pos":
			for id in e[1]:
				if ev_ok(s, P, id):
					_pos(s, P, id)
		"pos_a":
			for id in e[2]:
				if ev_ok(s, e[1], id):
					_pos(s, e[1], id)
		"libera":
			for id in e[1]:
				_ctrl_set(s, id, "")
		"libera_se":
			for id in e[2]:
				if ctrl(s, id) == e[1]:
					_ctrl_set(s, id, "")
		"destab_se":
			for id in e[1]:
				var cc := ctrl(s, id)
				if (cc == "" or BL[cc] != BL[P]) and ev_ok(s, P, id):
					_destab_forza(s, id, BL[P])
		"destab_per":
			for id in e[1]:
				var cc := ctrl(s, id)
				if cc == "" or BL[cc] != e[2]:
					_destab_forza(s, id, e[2])
		"scegli":
			s.pila.append({"f": "scegli", "P": P, "k": int(e[1]), "lista": e[2], "az": e[3], "flt": e[4], "fatti": [], "c": c})
		"scegli_reg":
			s.pila.append({"f": "scegli", "P": P, "k": int(e[1]), "regs": e[2], "az": e[3], "flt": e[4], "fatti": [], "c": c})
		"op":
			s.pila.append(_fr_op(P, int(e[1]), e[2], false, true))
		"mod":
			_mod(s, e[1], int(e[2]), P if e[3] == "P" else e[3])
		"perm":
			match e[1]:
				"dissenso":
					s.perm.dissenso = int(s.turno) + 1
				"unsc":
					s.perm.unsc = P
				"sumatra":
					s.perm.sumatra = {"p": P, "turno": int(s.turno)}
				"netanyahu":
					s.perm.netanyahu = int(s.turno)
				_:
					s.perm[e[1]] = true
			nota(s, "Evento permanente: %s." % Carte.PERM.get(e[1], e[1]))
		"annulla":
			if s.perm.has(e[1]):
				s.perm.erase(e[1])
				nota(s, "Annullato l'effetto di «%s»." % Carte.PERM.get(e[1], e[1]))
		"sp":
			_speciale(s, fr, e[1])

func _destab_forza(s: Dictionary, id: String, blocco: String) -> void:
	var tk = s.stab.get(id)
	if tk != null and tk.b == blocco and tk.t == "D":
		return
	if tk != null:
		s.stab.erase(id)
		if tk.b != blocco:
			nota(s, "%s: tolto il segnalino stabilità del %s." % [PA[id].n, Dati.NOME_BLOCCO[tk.b]])
			return
	_destab(s, id, blocco)

func _accesso(s: Dictionary, p: String, reg: String) -> void:
	if not s.acc[p][reg] and not (p == "CN" and reg == "EUR"):
		s.acc[p][reg] = true
		nota(s, "%s ottiene l'accesso a: %s." % [NB[p], Dati.REGIONI[reg].n])

func _s_evento(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var P: String = fr.P
	match str(o.get("sp", "")):
		"pv_o_prest":
			if o.x == "pv":
				_pv(s, P, 3)
			else:
				_prest(s, P, 1)
		"regione":
			var reg: String = o.reg
			if o.per == "pace":
				s.perm.pace = {"reg": reg, "turno": int(s.turno)}
				nota(s, "Colloqui di pace in %s: per questo turno nessuno può influenzarla con carte giocate per OP." % Dati.REGIONI[reg].n)
			else:
				_accesso(s, P, reg)
			s.pila.append(_fr_op(P, 2, {"reg": [reg]}, false, true))
		"fakenews":
			s.perm.fakenews = {"p": P, "x": o.x}
			nota(s, "Fake news di %s: %s." % [NB[P], "al prossimo controllo del Prestigio gli avversari contano -1" if o.x == "prest" else "al prossimo Punteggio Globale i media contano 2 posizioni in più per il suo blocco"])
		"mod_scelta":
			_mod(s, o.reg, 1, P)
		"servizi_chi":
			fr.st.avv = o.q
			fr.i = int(fr.i) - 1
		"servizi":
			if int(o.c) == 0:
				s.pila.append(_fr_op(P, 2, {"libero": true}, true, true))
			else:
				var q: String = fr.st.avv
				s.mano[q].erase(o.c)
				s.mano[q].append(58)
				s.no_ev[q].append(58)
				for k in range(s.pila.size() - 1, -1, -1):
					if s.pila[k].f == "risolvi" and int(s.pila[k].e.c) == 58:
						s.pila[k].tieni = true
						break
				nota(s, "Servizi segreti: %s scambia questa carta con una di %s e la gioca subito." % [NB[P], NB[q]])
				s.pila.append({"f": "risolvi", "e": {"p": P, "c": int(o.c), "m": o.m, "r": false, "fatta": false}, "passo": 0, "vi": 0})

func _speciale(s: Dictionary, fr: Dictionary, nome: String) -> void:
	var P: String = fr.P
	var c: int = int(fr.c)
	var avv := POT.filter(func(x): return x != P)
	match nome:
		"avv_pv":
			s.pila.append({"f": "scegli_pot", "P": P, "k": 2, "tra": avv, "az": "pv1", "fatti": [], "t": "Scegli un avversario che riceve +1 PV"})
		"abm":
			for k in range(avv.size() - 1, -1, -1):
				s.pila.append({"f": "scegli", "P": avv[k], "k": 1, "regs": ["*"], "az": "destab", "flt": {"solo_blocco_avv": true}, "fatti": [], "c": c})
		"alqaeda":
			if not fr.st.has("alq"):
				fr.st.alq = true
				s.tmp_alq = 0
				fr.i = int(fr.i) - 1
				s.pila.append({"f": "scegli", "P": P, "k": 4, "lista": ["pakistan", "afghanistan", "syria", "jordan", "egypt", "iraq", "yemen", "lebanon", "libya", "mali", "somalia"], "az": "alq", "flt": {}, "fatti": [], "c": c})
			else:
				if int(s.get("tmp_alq", 0)) <= 2:
					_prest(s, P, -1)
				s.erase("tmp_alq")
		"pv_o_prest":
			_chiedi(s, "ev_scelta", P, "Crisi nucleare nordcoreana", [{"sp": "pv_o_prest", "x": "pv", "t": "+3 PV"}, {"sp": "pv_o_prest", "x": "pr", "t": "+1 Prestigio"}], false)
		"pace":
			var opz := []
			for r in Dati.ORDINE_REG:
				if s.acc[P][r]:
					opz.append({"sp": "regione", "per": "pace", "reg": r, "t": Dati.REGIONI[r].n})
			_chiedi(s, "ev_scelta", P, "Colloqui di pace: scegli la regione", opz, false)
		"missione":
			var opz := []
			for r in Dati.ORDINE_REG:
				if not s.acc[P][r] and not (P == "CN" and r == "EUR"):
					opz.append({"sp": "regione", "per": "missione", "reg": r, "t": Dati.REGIONI[r].n})
			if opz.is_empty():
				for r in Dati.ORDINE_REG:
					if s.acc[P][r]:
						opz.append({"sp": "regione", "per": "missione", "reg": r, "t": Dati.REGIONI[r].n})
			_chiedi(s, "ev_scelta", P, "Missione diplomatica: scegli la regione di cui ottenere l'accesso", opz, false)
		"kashmir":
			for id in ["india", "pakistan"]:
				var cc := ctrl(s, id)
				var favore: String = ("R" if BL[cc] == "B" else "B") if cc != "" else ("R" if BL[fr.g] == "B" else "B")
				_destab_forza(s, id, favore)
		"ebola":
			_pv_paese(s, "sudan" if int(s.modp.get("congo", 0)) > 0 else "congo")
		"cyber":
			s.pila.append({"f": "scegli_pot", "P": P, "k": 1, "tra": avv, "az": "mani", "fatti": [], "t": "Scegli l'avversario con cui scambiare la mano"})
		"corralito":
			if ctrl(s, "argentina") != "":
				_ctrl_set(s, "argentina", "")
			else:
				_pv_paese(s, "argentina")
		"boko":
			if ctrl(s, "nigeria") != "":
				_ctrl_set(s, "nigeria", "")
			else:
				_destab_forza(s, "nigeria", "R" if BL[fr.g] == "B" else "B")
		"fakenews":
			_chiedi(s, "ev_scelta", P, "Fake news", [
				{"sp": "fakenews", "x": "prest", "t": "Prossimo controllo del Prestigio: -1 Prestigio (virtuale) agli avversari"},
				{"sp": "fakenews", "x": "glob", "t": "Prossimo Punteggio Globale: -2 media (virtuali) al blocco avversario"}], false)
		"primavera":
			s.pila.append({"f": "scegli_pot", "P": P, "k": 1, "tra": avv, "az": "mod_MEA", "fatti": [], "t": "Scegli l'avversario che riceve -1 PV in Medio Oriente"})
			s.pila.append({"f": "scegli_pot", "P": P, "k": 1, "tra": avv, "az": "mod_AFR", "fatti": [], "t": "Scegli l'avversario che riceve -1 PV in Africa"})
		"populisti":
			var lista := ["venezuela", "ecuador", "bolivia", "nicaragua"]
			if not fr.st.has("pop"):
				fr.st.pop = true
				fr.i = int(fr.i) - 1
				var tutti: bool = lista.all(func(id): return ctrl(s, id) == P)
				s.pila.append({"f": "scegli", "P": P, "k": 2, "lista": lista, "az": "stab" if tutti else "ctrl", "flt": {}, "fatti": [], "c": c})
			else:
				_chiedi(s, "ev_scelta", P, "Governi populisti: dove mettere il modificatore +1 PV", [
					{"sp": "mod_scelta", "reg": "SAM", "t": "Sud America"}, {"sp": "mod_scelta", "reg": "CAM", "t": "America Centrale"}], false)
		"brics":
			s.pila.append({"f": "scegli", "P": P, "k": 3, "lista": ["brazil", "sudafrica", "india"], "az": "pos", "flt": {"ripeti": true, "no_cina": true}, "fatti": [], "c": c})
		"gazprom":
			var n := 2 if ctrl(s, "caucaso") == P else 0
			for id in ["baltici", "ukraine", "belarus", "kazakhstan"]:
				if ctrl(s, id) == P:
					n += 1
			_pv(s, P, n, "per Gazprom")
		"petrolio":
			var era: bool = ctrl(s, "algeria") == P
			_ctrl_set(s, "algeria", P)
			if era:
				_pos(s, P, "libya")
				_pos(s, P, "nigeria")
			else:
				s.pila.append({"f": "scegli", "P": P, "k": 1, "lista": ["libya", "nigeria"], "az": "pos", "flt": {}, "fatti": [], "c": c})
		"brexit":
			s.pila.append({"f": "scegli", "P": "RU", "k": 2, "lista": ["bulgaria", "romania", "cechia", "hungary", "baltici", "poland", "slovakia"], "az": "destab", "flt": {"anche1": true}, "fatti": [], "c": c})
		"servizi":
			if not fr.st.has("avv"):
				var opz := []
				for q in avv:
					if not s.mano[q].is_empty():
						opz.append({"sp": "servizi_chi", "q": q, "t": "Esamina la mano di " + NB[q]})
				if opz.is_empty():
					s.pila.append(_fr_op(P, 2, {"libero": true}, true, true))
				else:
					_chiedi(s, "ev_scelta", P, "Servizi segreti: scegli un avversario", opz, false)
			else:
				var q: String = fr.st.avv
				var opz := [{"sp": "servizi", "c": 0, "t": "Non scambiare: gioca Servizi segreti per 2 OP"}]
				for c2 in s.mano[q]:
					for m in modi_carta(s, P, c2):
						opz.append({"sp": "servizi", "c": c2, "m": m, "t": "Prendi «%s» e giocala %s" % [CA[c2].it, "come evento" if m == "ev" else "per i punti operazione"]})
				_chiedi(s, "ev_scelta", P, "Mano di %s: scegli se scambiare" % NB[q], opz, false)

# ---------------------------------------------------------------- scelta di paesi per un evento
func _paesi_reg(s: Dictionary, p: String, regs: Array) -> Array:
	var out := []
	for id in PA:
		if (regs.has("*") or PA[id].reg in regs) and s.acc[p][PA[id].reg]:
			out.append(id)
	return out

func _eleggibili(s: Dictionary, p: String, lista: Array, az: String, flt: Dictionary, fatti := []) -> Array:
	var out := []
	var b: String = BL[p]
	for id in lista:
		if id in fatti and not flt.get("ripeti", false):
			continue
		if not ev_ok(s, p, id):
			continue
		var c := ctrl(s, id)
		var d: Dictionary = PA[id]
		var o := orbita(s, id)
		if flt.get("solo_nc", false) and c != "":
			continue
		if flt.get("solo_avv", false) and (c == "" or c == p):
			continue
		if flt.get("solo_miei", false) and c != p:
			continue
		if flt.get("solo_blocco_avv", false) and (c == "" or BL[c] == b):
			continue
		if flt.has("stab_max") and stab(s, id, b) > int(flt.stab_max):
			continue
		if flt.get("no_geo", false) and d.t >= 2:
			continue
		if flt.get("no_pr", false) and d.t == 3:
			continue
		if flt.get("no_orbit_avv", false) and o != "" and o != p:
			continue
		if flt.has("alta_max") and max(d.sb, d.sr) > int(flt.alta_max):
			continue
		if flt.get("no_orbit34", false) and o != "" and max(d.sb, d.sr) == 4:
			continue
		if flt.get("no_cina", false) and c == "CN":
			continue
		var tk = s.stab.get(id)
		match az:
			"ctrl", "pos":
				if c == p:
					continue
			"libera":
				if c == "":
					continue
			"destab":
				if c != "" and BL[c] == b:
					continue
				if tk != null and tk.b == b:
					continue
				if tk == null and ((stab(s, id, b) < 2 and not flt.get("anche1", false)) or dest_perm(s, id)):
					continue
			"stab":
				if c == "" or BL[c] != b:
					continue
				if tk != null and tk.b == b:
					continue
				if tk == null and b == "B" and dest_perm(s, id):
					continue
		out.append(id)
	return out

const VERBI := {"ctrl": "Controlla", "pos": "+1 posizione in", "libera": "Rendi non controllato", "destab": "Destabilizza", "stab": "Stabilizza", "alq": "Scegli"}

func _f_scegli(s: Dictionary, fr: Dictionary) -> void:
	var P: String = fr.P
	if fr.fatti.size() >= int(fr.k):
		_via(s, fr)
		return
	var lista: Array = fr.lista if fr.has("lista") else _paesi_reg(s, P, fr.regs)
	var el := _eleggibili(s, P, lista, "" if fr.az == "alq" else fr.az, fr.flt, fr.fatti)
	if el.is_empty():
		_via(s, fr)
		return
	var opz := []
	for id in el:
		var az: String = fr.az
		if az == "ctrl" and id in fr.flt.get("solo_pos", []):
			az = "pos"
		opz.append({"paese": id, "az": az, "t": "%s %s" % [VERBI[az], PA[id].n]})
	var rest: int = int(fr.k) - fr.fatti.size()
	# quando non c'è scelta (bisogna prenderli tutti) si applica senza chiedere
	if el.size() <= rest and not fr.flt.get("ripeti", false):
		_s_scegli(s, fr, opz[0])
		return
	_chiedi(s, "paese", P, "«%s»: scegli un paese (%d di %d)" % [CA[int(fr.c)].it, fr.fatti.size() + 1, int(fr.k)], opz, false)

func _s_scegli(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var P: String = fr.P
	var id: String = o.paese
	fr.fatti.append(id)
	var apre: Dictionary = CA[int(fr.c)].get("apre_se", {})
	if apre.has(id):
		_accesso(s, P, apre[id])
	match o.az:
		"ctrl":
			_ctrl_set(s, id, P)
		"pos":
			_pos(s, P, id)
		"libera":
			_ctrl_set(s, id, "")
		"destab":
			_destab_forza(s, id, BL[P])
		"stab":
			_stabilizza(s, id, BL[P])
		"alq":
			if ctrl(s, id) == P:
				_ctrl_set(s, id, "")
				s.tmp_alq = int(s.get("tmp_alq", 0)) + 1
			else:
				nota(s, "Al-Qaida: %s non è sotto il controllo degli USA." % PA[id].n)

func _f_scegli_pot(s: Dictionary, fr: Dictionary) -> void:
	if fr.fatti.size() >= int(fr.k):
		_via(s, fr)
		return
	var opz := []
	for q in fr.tra:
		if not (q in fr.fatti):
			opz.append({"q": q, "t": Dati.NOME[q]})
	if opz.is_empty():
		_via(s, fr)
		return
	_chiedi(s, "potenza", fr.P, fr.t, opz, false)

func _s_scegli_pot(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var q: String = o.q
	var P: String = fr.P
	fr.fatti.append(q)
	match fr.az:
		"pv1":
			_pv(s, q, 1)
		"mod_AFR":
			_mod(s, "AFR", -1, q)
		"mod_MEA":
			_mod(s, "MEA", -1, q)
		"mani":
			var t: Array = s.mano[P]
			s.mano[P] = s.mano[q]
			s.mano[q] = t
			nota(s, "Guerra cibernetica: %s e %s si scambiano le mani." % [NB[P], NB[q]])

# ---------------------------------------------------------------- controllo del prestigio (turni 2, 5, 8)
func media_eff(s: Dictionary, per: String) -> int:
	var m: int = int(s.media)
	if s.perm.has("fakenews") and s.perm.fakenews.x == per and per == "glob":
		m += 2 if BL[s.perm.fakenews.p] == "B" else -2
	return clampi(m, -5, 5)

func _f_prestigio(s: Dictionary, fr: Dictionary) -> void:
	s.fase = "prestigio"
	if int(fr.passo) == 0:
		fr.passo = 1
		nota(s, "Controllo del Prestigio. Media: %s." % testo_media(s))
	if int(fr.i) < 4:
		var p: String = fr.ord[int(fr.i)]
		fr.i = int(fr.i) + 1
		var m: int = int(s.media) if BL[p] == "B" else -int(s.media)
		var sposta := 0 if m <= 0 else (1 if m <= 3 else 2)
		var pos: int = int(s.prest[p]) + sposta
		if s.perm.has("fakenews") and s.perm.fakenews.x == "prest" and s.perm.fakenews.p != p:
			pos -= 1
		pos = clampi(pos, -5, 5)
		var v: Array = Dati.PRESTIGIO[abs(pos)]
		var sg := 1 if pos > 0 else -1
		nota(s, "%s: Prestigio %s%s." % [NB[p], _segno(s.prest[p]), (" (conta come %s)" % _segno(pos)) if pos != int(s.prest[p]) else ""])
		_pv(s, p, sg * int(v[0]), "dal Prestigio")
		match v[1]:
			"op":
				_opris(s, p, sg)
			"mr":
				_mris(s, p, sg)
			"op2":
				if sg > 0:
					s.pila.append(_fr_op(p, 2, {"uno_per_reg": true}, false, true))
				else:
					s.pila.append({"f": "paga", "p": p, "deb": 2})
		return
	# bonus del primo in classifica, se è solo
	var primo := ""
	var mx := -99
	var pari := false
	for p in POT:
		if int(s.prest[p]) > mx:
			mx = int(s.prest[p])
			primo = p
			pari = false
		elif int(s.prest[p]) == mx:
			pari = true
	if not pari:
		_pv(s, primo, 3, "come unica potenza in testa al Prestigio")
	if s.perm.has("fakenews") and s.perm.fakenews.x == "prest":
		s.perm.erase("fakenews")
	_via(s, fr)

func _s_prestigio(_s: Dictionary, _fr: Dictionary, _o: Dictionary) -> void:
	pass

## Prestigio a -5: 2 OP da pagare togliendo il proprio controllo
func _f_paga(s: Dictionary, fr: Dictionary) -> void:
	var p: String = fr.p
	var opz := []
	for id in s.ctrl:
		if s.ctrl[id] == p:
			opz.append({"paese": id, "val": stab(s, id, BL[p]), "t": "Rinuncia a %s (vale %d)" % [PA[id].n, stab(s, id, BL[p])]})
	if int(fr.deb) <= 0 or opz.is_empty():
		_via(s, fr)
		return
	_chiedi(s, "paga", p, "Prestigio a -5: devi togliere il tuo controllo per %d OP" % int(fr.deb), opz, false)

func _s_paga(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	fr.deb = int(fr.deb) - int(o.val)
	_ctrl_set(s, o.paese, "")

# ---------------------------------------------------------------- punteggio globale (turni 3, 6, 9)
## Opzioni del vantaggio dei media per una potenza: liv 1 (posizioni 1-2), 2 (3-4), 3 (5)
func opz_media(s: Dictionary, p: String, liv: int) -> Array:
	var opz := []
	for id in PA:
		var c := ctrl(s, id)
		var d: Dictionary = PA[id]
		if c == p or c == AL[p] or not ev_ok(s, p, id):
			continue
		if orbita(s, id) == p:
			if liv >= 2 or min(d.sb, d.sr) <= 2:
				opz.append({"a": "pos", "paese": id, "t": "+1 posizione in %s (tua ORBITA)" % d.n})
		elif c != "" and s.acc[p][d.reg]:
			var ok := false
			if liv == 1:
				ok = d.t == 1 and orbita(s, id) == "" and max(d.sb, d.sr) == 1
			elif liv == 2:
				ok = d.t == 1
			else:
				ok = d.t < 3
			if ok:
				opz.append({"a": "via", "paese": id, "di": c, "t": "Togli il controllo di %s su %s" % [NB[c], d.n]})
	return opz

func _f_globale(s: Dictionary, fr: Dictionary) -> void:
	s.fase = "punteggio"
	match int(fr.passo):
		0:
			var m := media_eff(s, "glob")
			nota(s, "Punteggio Globale. Media: %s%s." % [testo_media(s), " (con le Fake news: %d)" % m if m != int(s.media) else ""])
			fr.m = m
			fr.passo = 1
			fr.i = 0
			fr.volte = 0
		1:  # vantaggi dei media
			var m: int = int(fr.m)
			if m == 0 or int(fr.i) >= 4:
				fr.passo = 2
				return
			var p: String = fr.ord[int(fr.i)]
			if (BL[p] == "B") != (m > 0):
				fr.i = int(fr.i) + 1
				return
			var liv := 1 if abs(m) <= 2 else (2 if abs(m) <= 4 else 3)
			var opz := opz_media(s, p, liv)
			if int(fr.volte) == 1:
				opz = opz.filter(func(o): return o.a == "pos")
			if opz.is_empty():
				fr.i = int(fr.i) + 1
				fr.volte = 0
				return
			opz.append({"a": "no", "t": "Nessun vantaggio"})
			_chiedi(s, "media_bonus", p, "Vantaggio dei media per %s" % NB[p], opz, false)
		2:
			for reg in Dati.ORDINE_REG:
				var c := conta_reg(s, reg)
				var righe := []
				for p in fr.ord:
					if c[p][1] != 0:
						s.pv[p] = max(0, int(s.pv[p]) + int(c[p][1]))
						righe.append("%s %s (%d paesi)" % [NB[p], _segno(c[p][1]), c[p][0]])
				nota(s, "%s: %s." % [Dati.REGIONI[reg].n, ", ".join(righe) if not righe.is_empty() else "nessun punto"])
				for p in POT:
					if controlla_reg(s, p, reg):
						_pv(s, p, premio_reg(s, p, reg), "per il controllo di " + Dati.REGIONI[reg].n)
			if s.perm.has("fakenews") and s.perm.fakenews.x == "glob":
				s.perm.erase("fakenews")
			_via(s, fr)

func premio_reg(s: Dictionary, p: String, reg: String) -> int:
	if e_bot(s, p):
		var k: int = Dati.BOT_REG[p].find(reg)
		if k == 0 or k == 1:
			return Dati.BOT_PREMIO[p][k][int(s.cfg.get("diff", 0))]
	return int(Dati.REGIONI[reg].premio[p])

func _s_globale(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var p: String = fr.ord[int(fr.i)]
	var liv3: bool = abs(int(fr.m)) >= 5
	match o.a:
		"no":
			fr.i = int(fr.i) + 1
			fr.volte = 0
			return
		"pos":
			nota(s, "Vantaggio dei media: %s muove di una posizione in %s." % [NB[p], PA[o.paese].n])
			_pos(s, p, o.paese)
		"via":
			nota(s, "Vantaggio dei media: %s toglie il controllo in %s." % [NB[p], PA[o.paese].n])
			_ctrl_set(s, o.paese, "")
	if liv3 and o.a == "pos" and int(fr.volte) == 0:
		fr.volte = 1
	else:
		fr.i = int(fr.i) + 1
		fr.volte = 0

func _sottoregioni(s: Dictionary) -> void:
	for id in Dati.SOTTO:
		if s.sub.has(id):
			continue
		var d: Dictionary = Dati.SOTTO[id]
		var p := ctrl(s, d.p[0])
		if p == "" or int(d.premio[p]) == 0:
			continue
		var tutti := true
		for q in d.p:
			if ctrl(s, q) != p:
				tutti = false
		if tutti:
			s.sub[id] = p
			_pv(s, p, int(d.premio[p]), "per la sottoregione " + d.n)

# ---------------------------------------------------------------- dichiarazione degli obiettivi
func _f_dichiara(s: Dictionary, fr: Dictionary) -> void:
	var g := ordine(s).filter(func(x): return not e_bot(s, x))
	if int(fr.i) >= g.size():
		_via(s, fr)
		return
	var p: String = g[int(fr.i)]
	var opz := []
	for n in s.ob[p].mano:
		if not (n in s.ob[p].dich) and ob_ok(s, p, n):
			opz.append({"ob": n, "p": p, "t": "Dichiara: %s (%d PV)" % [Dati.OBIETTIVI[n].t, Dati.OBIETTIVI[n].pv]})
	if opz.is_empty():
		fr.i = int(fr.i) + 1
		return
	opz.append({"ob": 0, "p": p, "t": "Non dichiarare per ora"})
	_chiedi(s, "dichiara", p, "Hai realizzato un obiettivo: vuoi dichiararlo?", opz, false)

func _s_dichiara(s: Dictionary, fr: Dictionary, o: Dictionary) -> void:
	var p: String = o.p
	fr.i = int(fr.i) + 1
	if int(o.ob) == 0:
		return
	s.ob[p].dich.append(o.ob)
	nota(s, "%s dichiara l'obiettivo: %s." % [NB[p], Dati.OBIETTIVI[int(o.ob)].t])
	if s.cfg.modo != "solo":
		_pv(s, p, int(Dati.OBIETTIVI[int(o.ob)].pv), "per l'obiettivo")
