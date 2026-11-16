## New Cold War: interfaccia. La mappa a tutto schermo con sopra la barra delle potenze,
## il pannello delle decisioni a destra, la mano di carte in basso e i riquadri a comparsa.
extends Control

const F_TIT := preload("res://assets/font/BebasNeue-Regular.ttf")
const F_TXT := preload("res://assets/font/BarlowCondensed-Medium.ttf")
const F_GRASSO := preload("res://assets/font/BarlowCondensed-SemiBold.ttf")
const F_CORS := preload("res://assets/font/BarlowCondensed-SemiBoldItalic.ttf")

const C_NOTTE := Color(0.07, 0.11, 0.18)
const C_PAN := Color(0.09, 0.15, 0.25, 0.96)
const C_PAN2 := Color(0.13, 0.21, 0.33)
const C_BORDO := Color(0.42, 0.6, 0.78)
const C_ARANCIO := Color(0.96, 0.6, 0.29)
const C_TESTO := Color(0.9, 0.94, 1.0)
const C_TENUE := Color(0.62, 0.72, 0.84)
const COL_POT := {"US": Color(0.3, 0.5, 0.9), "EU": Color(0.45, 0.5, 0.85), "CN": Color(0.95, 0.42, 0.3), "RU": Color(0.82, 0.25, 0.25)}
const SALVA_LOCALE := "user://new_cold_war.sav"
const PA := Dati.PAESI
const POT := Dati.POTENZE
const NB := Dati.NOME_BREVE
const CA := Carte.C
const NOMI_TIPO := {"U": "Giocatore", "IA": "IA", "BOT": "Bot"}

var mo: Motore
var bot: Bot
var ia: IA
var tut: Tutorial
var tut_consigli := true
var tut_cache := {"k": "", "i": -1, "t": ""}
var net: Rete
var s: Dictionary = {}
var online := false
var host := false
var codice := ""
var locali := {}          # potenze giocate da questo dispositivo
var vedo := ""            # potenza di cui si vede la mano
var in_partita := false
var veloce := false
var attesa := 0.0
var attesa_rete := 0.0
var occupato := false
var tenda_per := ""       # passaggio del dispositivo fra giocatori allo stesso schermo
var paese_sel := ""
var popup: Control = null
var popup_tipo := ""
var tex_cache := {}

var mappa: Mappa
var radice: Control
var barra: PanelContainer
var chip := {}
var lbl_turno: Label
var lbl_media: Label
var pan_dec: PanelContainer
var lbl_dec: Label
var box_dec: VBoxContainer
var scorri_dec: ScrollContainer
var box_mano: HBoxContainer
var lbl_mano: Label
var box_giocate: HBoxContainer
var lbl_info: Label
var diario_mini: RichTextLabel
var bt_veloce: Button
var lobby := {}
var imp := {"modo": "solo", "io": "US", "diff": 0, "scen": 0, "bot3": "CN", "tipi": {"US": "U", "EU": "IA", "CN": "IA", "RU": "IA"}}

func _ready() -> void:
	mo = Motore.new()
	bot = Bot.new(mo)
	ia = IA.new(mo, bot)
	tut = Tutorial.new(mo, ia)
	net = Rete.new()
	add_child(net)
	theme = _tema()
	var sfondo := ColorRect.new()
	sfondo.color = C_NOTTE
	sfondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sfondo)
	radice = Control.new()
	radice.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(radice)
	get_viewport().size_changed.connect(_ridisponi)
	if OS.get_environment("NCW_PROVA") != "":
		_prova_schermate.call_deferred()
	else:
		mostra_menu()

# ---------------------------------------------------------------- stile
func stile(bg: Color, bordo := Color(0, 0, 0, 0), spess := 0, raggio := 8, marg := 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = bordo
	sb.set_border_width_all(spess)
	sb.set_corner_radius_all(raggio)
	sb.set_content_margin_all(marg)
	return sb

func _tema() -> Theme:
	var t := Theme.new()
	t.default_font = F_TXT
	t.default_font_size = 22
	t.set_color("font_color", "Label", C_TESTO)
	t.set_stylebox("panel", "PanelContainer", stile(C_PAN, C_BORDO, 2))
	t.set_stylebox("normal", "Button", stile(C_PAN2, C_BORDO, 2, 6, 8))
	t.set_stylebox("hover", "Button", stile(Color(0.2, 0.32, 0.48), C_ARANCIO, 2, 6, 8))
	t.set_stylebox("pressed", "Button", stile(Color(0.28, 0.2, 0.12), C_ARANCIO, 2, 6, 8))
	t.set_stylebox("disabled", "Button", stile(Color(0.1, 0.14, 0.2), Color(0.25, 0.32, 0.42), 2, 6, 8))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", C_TESTO)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.52, 0.62))
	t.set_font("font", "Button", F_GRASSO)
	t.set_font_size("font_size", "Button", 21)
	t.set_stylebox("normal", "LineEdit", stile(Color(0.05, 0.08, 0.13), C_BORDO, 2, 6, 8))
	t.set_color("font_color", "LineEdit", C_TESTO)
	t.set_font("normal_font", "RichTextLabel", F_TXT)
	t.set_font("bold_font", "RichTextLabel", F_GRASSO)
	t.set_font("italics_font", "RichTextLabel", F_CORS)
	t.set_font_size("normal_font_size", "RichTextLabel", 21)
	t.set_font_size("bold_font_size", "RichTextLabel", 21)
	t.set_font_size("italics_font_size", "RichTextLabel", 21)
	t.set_color("default_color", "RichTextLabel", C_TESTO)
	return t

func etichetta(testo: String, dim := 22, f: Font = null, col := C_TESTO, largh := 0.0) -> Label:
	var l := Label.new()
	l.text = testo
	l.add_theme_font_size_override("font_size", dim)
	if f != null:
		l.add_theme_font_override("font", f)
	l.add_theme_color_override("font_color", col)
	if largh > 0.0:
		# testo a capo solo con una larghezza minima garantita (mai colonne di una lettera)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = largh
	return l

func bottone(testo: String, azione: Callable, largh := 0.0, dim := 21) -> Button:
	var b := Button.new()
	b.text = testo
	b.add_theme_font_size_override("font_size", dim)
	if largh > 0.0:
		b.custom_minimum_size.x = largh
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(azione)
	return b

func svuota(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func dim_schermo() -> Vector2:
	return get_viewport_rect().size

func tex(percorso: String) -> Texture2D:
	if not tex_cache.has(percorso):
		tex_cache[percorso] = load(percorso) if ResourceLoader.exists(percorso) else null
	return tex_cache[percorso]

func tex_carta(c: int) -> Texture2D:
	return tex("res://assets/carte/%03d.webp" % c)

func tex_ob(n: int) -> Texture2D:
	return tex("res://assets/obiettivi/%02d.webp" % n)

func immagine(t: Texture2D, alt: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var prop := 600.0 / 856.0 if t == null else float(t.get_width()) / float(t.get_height())
	r.custom_minimum_size = Vector2(alt * prop, alt)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

# ---------------------------------------------------------------- menu
func mostra_menu() -> void:
	in_partita = false
	online = false
	chiudi_popup()
	svuota(radice)
	var sf := TextureRect.new()
	sf.texture = tex("res://assets/mappa/mappa.webp")
	sf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sf.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sf.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sf.modulate = Color(0.55, 0.6, 0.7)
	radice.add_child(sf)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	radice.add_child(centro)
	var pan := PanelContainer.new()
	pan.add_theme_stylebox_override("panel", stile(Color(0.06, 0.1, 0.17, 0.94), C_ARANCIO, 3, 14, 34))
	centro.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.custom_minimum_size.x = 620
	pan.add_child(v)
	var tit := etichetta("NEW COLD WAR", 110, F_TIT, Color(0.72, 0.86, 0.95))
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tit)
	var sotto := etichetta("1989 - 2019  ·  versione digitale per uso personale", 24, F_CORS, C_ARANCIO)
	sotto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sotto)
	v.add_child(_spazio(10))
	if FileAccess.file_exists(SALVA_LOCALE):
		v.add_child(bottone("Continua la partita salvata", continua, 0, 28))
	v.add_child(bottone("Tutorial: partita guidata", avvia_tutorial, 0, 28))
	v.add_child(bottone("Nuova partita", mostra_impostazioni, 0, 28))
	v.add_child(bottone("Gioca online", mostra_online, 0, 28))
	v.add_child(bottone("Riprendi dal salvataggio in rete", continua_rete, 0, 24))
	v.add_child(bottone("Manuale: regole e strategie", mostra_manuale, 0, 24))
	var nota := etichetta("Gioco di Andoni Orive e Igor Plaza, VUCA Simulations. Carte tradotte in italiano sulla grafica originale.", 18, F_TXT, C_TENUE, 600)
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nota)

func _spazio(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h
	return c

func _opzioni(voci: Array, scelto: int, azione: Callable, largh := 320.0) -> OptionButton:
	var o := OptionButton.new()
	for k in voci.size():
		o.add_item(voci[k], k)
	o.selected = scelto
	o.custom_minimum_size.x = largh
	o.add_theme_font_size_override("font_size", 22)
	o.item_selected.connect(azione)
	return o

func _riga_imp(nome: String, c: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var l := etichetta(nome, 24, F_GRASSO)
	l.custom_minimum_size.x = 260
	h.add_child(l)
	h.add_child(c)
	return h

## Scelta del tipo di partita. Per l'online i posti "Giocatore" oltre al primo sono degli ospiti.
func mostra_impostazioni(per_online := false) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	var modi := ["solo", "4", "3", "2"]
	var nomi_modi := ["Solitario contro tre bot", "Quattro potenze (giocatori e IA)", "Tre giocatori e un bot", "Due giocatori e due bot (scenari)"]
	if per_online:
		modi = ["4", "3", "2"]
		nomi_modi = nomi_modi.slice(1)
		if not (imp.modo in modi):
			imp.modo = "4"
	v.add_child(_riga_imp("Tipo di partita", _opzioni(nomi_modi, modi.find(imp.modo), func(k):
		imp.modo = modi[k]
		mostra_impostazioni(per_online), 460)))
	var tipi_voci := ["Giocatore", "IA"]
	match imp.modo:
		"solo":
			v.add_child(_riga_imp("La tua potenza", _opzioni(POT.map(func(p): return Dati.NOME[p]), POT.find(imp.io), func(k): imp.io = POT[k])))
			v.add_child(_riga_imp("Difficoltà", _opzioni(Dati.NOMI_DIFF, imp.diff, func(k): imp.diff = k)))
			v.add_child(etichetta("Tu contro i tre bot del regolamento. Vinci subito con %s obiettivi (secondo la difficoltà), oppure con più Punti Vittoria alla fine del turno 9. Un bot vince subito se controlla le sue tre regioni." % "2, 3 o 4", 20, F_TXT, C_TENUE, 760))
		"4":
			for p in POT:
				v.add_child(_riga_imp(Dati.NOME[p], _opzioni(tipi_voci, 0 if imp.tipi[p] == "U" else 1, func(k): imp.tipi[p] = "U" if k == 0 else "IA")))
			v.add_child(etichetta("Ogni potenza ha i suoi obiettivi segreti. L'IA gioca come un giocatore vero, partendo dalle priorità dei bot ufficiali.", 20, F_TXT, C_TENUE, 760))
		"3":
			v.add_child(_riga_imp("Il bot è", _opzioni(["Cina", "Unione Europea"], 0 if imp.bot3 == "CN" else 1, func(k):
				imp.bot3 = "CN" if k == 0 else "EU"
				mostra_impostazioni(per_online))))
			for p in POT:
				if p != imp.bot3:
					v.add_child(_riga_imp(Dati.NOME[p], _opzioni(tipi_voci, 0 if imp.tipi[p] == "U" else 1, func(k): imp.tipi[p] = "U" if k == 0 else "IA")))
			v.add_child(_riga_imp("Difficoltà del bot", _opzioni(Dati.NOMI_DIFF, imp.diff, func(k): imp.diff = k)))
		"2":
			v.add_child(_riga_imp("Scenario", _opzioni(Dati.SCENARI.map(func(x): return "%s (%s)" % [x.n, x.sotto]), imp.scen, func(k):
				imp.scen = k
				mostra_impostazioni(per_online), 560)))
			for p in Dati.SCENARI[imp.scen].g:
				v.add_child(_riga_imp(Dati.NOME[p], _opzioni(tipi_voci, 0 if imp.tipi[p] == "U" else 1, func(k): imp.tipi[p] = "U" if k == 0 else "IA")))
			v.add_child(_riga_imp("Difficoltà dei bot", _opzioni(Dati.NOMI_DIFF, imp.diff, func(k): imp.diff = k)))
	v.add_child(_spazio(8))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	if per_online:
		h.add_child(bottone("Crea la stanza", crea_stanza, 0, 26))
	else:
		h.add_child(bottone("Comincia", func(): nuova_partita(_cfg_da_imp(), -1), 0, 26))
	h.add_child(bottone("Indietro", chiudi_popup, 0, 22))
	v.add_child(h)
	apri_popup(v, "Nuova partita online" if per_online else "Nuova partita", "imp")

func _cfg_da_imp() -> Dictionary:
	var cfg := {"modo": imp.modo, "diff": imp.diff, "scen": imp.scen, "tipi": {}}
	match imp.modo:
		"solo":
			for p in POT:
				cfg.tipi[p] = "U" if p == imp.io else "BOT"
		"4":
			cfg.tipi = imp.tipi.duplicate()
		"3":
			cfg.tipi = imp.tipi.duplicate()
			cfg.tipi[imp.bot3] = "BOT"
		"2":
			for p in POT:
				cfg.tipi[p] = imp.tipi[p] if p in Dati.SCENARI[imp.scen].g else "BOT"
	return cfg

# ---------------------------------------------------------------- partita
func nuova_partita(cfg: Dictionary, seme: int, miei := []) -> void:
	if seme < 0:
		seme = randi() & 0x7fffffff
	s = mo.nuova(cfg, seme)
	locali = {}
	for p in POT:
		if cfg.tipi[p] == "U" and (miei.is_empty() or p in miei):
			locali[p] = true
	_avvia()

func _avvia() -> void:
	chiudi_popup()
	in_partita = true
	vedo = locali.keys()[0] if not locali.is_empty() else "US"
	tenda_per = ""
	paese_sel = ""
	_costruisci()
	aggiorna()

func salva() -> void:
	if online or s.is_empty():
		return
	var dati := {"s": s, "locali": locali.keys()}
	var f := FileAccess.open(SALVA_LOCALE, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(dati))
		f.close()
	if int(s.round) <= 1:
		net.salva_partita(dati)  # copia in rete all'inizio di ogni turno (non si aspetta la risposta)

func _carica(dati) -> bool:
	if not (dati is Dictionary) or not dati.has("s"):
		return false
	s = Motore.normalizza(dati.s)
	locali = {}
	for p in dati.get("locali", []):
		locali[p] = true
	online = false
	_avvia()
	return true

func continua() -> void:
	if FileAccess.file_exists(SALVA_LOCALE):
		if not _carica(JSON.parse_string(FileAccess.get_file_as_string(SALVA_LOCALE))):
			avviso("Il salvataggio non si legge.", true)

func continua_rete() -> void:
	avviso("Cerco il salvataggio in rete...")
	var dati := await net.carica_partita()
	if not _carica(dati):
		avviso("Nessun salvataggio in rete per questo dispositivo." + ("\n" + net.last_error if net.last_error != "" else ""), true)

func _costruisci() -> void:
	svuota(radice)
	mappa = Mappa.new()
	mappa.mo = mo
	mappa.font = F_TXT
	mappa.font_b = F_GRASSO
	mappa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mappa.offset_top = 66
	mappa.offset_right = -(LARGH_DEC + 12)
	mappa.paese_scelto.connect(_clic_paese)
	mappa.paese_sotto.connect(_sopra_paese)
	radice.add_child(mappa)
	# barra in alto
	barra = PanelContainer.new()
	barra.add_theme_stylebox_override("panel", stile(Color(0.06, 0.1, 0.17, 0.97), C_BORDO, 2, 0, 6))
	radice.add_child(barra)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	barra.add_child(hb)
	lbl_turno = etichetta("", 26, F_TIT, C_ARANCIO)
	lbl_turno.custom_minimum_size.x = 255
	hb.add_child(lbl_turno)
	chip = {}
	for p in POT:
		var b := Button.new()
		b.custom_minimum_size = Vector2(226, 54)
		b.add_theme_font_size_override("font_size", 21)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.icon = tex("res://assets/pezzi/ctrl_%s.png" % p)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 40)
		b.pressed.connect(mostra_potenza.bind(p))
		hb.add_child(b)
		chip[p] = b
	lbl_media = etichetta("", 22, F_GRASSO)
	lbl_media.custom_minimum_size.x = 140
	hb.add_child(lbl_media)
	var spinta := Control.new()
	spinta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(spinta)
	for voce in [["Regioni", mostra_regioni], ["Obiettivi", mostra_obiettivi], ["Diario", mostra_diario]]:
		hb.add_child(bottone(voce[0], voce[1], 0, 20))
	bt_veloce = bottone("Veloce: no", func():
		veloce = not veloce
		bt_veloce.text = "Veloce: sì" if veloce else "Veloce: no", 0, 20)
	hb.add_child(bt_veloce)
	hb.add_child(bottone("Menu", _chiedi_menu, 0, 20))
	# carte giocate nel round
	box_giocate = HBoxContainer.new()
	box_giocate.add_theme_constant_override("separation", 6)
	radice.add_child(box_giocate)
	# diario breve
	diario_mini = RichTextLabel.new()
	diario_mini.bbcode_enabled = true
	diario_mini.scroll_active = false
	diario_mini.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diario_mini.add_theme_font_size_override("normal_font_size", 18)
	diario_mini.add_theme_font_size_override("bold_font_size", 18)
	diario_mini.add_theme_stylebox_override("normal", stile(Color(0.05, 0.08, 0.14, 0.72), Color(0, 0, 0, 0), 0, 6, 8))
	radice.add_child(diario_mini)
	# pannello delle decisioni
	pan_dec = PanelContainer.new()
	radice.add_child(pan_dec)
	var vd := VBoxContainer.new()
	vd.add_theme_constant_override("separation", 8)
	pan_dec.add_child(vd)
	lbl_dec = etichetta("", 24, F_GRASSO, C_ARANCIO, 380)
	vd.add_child(lbl_dec)
	scorri_dec = ScrollContainer.new()
	scorri_dec.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scorri_dec.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vd.add_child(scorri_dec)
	box_dec = VBoxContainer.new()
	box_dec.add_theme_constant_override("separation", 6)
	box_dec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scorri_dec.add_child(box_dec)
	lbl_info = etichetta("", 19, F_TXT, C_TENUE, 380)
	vd.add_child(lbl_info)
	# mano
	lbl_mano = etichetta("", 20, F_GRASSO, C_TENUE)
	radice.add_child(lbl_mano)
	box_mano = HBoxContainer.new()
	box_mano.add_theme_constant_override("separation", 8)
	radice.add_child(box_mano)
	_ridisponi()
	mappa.vista_intera.call_deferred()

const LARGH_DEC := 420.0
const ALT_MANO := 232.0

func _ridisponi() -> void:
	if not in_partita or barra == null or not is_instance_valid(barra):
		return
	var d := dim_schermo()
	barra.position = Vector2.ZERO
	barra.size = Vector2(d.x, 66)
	pan_dec.position = Vector2(d.x - LARGH_DEC - 8, 74)
	pan_dec.size = Vector2(LARGH_DEC, d.y - 82)
	box_giocate.position = Vector2(10, 74)
	diario_mini.position = Vector2(10, 74 + 150)
	diario_mini.size = Vector2(470, 132)
	lbl_mano.position = Vector2(12, d.y - ALT_MANO - 34)
	box_mano.position = Vector2(10, d.y - ALT_MANO - 6)

# ---------------------------------------------------------------- aggiornamento
func tocca_a_me() -> bool:
	return s.att != null and locali.has(s.att.p) and s.fine == null

func aggiorna() -> void:
	if not in_partita or s.is_empty():
		return
	# passaggio del dispositivo: più giocatori allo stesso schermo e informazioni segrete
	if tocca_a_me() and s.att.p != vedo:
		if locali.size() > 1 and s.att.tipo in ["carta", "alleati", "regalo", "ob_scarta", "scambio", "scambio_dai", "ev_scelta", "dichiara"]:
			tenda_per = s.att.p
		else:
			vedo = s.att.p if s.att.tipo in ["carta", "alleati", "regalo", "ob_scarta", "scambio", "scambio_dai", "dichiara"] or locali.size() == 1 else vedo
	mappa.s = s
	_agg_barra()
	_agg_giocate()
	_agg_diario()
	_agg_mano()
	_agg_decisione()
	mappa.queue_redraw()
	if in_tut() and _tut_controlla():
		return
	if s.fine != null and popup_tipo != "fine":
		mostra_fine()

func _agg_barra() -> void:
	var fase := str(s.fase)
	lbl_turno.text = "Turno %d di 9  ·  %s" % [max(1, int(s.turno)), ("round %d" % int(s.round)) if int(s.round) > 0 and fase in ["round", "carta"] else fase]
	for p in POT:
		var b: Button = chip[p]
		var tipo: String = s.cfg.tipi[p]
		var chi := "tu" if locali.has(p) and locali.size() == 1 and not online else ("IA" if tipo == "IA" else ("bot" if tipo == "BOT" else ("tu" if locali.has(p) else "gioc.")))
		b.text = "%s (%s)\n%d PV   Prest. %s   Carte %d" % [NB[p], chi, int(s.pv[p]), Motore._segno(s.prest[p]), s.mano[p].size()]
		b.add_theme_font_size_override("font_size", 19)
		var attivo: bool = s.att != null and s.att.p == p
		b.add_theme_stylebox_override("normal", stile(COL_POT[p].darkened(0.55), C_ARANCIO if attivo else COL_POT[p], 3 if attivo else 2, 6, 6))
	lbl_media.text = "Media: " + ("0" if int(s.media) == 0 else "%d %s" % [abs(int(s.media)), "blu" if int(s.media) > 0 else "rossi"])
	lbl_media.add_theme_color_override("font_color", C_TESTO if int(s.media) == 0 else (COL_POT["US"].lightened(0.3) if int(s.media) > 0 else COL_POT["CN"].lightened(0.2)))

func _rivelate() -> bool:
	return not (s.att != null and s.att.tipo == "carta")

func _agg_giocate() -> void:
	svuota(box_giocate)
	var riv := _rivelate()
	for e in s.giocate:
		var b := Button.new()
		b.custom_minimum_size = Vector2(98, 140)
		var mostra_fronte: bool = riv or (locali.has(e.p) and e.p == vedo)
		var t := tex_carta(int(e.c)) if mostra_fronte else tex("res://assets/carte/dorso.webp")
		var im := immagine(t, 112)
		im.set_anchors_preset(Control.PRESET_TOP_WIDE)
		im.position = Vector2(8, 4)
		b.add_child(im)
		var l := etichetta("%s %s" % [NB[e.p], ("EV" if e.m == "ev" else "OP") if mostra_fronte else ""], 16, F_GRASSO, Color.WHITE)
		l.position = Vector2(6, 116)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
		var cur: bool = s.has("carta_att") and int(s.carta_att.c) == int(e.c)
		b.add_theme_stylebox_override("normal", stile(COL_POT[e.p].darkened(0.5), C_ARANCIO if cur else COL_POT[e.p], 4 if cur else 2, 6, 2))
		if e.get("fatta", false):
			b.modulate = Color(0.6, 0.6, 0.6)
		if mostra_fronte:
			b.pressed.connect(mostra_carta.bind(int(e.c), []))
		box_giocate.add_child(b)

func _agg_diario() -> void:
	var righe: Array = s.log.slice(max(0, s.log.size() - 5))
	var t := ""
	for r in righe:
		t += ("[b]%s[/b]" % r if str(r).begins_with("TURNO") else str(r)) + "\n"
	diario_mini.text = t.strip_edges()

func _agg_mano() -> void:
	svuota(box_mano)
	if vedo == "" or not locali.has(vedo) or tenda_per != "":
		lbl_mano.text = ""
		return
	lbl_mano.text = "Mano di %s%s" % [Dati.NOME[vedo], ("   ·   riserva OP pronta" if int(s.opris[vedo]) > 0 else "")]
	var mio_turno: bool = tocca_a_me() and s.att.p == vedo
	for c in s.mano[vedo]:
		var b := Button.new()
		b.custom_minimum_size = Vector2(ALT_MANO * 600.0 / 856.0 + 8, ALT_MANO)
		var im := immagine(tex_carta(int(c)), ALT_MANO - 8)
		im.position = Vector2(4, 4)
		b.add_child(im)
		var ind := []
		if mio_turno:
			for i in s.att.opz.size():
				if s.att.opz[i].has("c") and int(s.att.opz[i].c) == int(c):
					ind.append(i)
		if not ind.is_empty():
			b.add_theme_stylebox_override("normal", stile(C_PAN2, C_ARANCIO, 3, 8, 2))
		else:
			b.add_theme_stylebox_override("normal", stile(C_PAN2, C_BORDO, 1, 8, 2))
		b.pressed.connect(mostra_carta.bind(int(c), ind))
		box_mano.add_child(b)

func _nome_att(p: String) -> String:
	var tipo: String = s.cfg.tipi[p]
	return "%s (%s)" % [Dati.NOME[p], NOMI_TIPO[tipo] if not locali.has(p) or tipo != "U" else "tu"]

func _agg_decisione() -> void:
	svuota(box_dec)
	mappa.evidenziati = {}
	if s.fine != null:
		lbl_dec.text = "Partita finita"
		box_dec.add_child(etichetta(str(s.fine.motivo), 22, F_TXT, C_TESTO, 380))
		box_dec.add_child(bottone("Vedi il risultato", mostra_fine, 380))
		return
	if s.att == null:
		lbl_dec.text = ""
		return
	var a: Dictionary = s.att
	if tenda_per != "":
		lbl_dec.text = "Passa il dispositivo"
		box_dec.add_child(etichetta("Tocca a %s. Gli altri non guardino lo schermo." % Dati.NOME[tenda_per], 22, F_TXT, C_TESTO, 380))
		box_dec.add_child(bottone("Sono %s: continua" % Dati.NOME[tenda_per], func():
			vedo = tenda_per
			tenda_per = ""
			aggiorna(), 380, 24))
		return
	if not tocca_a_me():
		lbl_dec.text = "Tocca a %s" % _nome_att(a.p)
		var cosa: String = {"carta": "sceglie la carta del round", "op": "spende i punti operazione", "veto": "decide se porre il veto", "paese": "sceglie un paese", "media_bonus": "usa il vantaggio dei media"}.get(a.tipo, "sta decidendo")
		box_dec.add_child(etichetta("%s %s..." % [NB[a.p], cosa], 21, F_TXT, C_TENUE, 380))
		if s.has("carta_att"):
			_aggiungi_carta_att()
		return
	lbl_dec.text = "%s: %s" % [NB[a.p], a.t]
	if in_tut():
		_tut_consiglio()
	var con_paese := {}
	var senza := []
	for i in a.opz.size():
		var o: Dictionary = a.opz[i]
		if o.has("paese"):
			con_paese[o.paese] = con_paese.get(o.paese, [])
			con_paese[o.paese].append(i)
		else:
			senza.append(i)
	if a.tipo == "veto" and s.has("carta_att"):
		_aggiungi_carta_att()
	if a.tipo == "carta":
		box_dec.add_child(etichetta("Tocca una carta della tua mano per ingrandirla e sceglierne l'uso, oppure usa l'elenco.", 20, F_TXT, C_TENUE, 380))
	if not con_paese.is_empty():
		for id in con_paese:
			mappa.evidenziati[id] = true
		if paese_sel != "" and con_paese.has(paese_sel):
			box_dec.add_child(etichetta(PA[paese_sel].n, 26, F_TIT, Color.WHITE))
			for i in con_paese[paese_sel]:
				box_dec.add_child(_riga_opz(i))
		else:
			box_dec.add_child(etichetta("Tocca sulla mappa uno dei %d paesi evidenziati." % con_paese.size(), 20, F_TXT, C_TENUE, 380))
		box_dec.add_child(HSeparator.new())
	for i in senza:
		box_dec.add_child(_riga_opz(i))
	if not con_paese.is_empty() and con_paese.size() <= 14 and (paese_sel == "" or not con_paese.has(paese_sel)):
		for id in con_paese:
			for i in con_paese[id]:
				box_dec.add_child(_riga_opz(i))

func _aggiungi_carta_att() -> void:
	var c: int = int(s.carta_att.c)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var b := Button.new()
	b.custom_minimum_size = Vector2(150, 210)
	var im := immagine(tex_carta(c), 202)
	im.position = Vector2(4, 4)
	b.add_child(im)
	b.pressed.connect(mostra_carta.bind(c, []))
	h.add_child(b)
	h.add_child(etichetta("In gioco: «%s», di %s, %s." % [CA[c].it, NB[s.carta_att.p], "come evento" if s.carta_att.m == "ev" else "per i punti operazione"], 20, F_TXT, C_TESTO, 210))
	box_dec.add_child(h)

func _riga_opz(i: int) -> Control:
	var o: Dictionary = s.att.opz[i]
	var b := bottone(str(o.t), scegli.bind(i), 380, 21)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if not (o.has("c") and int(o.c) > 0) and not (o.has("ob") and int(o.ob) > 0):
		return b
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var mini := Button.new()
	mini.custom_minimum_size = Vector2(62, 84)
	var t := tex_carta(int(o.c)) if o.has("c") else tex_ob(int(o.ob))
	var im := immagine(t, 78)
	im.position = Vector2(3, 3)
	mini.add_child(im)
	if o.has("c"):
		mini.pressed.connect(mostra_carta.bind(int(o.c), []))
	else:
		mini.pressed.connect(mostra_obiettivi)
	h.add_child(mini)
	b.custom_minimum_size.x = 312
	h.add_child(b)
	return h

func _clic_paese(id: String) -> void:
	paese_sel = id
	mappa.scelto = id
	_info_paese(id)
	if tocca_a_me() and tenda_per == "":
		_agg_decisione()
		scorri_dec.scroll_vertical = 0
	mappa.queue_redraw()

func _sopra_paese(id: String) -> void:
	if id != "":
		_info_paese(id)

func _info_paese(id: String) -> void:
	var d: Dictionary = PA[id]
	var tipo: String = ["", "non geostrategico (1 PV)", "geostrategico (2 PV)", "potenza regionale (3 PV)"][int(d.t)]
	var st := "stabilità %d" % int(d.sb) if d.sb == d.sr else "stabilità %d per i blu, %d per i rossi" % [mo.stab(s, id, "B"), mo.stab(s, id, "R")]
	var c: String = s.ctrl.get(id, "")
	var t := "%s (%s): %s, %s" % [d.n, Dati.REGIONI[d.reg].n, tipo, st]
	if mo.orbita(s, id) != "":
		t += ", ORBITA di " + NB[mo.orbita(s, id)]
	t += ". " + ("Controllato da %s." % Dati.NOME[c] if c != "" else "Non controllato.")
	if s.stab.has(id):
		t += " %s dal %s." % ["Stabilizzato" if s.stab[id].t == "S" else "Destabilizzato", Dati.NOME_BLOCCO[s.stab[id].b]]
	lbl_info.text = t

# ---------------------------------------------------------------- decisioni
func scegli(i: int) -> void:
	if occupato or s.att == null or i < 0 or i >= s.att.opz.size():
		return
	if online:
		occupato = true
		var n: int = int(s.nd)
		var ok := await net.post_decision(codice, n, {"i": i, "p": s.att.p})
		occupato = false
		if not ok:
			avviso("Non riesco a mandare la mossa: " + net.last_error, true)
			return
	_applica(i)

func _applica(i: int) -> void:
	var prima: Dictionary = s.ctrl.duplicate()
	var stab_prima: Dictionary = s.stab.duplicate()
	var tipo: String = s.att.tipo
	if popup_tipo in ["carta", "imp"]:
		chiudi_popup()
	mo.applica(s, i)
	for id in PA:
		if s.ctrl.get(id, "") != prima.get(id, "") or s.stab.has(id) != stab_prima.has(id):
			mappa.lampeggi[id] = 2.0
	if tipo != "op":
		paese_sel = ""
		mappa.scelto = ""
	if s.att != null and s.att.tipo == "carta" and s.giocate.is_empty():
		salva()
	if s.fine != null and not online and FileAccess.file_exists(SALVA_LOCALE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SALVA_LOCALE))
	attesa = 0.08 if veloce else 0.55
	aggiorna()

func _decide_qui(p: String) -> bool:
	# le potenze non umane le muove questo dispositivo (in rete: solo chi ospita la stanza)
	return s.cfg.tipi[p] != "U" and (not online or host)

func _process(dt: float) -> void:
	if not in_partita or s.is_empty() or s.fine != null or s.att == null or occupato:
		return
	var p: String = s.att.p
	if _decide_qui(p):
		attesa -= dt
		if attesa <= 0.0:
			var i: int = bot.decidi(s) if s.cfg.tipi[p] == "BOT" else ia.decidi(s)
			scegli(i)
	elif online and not locali.has(p):
		attesa_rete -= dt
		if attesa_rete <= 0.0:
			attesa_rete = 1.2
			_leggi_rete()
	elif online and locali.has(p):
		# anche chi deve muovere controlla ogni tanto (rientro in partita da un altro dispositivo)
		attesa_rete -= dt
		if attesa_rete <= 0.0:
			attesa_rete = 6.0
			_leggi_rete()

func _leggi_rete() -> void:
	occupato = true
	var n: int = int(s.nd)
	var d = await net.get_decision(codice, n)
	occupato = false
	if d is Dictionary and d.has("i") and int(s.nd) == n and s.att != null:
		_applica(int(d["i"]))
		attesa_rete = 0.15

# ---------------------------------------------------------------- riquadri a comparsa
func apri_popup(contenuto: Control, titolo: String, tipo: String, chiudibile := true) -> void:
	chiudi_popup()
	popup = Control.new()
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(0.02, 0.04, 0.08, 0.78)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_STOP
	popup.add_child(velo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.add_child(centro)
	var pan := PanelContainer.new()
	pan.add_theme_stylebox_override("panel", stile(Color(0.07, 0.12, 0.2, 0.99), C_ARANCIO, 3, 12, 22))
	centro.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pan.add_child(v)
	var h := HBoxContainer.new()
	var tit := etichetta(titolo, 40, F_TIT, Color(0.72, 0.86, 0.95))
	tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(tit)
	if chiudibile:
		h.add_child(bottone("Chiudi", chiudi_popup, 0, 22))
	v.add_child(h)
	v.add_child(contenuto)
	add_child(popup)
	popup_tipo = tipo

func chiudi_popup() -> void:
	if popup != null and is_instance_valid(popup):
		popup.queue_free()
	popup = null
	popup_tipo = ""

func avviso(testo: String, chiudibile := false) -> void:
	apri_popup(etichetta(testo, 24, F_TXT, C_TESTO, 640), "Avviso", "avviso", chiudibile)

func _scorri(contenuto: Control, largh: float, alt: float) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(largh, min(alt, dim_schermo().y - 220))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	contenuto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(contenuto)
	return sc

func _chiedi_menu() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.add_child(etichetta("La partita è salvata all'inizio di ogni round." if not online else "La partita online resta nella stanza %s: si può rientrare." % codice, 22, F_TXT, C_TESTO, 520))
	v.add_child(bottone("Torna al menu", mostra_menu, 520, 24))
	v.add_child(bottone("Manuale: regole e strategie", mostra_manuale, 520, 24))
	v.add_child(bottone("Continua a giocare", chiudi_popup, 520, 24))
	apri_popup(v, "Menu", "menu")

## Effetti delle icone a sinistra della carta (che non hanno testo)
func effetti_icone(c: int) -> String:
	var parti := []
	for e in CA[c].ev:
		match e[0]:
			"pv":
				parti.append("%s PV" % Motore._segno(e[1]))
			"prest":
				parti.append("%s Prestigio" % Motore._segno(e[1]))
			"media":
				parti.append("%s Media" % Motore._segno(e[1]))
			"mris":
				parti.append("riserva media" if int(e[1]) > 0 else "segnalino media negativo")
	for r in CA[c].get("apre", []):
		parti.append("accesso a " + Dati.REGIONI[r].n)
	return ", ".join(parti)

func testo_carta(c: int) -> String:
	var t: String = CA[c].tx
	for k in [["{pos}", "POS"], ["{pv}", "PV"], ["{pr}", "Prestigio"], ["{me}", "Media"], ["{mr}", "riserva media"], ["{op}", "OP"], ["{m+}", "un modificatore +1 PV"], ["{m-}", "un modificatore -1 PV"]]:
		t = t.replace(k[0], k[1])
	return t

func mostra_carta(c: int, indici: Array) -> void:
	var d: Dictionary = CA[c]
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 22)
	h.add_child(immagine(tex_carta(c), min(760.0, dim_schermo().y - 240)))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.custom_minimum_size.x = 470
	h.add_child(v)
	v.add_child(etichetta(d.en, 20, F_CORS, C_TENUE, 460))
	var tipo: String = {"": "", "neg": "Carta negativa: si gioca sempre per i punti e poi scatta l'evento. ", "crisi": "Carta crisi: va giocata per forza e non si può bloccare. ", "guerra": "Carta di guerra. "}[d.k]
	var chi: String = "Carta neutrale" if d.p == "N" else "Carta di: " + Dati.NOME[d.p]
	var op := "%d OP" % int(d.op) if not d.has("op2") else "%d OP (%d se la gioca un avversario%s)" % [int(d.op), int(d.op2), " e la guerra non scoppia" if d.k == "guerra" else ""]
	v.add_child(etichetta("%s  ·  %s  ·  %d° decennio" % [chi, op, int(d.d)], 21, F_GRASSO, C_ARANCIO, 460))
	var ic := effetti_icone(c)
	var corpo := tipo
	if ic != "":
		corpo += "Effetti: " + ic + ". "
	corpo += testo_carta(c)
	v.add_child(etichetta(corpo, 21, F_TXT, C_TESTO, 460))
	v.add_child(etichetta("Evento unico: dopo l'uso la carta esce dal gioco." if d.u else "Evento ripetibile: la carta torna nel mazzo (non nel terzo decennio).", 18, F_TXT, C_TENUE, 460))
	if not indici.is_empty() and tocca_a_me():
		v.add_child(HSeparator.new())
		for i in indici:
			var o: Dictionary = s.att.opz[i]
			var testo := str(o.t)
			if s.att.tipo == "carta":
				testo = ("Gioca come EVENTO" if o.m == "ev" else "Gioca per i PUNTI OPERAZIONE") + (" + riserva OP" if o.r else "")
			v.add_child(bottone(testo, scegli.bind(i), 460, 24))
	apri_popup(h, d.it, "carta")

func mostra_potenza(p: String) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	var acc := []
	for r in Dati.ORDINE_REG:
		if s.acc[p][r]:
			acc.append(Dati.REGIONI[r].n)
	var veti := []
	for m in s.veti[p]:
		veti.append("primo decennio" if str(m) == "X" else str(m))
	if s.perm.get("unsc", "") == p:
		veti.append("Presidenza")
	var righe := [
		["Tipo", NOMI_TIPO[s.cfg.tipi[p]] + (" (difficoltà %s)" % Dati.NOMI_DIFF[int(s.cfg.get("diff", 0))] if s.cfg.tipi[p] == "BOT" else "")],
		["Punti Vittoria", str(int(s.pv[p]))], ["Prestigio", Motore._segno(s.prest[p])],
		["Paesi controllati", str(mo.n_paesi(s, p))], ["Colpi di stato rimasti nel turno", str(int(s.colpi[p]))],
		["Veti disponibili", ", ".join(veti) if not veti.is_empty() else "nessuno"],
		["Riserva OP", ["negativa", "vuota", "1 punto"][int(s.opris[p]) + 1]], ["Riserva media", ["negativa", "vuota", "1 segnalino"][int(s.mris[p]) + 1]],
		["Accesso alle regioni", ", ".join(acc)],
	]
	if s.cfg.tipi[p] == "BOT":
		righe.append(["Regioni del bot", ", ".join(Dati.BOT_REG[p].map(func(r): return Dati.REGIONI[r].n + (" (controllata)" if mo.controlla_reg(s, p, r) else "")))])
	else:
		righe.append(["Obiettivi dichiarati", "%d su %d necessari" % [s.ob[p].dich.size(), mo.soglia_ob(s)]])
		for n in s.ob[p].dich:
			righe.append(["", Dati.OBIETTIVI[int(n)].t])
	for r in righe:
		var h := HBoxContainer.new()
		var a := etichetta(r[0], 22, F_GRASSO, C_TENUE)
		a.custom_minimum_size.x = 330
		h.add_child(a)
		h.add_child(etichetta(r[1], 22, F_TXT, C_TESTO, 520))
		v.add_child(h)
	apri_popup(v, Dati.NOME[p], "potenza")

func mostra_regioni() -> void:
	var g := GridContainer.new()
	g.columns = 7
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 8)
	for t in ["Regione", "Paesi per il controllo", "USA", "UE", "Cina", "Russia", "Controllo"]:
		g.add_child(etichetta(t, 22, F_GRASSO, C_ARANCIO))
	for reg in Dati.ORDINE_REG:
		var c := mo.conta_reg(s, reg)
		g.add_child(etichetta(Dati.REGIONI[reg].n, 22, F_GRASSO))
		g.add_child(etichetta(str(int(Dati.REGIONI[reg].min)), 22))
		var chi := ""
		for p in POT:
			var ha := mo.controlla_reg(s, p, reg)
			if ha:
				chi = p
			var testo := "%d paesi, %d PV" % [c[p][0], c[p][1]]
			if not s.acc[p][reg]:
				testo = "senza accesso"
			g.add_child(etichetta(testo, 21, F_GRASSO if ha else F_TXT, COL_POT[p].lightened(0.35) if ha else C_TESTO))
		g.add_child(etichetta("%s (+%d PV)" % [NB[chi], mo.premio_reg(s, chi, reg)] if chi != "" else "nessuno", 21, F_GRASSO, COL_POT[chi].lightened(0.35) if chi != "" else C_TENUE))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.add_child(g)
	v.add_child(etichetta("Si controlla una regione con il numero minimo di paesi e più PV di ogni altra potenza presa da sola. I PV contano i modificatori presenti. Il premio si prende ai Punteggi Globali (fine dei turni 3, 6 e 9).", 20, F_TXT, C_TENUE, 1100))
	var sotto := []
	for id in Dati.SOTTO:
		var d: Dictionary = Dati.SOTTO[id]
		var stato: String = "presa da " + NB[s.sub[id]] if s.sub.has(id) else "libera"
		sotto.append("%s (%s): %s" % [d.n, ", ".join(d.p.map(func(x): return PA[x].n)), stato])
	v.add_child(etichetta("Sottoregioni: " + "; ".join(sotto) + ".", 19, F_TXT, C_TESTO, 1100))
	apri_popup(v, "Regioni", "regioni")

func mostra_obiettivi() -> void:
	var p := vedo
	if p == "" or not locali.has(p) or s.cfg.tipi[p] == "BOT":
		avviso("Nessun obiettivo da mostrare.", true)
		return
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	for n in s.ob[p].mano:
		var v := VBoxContainer.new()
		v.add_child(immagine(tex_ob(int(n)), 470))
		var stato := "Dichiarato" if n in s.ob[p].dich else ("Realizzato: si potrà dichiarare a fine turno" if mo.ob_ok(s, p, int(n)) else "Non ancora realizzato")
		var l := etichetta(stato, 20, F_GRASSO, C_ARANCIO if stato != "Non ancora realizzato" else C_TENUE, 320)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		h.add_child(v)
	var v2 := VBoxContainer.new()
	v2.add_child(h)
	v2.add_child(etichetta("Obiettivi segreti di %s. Se ne dichiara al massimo uno per turno, a fine turno. Con %d obiettivi dichiarati si vince subito (dal turno 2 al turno 8)." % [Dati.NOME[p], mo.soglia_ob(s)], 20, F_TXT, C_TENUE, 1000))
	apri_popup(v2, "I tuoi obiettivi", "obiettivi")

func mostra_diario() -> void:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.custom_minimum_size = Vector2(900, min(760.0, dim_schermo().y - 240))
	var t := ""
	for riga in s.log:
		t += ("\n[b][color=#f59a4a]%s[/color][/b]" % riga if str(riga).begins_with("TURNO") else str(riga)) + "\n"
	r.text = t
	r.scroll_following = true
	apri_popup(r, "Diario della partita", "diario")

func mostra_fine() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	var nomi: Array = s.fine.vince.map(func(p): return Dati.NOME[p])
	v.add_child(etichetta("Vince: " + " e ".join(nomi), 46, F_TIT, C_ARANCIO))
	v.add_child(etichetta(str(s.fine.motivo), 24, F_TXT, C_TESTO, 700))
	for p in mo.ordine(s):
		var extra := ""
		if s.cfg.tipi[p] != "BOT":
			extra = "   obiettivi dichiarati: %d" % s.ob[p].dich.size()
		v.add_child(etichetta("%s: %d PV, Prestigio %s, %d paesi%s" % [Dati.NOME[p], int(s.pv[p]), Motore._segno(s.prest[p]), mo.n_paesi(s, p), extra], 24, F_GRASSO, COL_POT[p].lightened(0.35)))
	v.add_child(bottone("Guarda la mappa", chiudi_popup, 0, 24))
	v.add_child(bottone("Torna al menu", mostra_menu, 0, 24))
	apri_popup(v, "Fine della partita", "fine")

const REGOLE := """[b]Lo scopo.[/b] Guidi una delle quattro potenze dal 1989 al 2019. Russia e Cina formano il blocco rosso, Stati Uniti e Unione Europea il blocco blu: all'inizio gli alleati si aiutano, ma vince una potenza sola. Si vince subito realizzando due obiettivi segreti (fra il turno 2 e il turno 8), altrimenti con più Punti Vittoria alla fine del turno 9.

[b]Il turno.[/b] Nove turni, tre per decennio. Ogni turno ricevi quattro carte: ne giochi tre, una per round, e l'ultima va nella pila degli avanzi. Nei turni 1, 2, 4, 5, 7 e 8 gli alleati si scambiano una carta. Nei turni 3, 6 e 9 chi è indietro nei PV può scambiare carte con la pila degli avanzi.

[b]Il round.[/b] Tutti scelgono in segreto una carta e come giocarla: per l'[b]evento[/b] oppure per i [b]punti operazione[/b] (OP). Si rivelano insieme. Prima si risolvono gli eventi (le carte crisi per prime, poi dal valore più alto), poi le carte giocate per i punti. A parità decide chi ha più PV, poi più Prestigio, poi i media, poi l'ordine USA, UE, Cina, Russia.

[b]Le carte.[/b] Le carte tue e quelle neutrali si giocano come evento oppure per i punti. Le carte di un avversario e tutte le carte negative (numero su fondo nero) si giocano per forza per i punti, e subito dopo scatta l'evento, eseguito dalla potenza proprietaria. Le carte crisi (valore 0) vanno giocate per forza.

[b]I punti operazione[/b] si spendono in:
- [b]Controllo[/b]: ogni paese può essere tuo, non controllato o di un altro. Muovere di una posizione costa la sua stabilità (i paesi in ORBITA hanno due valori: più alto per il blocco avversario).
- [b]Colpo di stato[/b]: due posizioni nello stesso paese con la stessa carta (solo paesi con stabilità 1 o 2, o in ORBITA con stabilità 3 se destabilizzati). Al massimo tre per turno; dà subito 1 o 2 PV.
- [b]Stabilità[/b] (1 OP): stabilizzi un paese del tuo blocco (+1 al costo per gli avversari) o destabilizzi un paese altrui o libero (-1 al costo per il tuo blocco). Il segnalino si toglie quando viene usato.
- [b]Prestigio[/b]: 2 OP per avanzare di una casella (3 OP nelle caselle estreme).
- [b]Media[/b]: 2 OP per spostare il segnalino di una posizione verso il tuo blocco, oppure 1 OP per una riserva media: quando ce l'hanno entrambi gli alleati il segnalino si sposta.
- [b]Riserva OP[/b]: 1 OP messo da parte, da aggiungere a una carta futura (non oltre la fine del decennio).

[b]Il veto.[/b] Ogni potenza ha tre veti (da 1, 2 e 3) per bloccare l'evento di una carta di quel valore o inferiore: costa altrettanti PV, uno solo per turno. I punti della carta si giocano lo stesso. Carte crisi, carte da 4 OP e quelle con la scritta apposita non si possono bloccare. USA e Russia hanno un veto in più per il primo decennio.

[b]Fine turno.[/b] Ai turni 2, 5 e 8 c'è il [b]controllo del Prestigio[/b]: PV o penalità secondo la casella (i media spostano di una o due caselle a favore del blocco in vantaggio) e 3 PV a chi è da solo in testa. Ai turni 3, 6 e 9 c'è il [b]Punteggio Globale[/b]: prima il vantaggio dei media, poi ogni paese vale 1, 2 o 3 PV (+1 se è nell'ORBITA del blocco avversario) e chi controlla una regione ne prende il premio. Ogni turno si assegnano le [b]sottoregioni[/b] (a chi ne controlla per primo tutti i paesi) e si possono dichiarare gli [b]obiettivi[/b] (uno per turno).

[b]Accesso alle regioni.[/b] La Cina parte con Asia e Sud-est asiatico, l'UE con Europa e Africa; le altre regioni si aprono con gli eventi (o al turno 5: Africa per la Cina, Sud America per l'UE). La Cina non entra mai in Europa.

[b]I bot.[/b] Nelle partite in solitario, a due e a tre, le potenze senza giocatore sono guidate dai bot del regolamento: giocano le carte a caso, spendono i punti secondo il loro diagramma di flusso e vincono subito se a fine turno (dall'1 all'8) controllano le loro tre regioni.

[b]Sulla mappa.[/b] Trascina per spostarti, rotella o due dita per ingrandire, doppio tocco per tornare alla vista intera. Tocca un paese per vederne i dati; quando devi scegliere, i paesi possibili hanno un anello arancione. La lettera S o D sul segnalino stabilità dice se il paese è stabilizzato o destabilizzato."""

func mostra_regole() -> void:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.custom_minimum_size = Vector2(1100, min(780.0, dim_schermo().y - 240))
	r.text = REGOLE
	apri_popup(r, "Le regole in breve", "regole")

# ---------------------------------------------------------------- online
var on_nome: LineEdit
var on_codice: LineEdit
var on_stato: Label

func mostra_online() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	var sess := net.load_session()
	on_nome = LineEdit.new()
	on_nome.text = str(sess.get("nome", "Stefano"))
	on_nome.custom_minimum_size.x = 320
	on_nome.max_length = 20
	v.add_child(_riga_imp("Il tuo nome", on_nome))
	v.add_child(bottone("Crea una stanza", func():
		net._save({"nome": on_nome.text})
		mostra_impostazioni(true), 600, 26))
	on_codice = LineEdit.new()
	on_codice.placeholder_text = "codice di 4 lettere"
	on_codice.text = str(sess.get("room", ""))
	on_codice.custom_minimum_size.x = 320
	on_codice.max_length = 4
	v.add_child(_riga_imp("Codice della stanza", on_codice))
	v.add_child(bottone("Entra nella stanza (o rientra in partita)", entra_stanza, 600, 26))
	on_stato = etichetta("Chi crea la stanza sceglie il tipo di partita; i posti «Giocatore» oltre al suo sono per gli ospiti.", 20, F_TXT, C_TENUE, 600)
	v.add_child(on_stato)
	apri_popup(v, "Gioca online", "online")

func crea_stanza() -> void:
	var cfg := _cfg_da_imp()
	var posti := POT.filter(func(p): return cfg.tipi[p] == "U")
	if posti.size() < 2:
		avviso("Per una partita online servono almeno due posti «Giocatore».", true)
		return
	var nome: String = str(net.load_session().get("nome", "Giocatore"))
	avviso("Creo la stanza...")
	codice = await net.create_room(nome, {"cfg": cfg, "posti": posti})
	if codice == "":
		avviso("Non riesco a creare la stanza: " + net.last_error, true)
		return
	host = true
	net.remember_room(codice, 0)
	lobby = {"cfg": cfg, "posti": posti, "posto": 0}
	_mostra_lobby()

func entra_stanza() -> void:
	codice = on_codice.text.strip_edges().to_upper()
	var nome := on_nome.text.strip_edges()
	net._save({"nome": nome})
	if codice.length() != 4:
		on_stato.text = "Il codice ha 4 lettere."
		return
	on_stato.text = "Entro nella stanza..."
	var posto := await net.join_room(codice, nome if nome != "" else "Ospite", 4)
	if posto < 0:
		on_stato.text = "Stanza piena." if posto == -1 else "Stanza non trovata, o partita già cominciata senza di te. " + net.last_error
		return
	var room: Dictionary = net.last_room
	var c = JSON.parse_string(str(room.get("cfg", "{}")))
	if not (c is Dictionary) or not c.has("posti"):
		on_stato.text = "La stanza non è di New Cold War."
		return
	c = Motore.normalizza(c)
	if posto >= c.posti.size():
		on_stato.text = "Non ci sono posti liberi."
		return
	host = room.get("host", "") == net.uid
	net.remember_room(codice, posto)
	lobby = {"cfg": c.cfg, "posti": c.posti, "posto": posto}
	_mostra_lobby()

var lobby_attiva := false

func _mostra_lobby() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.add_child(etichetta("Codice della stanza: " + codice, 44, F_TIT, C_ARANCIO))
	v.add_child(etichetta("Comunicalo agli altri giocatori: entrano da «Gioca online» con questo codice.", 21, F_TXT, C_TENUE, 640))
	var elenco := VBoxContainer.new()
	elenco.name = "elenco"
	v.add_child(elenco)
	var stato := etichetta("", 21, F_TXT, C_TESTO, 640)
	stato.name = "stato"
	v.add_child(stato)
	if host:
		var b := bottone("Avvia la partita", _avvia_online, 640, 26)
		b.name = "avvia"
		v.add_child(b)
	v.add_child(bottone("Esci", func():
		lobby_attiva = false
		mostra_menu(), 640, 22))
	apri_popup(v, "Stanza online", "lobby", false)
	lobby_attiva = true
	_ciclo_lobby(v)

func _ciclo_lobby(v: VBoxContainer) -> void:
	while lobby_attiva and is_instance_valid(v):
		var room := await net.room(codice)
		if not lobby_attiva or not is_instance_valid(v):
			return
		var seats: Dictionary = Rete._as_dict(room.get("seats", {}))
		var elenco: VBoxContainer = v.get_node("elenco")
		svuota(elenco)
		var pieni := 0
		for k in lobby.posti.size():
			var chi := "in attesa..."
			if seats.has(str(k)):
				chi = str(seats[str(k)].get("name", "?"))
				pieni += 1
			elenco.add_child(etichetta("%s: %s%s" % [Dati.NOME[lobby.posti[k]], chi, "  (tu)" if k == int(lobby.posto) else ""], 24, F_GRASSO, COL_POT[lobby.posti[k]].lightened(0.35)))
		for p in POT:
			if not (p in lobby.posti):
				elenco.add_child(etichetta("%s: %s" % [Dati.NOME[p], NOMI_TIPO[lobby.cfg.tipi[p]]], 22, F_TXT, C_TENUE))
		(v.get_node("stato") as Label).text = "Giocatori presenti: %d su %d." % [pieni, lobby.posti.size()]
		if host and v.has_node("avvia"):
			(v.get_node("avvia") as Button).disabled = pieni < lobby.posti.size()
		if str(room.get("status", "")) == "playing":
			var g = JSON.parse_string(str(room.get("game", "{}")))
			if g is Dictionary and g.has("seme"):
				lobby_attiva = false
				_parti_online(int(g["seme"]))
				return
		await get_tree().create_timer(1.5).timeout

func _avvia_online() -> void:
	var seme := randi() & 0x7fffffff
	if not await net.start_room(codice, {"seme": seme}):
		avviso("Non riesco ad avviare: " + net.last_error, true)

func _parti_online(seme: int) -> void:
	online = true
	s = mo.nuova(lobby.cfg, seme)
	locali = {lobby.posti[int(lobby.posto)]: true}
	# chi rientra recupera tutte le mosse già fatte
	var fatte := await net.get_decisions(codice, 0)
	var n := 0
	while fatte.has(n) and s.att != null and s.fine == null:
		mo.applica(s, int(fatte[n].get("i", 0)))
		n += 1
	_avvia()

# ---------------------------------------------------------------- prove automatiche con schermate
func _foto(nome: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("NCW_PROVA") + "/" + nome + ".png")

func _prova_schermate() -> void:
	var cosa := OS.get_environment("NCW_COSA")
	if cosa == "tut":
		mostra_menu()
		await _foto("60_menu")
		mostra_manuale(2)
		await _foto("61_manuale")
		avvia_tutorial()
		await _foto("62_lezione")
		mostra_lezione(Tutorial.LEZIONI.intro, 3)
		await _foto("63_lezione4")
		var n := 0
		while s.fine == null and n < 60:
			n += 1
			if popup != null:
				chiudi_popup()
				aggiorna()
				if popup != null:
					await _foto("64_lezione_%02d" % n)
					chiudi_popup()
					aggiorna()
			if s.att == null:
				break
			if tocca_a_me():
				await _foto("65_consiglio_%02d_%s" % [n, s.att.tipo])
				_applica(int(tut_cache.i) if tut_cache.i >= 0 else 0)
			else:
				_applica(ia.decidi(s))
		get_tree().quit()
		return
	mostra_menu()
	await _foto("01_menu")
	mostra_impostazioni()
	await _foto("02_impostazioni")
	chiudi_popup()
	mostra_regole()
	await _foto("03_regole")
	chiudi_popup()
	var cfg := {"modo": "solo", "diff": 1, "scen": 0, "tipi": {"US": "U", "EU": "BOT", "CN": "BOT", "RU": "BOT"}}
	if cosa == "4":
		cfg = {"modo": "4", "diff": 0, "scen": 0, "tipi": {"US": "U", "EU": "IA", "CN": "IA", "RU": "IA"}}
	veloce = true
	nuova_partita(cfg, 12345)
	await _foto("04_obiettivi")
	var foto := 5
	var passi := 0
	var visti := {}
	while s.fine == null and passi < 4000:
		passi += 1
		if s.att == null:
			break
		if tocca_a_me():
			var tipo: String = s.att.tipo
			if not visti.has(tipo) and foto < 30:
				visti[tipo] = true
				if tipo == "op" or tipo == "paese":
					paese_sel = s.att.opz[0].get("paese", "")
					mappa.scelto = paese_sel
					aggiorna()
				await _foto("%02d_%s" % [foto, tipo])
				foto += 1
				if tipo == "carta":
					mostra_carta(int(s.att.opz[0].c), [0])
					await _foto("%02d_carta_grande" % foto)
					foto += 1
					chiudi_popup()
			_applica(ia.decidi(s))
		else:
			var p: String = s.att.p
			_applica(bot.decidi(s) if s.cfg.tipi[p] == "BOT" else ia.decidi(s))
		if int(s.turno) == 3 and int(s.round) == 2 and not visti.has("regioni"):
			visti["regioni"] = true
			mostra_regioni()
			await _foto("40_regioni")
			mostra_obiettivi()
			await _foto("41_obiettivi")
			mostra_potenza("RU")
			await _foto("42_potenza")
			mostra_diario()
			await _foto("43_diario")
			chiudi_popup()
			mappa._zoom_su(mappa.size / 2.0, 2.2)
			await _foto("44_zoom")
			mappa.vista_intera()
		if int(s.turno) >= int(OS.get_environment("NCW_TURNI") if OS.get_environment("NCW_TURNI") != "" else "4"):
			break
	await _foto("50_fine_prova")
	if s.fine != null:
		await _foto("51_fine")
	print("NCW prova finita: turno %d, %d passi" % [int(s.turno), passi])
	get_tree().quit()

# ---------------------------------------------------------------- tutorial e manuale
func in_tut() -> bool:
	return in_partita and not s.is_empty() and s.cfg.get("tut", false)

func avvia_tutorial() -> void:
	online = false
	nuova_partita(Tutorial.CFG.duplicate(true), Tutorial.SEME)

## Apre la lezione che serve in questo momento. Restituisce vero se ne ha aperta una.
func _tut_controlla() -> bool:
	if popup != null and is_instance_valid(popup):
		return false
	if not s.has("tutv"):
		s["tutv"] = {}
	var chiavi := []
	if s.fine != null:
		chiavi.append("fine")
	else:
		chiavi.append("intro")
		if s.att != null and tocca_a_me() and tenda_per == "":
			var t := int(s.turno)
			if s.att.tipo in ["carta", "alleati", "scambio"]:
				if t in [3, 6, 9]:
					chiavi.append("dopo_prestigio")
				if t in [4, 7]:
					chiavi.append("dopo_globale")
				chiavi.append("t%d" % t)
			chiavi.append(str(s.att.tipo))
	var pagine := []
	for k in chiavi:
		if Tutorial.LEZIONI.has(k) and not s.tutv.has(k):
			s.tutv[k] = true
			pagine.append_array(Tutorial.LEZIONI[k])
	if pagine.is_empty():
		return false
	mostra_lezione(pagine, 0)
	return true

func mostra_lezione(pagine: Array, i: int) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.custom_minimum_size = Vector2(min(1040.0, dim_schermo().x - 120), min(600.0, dim_schermo().y - 300))
	r.add_theme_font_size_override("normal_font_size", 24)
	r.add_theme_font_size_override("bold_font_size", 24)
	r.text = pagine[i][1]
	v.add_child(r)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	if i > 0:
		h.add_child(bottone("Indietro", mostra_lezione.bind(pagine, i - 1), 200, 24))
	var conta := etichetta("Pagina %d di %d" % [i + 1, pagine.size()] if pagine.size() > 1 else "", 20, F_TXT, C_TENUE)
	conta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(conta)
	if i < pagine.size() - 1:
		h.add_child(bottone("Avanti", mostra_lezione.bind(pagine, i + 1), 240, 24))
	else:
		h.add_child(bottone("Ho capito", func():
			chiudi_popup()
			if in_partita:
				aggiorna(), 240, 24))
	v.add_child(h)
	apri_popup(v, pagine[i][0], "lezione", false)

## Riquadro con la mossa che farebbe il tutor e il perché, in cima al pannello delle decisioni
func _tut_consiglio() -> void:
	var a: Dictionary = s.att
	if not tut_consigli:
		box_dec.add_child(bottone("Mostra il consiglio del tutor", func():
			tut_consigli = true
			_agg_decisione(), 380, 20))
		return
	var chiave := "%d/%d/%s/%d" % [int(s.get("nd", 0)), s.log.size(), a.tipo, a.opz.size()]
	if tut_cache.k != chiave:
		var i: int = ia.decidi(s)
		tut_cache = {"k": chiave, "i": i, "t": tut.perche(s, i)}
	var i: int = clampi(int(tut_cache.i), 0, a.opz.size() - 1)
	var pan := PanelContainer.new()
	pan.add_theme_stylebox_override("panel", stile(Color(0.16, 0.13, 0.08, 0.96), C_ARANCIO, 2, 8, 10))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pan.add_child(v)
	v.add_child(etichetta("CONSIGLIO DEL TUTOR", 22, F_TIT, C_ARANCIO))
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.custom_minimum_size.x = 356
	r.add_theme_font_size_override("normal_font_size", 19)
	r.add_theme_font_size_override("bold_font_size", 19)
	r.text = "[b]%s[/b]\n%s" % [str(a.opz[i].t), str(tut_cache.t)]
	v.add_child(r)
	v.add_child(bottone("Segui il consiglio", scegli.bind(i), 356, 20))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	if Tutorial.LEZIONI.has(a.tipo):
		h.add_child(bottone("Rivedi la lezione", mostra_lezione.bind(Tutorial.LEZIONI[a.tipo], 0), 175, 18))
	h.add_child(bottone("Nascondi", func():
		tut_consigli = false
		_agg_decisione(), 175, 18))
	v.add_child(h)
	box_dec.add_child(pan)
	box_dec.add_child(HSeparator.new())

func capitoli_manuale() -> Array:
	var cap := [["Le regole in breve", REGOLE]]
	cap.append_array(Tutorial.STRATEGIE)
	var nomi := {"intro": "Lezione: le basi", "ob_scarta": "Lezione: obiettivi e schieramento", "alleati": "Lezione: gli scambi di carte",
		"carta": "Lezione: il round e le carte", "op": "Lezione: i punti operazione", "veto": "Lezione: il veto e gli eventi",
		"t2": "Lezione: turno per turno"}
	var gruppi := {"intro": ["intro"], "ob_scarta": ["ob_scarta", "schier", "dichiara"], "alleati": ["alleati", "regalo", "scambio", "scambio_dai"],
		"carta": ["carta"], "op": ["op", "paga"], "veto": ["veto", "paese", "ev_scelta", "potenza", "media_bonus"],
		"t2": ["t2", "t3", "t4", "t5", "t6", "t7", "t8", "t9"]}
	for g in ["intro", "ob_scarta", "alleati", "carta", "op", "veto", "t2"]:
		var testo := ""
		for k in gruppi[g]:
			for pag in Tutorial.LEZIONI[k]:
				testo += "[b]%s[/b]\n%s\n\n" % [str(pag[0]).to_upper(), pag[1]]
		cap.append([nomi[g], testo])
	return cap

func mostra_manuale(quale := 0) -> void:
	var cap := capitoli_manuale()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	var elenco := VBoxContainer.new()
	elenco.add_theme_constant_override("separation", 6)
	for k in cap.size():
		var b := bottone(cap[k][0], mostra_manuale.bind(k), 330, 20)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if k == quale:
			b.add_theme_stylebox_override("normal", stile(C_PAN2, C_ARANCIO, 2, 8, 8))
		elenco.add_child(b)
	h.add_child(_scorri(elenco, 350, 760))
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.custom_minimum_size = Vector2(min(1000.0, dim_schermo().x - 520), min(760.0, dim_schermo().y - 220))
	r.add_theme_font_size_override("normal_font_size", 22)
	r.add_theme_font_size_override("bold_font_size", 22)
	r.text = cap[quale][1]
	h.add_child(r)
	apri_popup(h, "Manuale: " + cap[quale][0], "regole")
