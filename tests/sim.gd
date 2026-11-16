extends SceneTree
## Partite automatiche: controlla che finiscano senza errori.
## godot --headless --path . -s res://tests/sim.gd -- [partite] [modo: 4|3|2|solo] [chi: caso|ia] [seme] [log]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 5
	var modo: String = args[1] if args.size() > 1 else "4"
	var chi: String = args[2] if args.size() > 2 else "caso"
	var seme0 := int(args[3]) if args.size() > 3 else 1
	var mo := Motore.new()
	var bot = load("res://scripts/bot.gd").new(mo)
	var ia = load("res://scripts/ia.gd").new(mo, bot)
	var vitt := {}
	var t0 := Time.get_ticks_msec()
	var tipi_dec := {}
	for k in n:
		var r := RandomNumberGenerator.new()
		r.seed = seme0 + k
		var cfg := {"modo": modo, "diff": k % 3, "scen": k % 4, "tipi": {}}
		var tipo := "U" if chi == "caso" else "IA"
		match modo:
			"4":
				cfg.tipi = {"US": tipo, "EU": tipo, "CN": tipo, "RU": tipo}
			"3":
				var b: String = ["EU", "CN"][k % 2]
				cfg.tipi = {"US": tipo, "EU": tipo, "CN": tipo, "RU": tipo}
				cfg.tipi[b] = "BOT"
			"2":
				cfg.tipi = {"US": "BOT", "EU": "BOT", "CN": "BOT", "RU": "BOT"}
				for p in Dati.SCENARI[k % 4].g:
					cfg.tipi[p] = tipo
			"solo":
				cfg.tipi = {"US": "BOT", "EU": "BOT", "CN": "BOT", "RU": "BOT"}
				cfg.tipi[Dati.POTENZE[k % 4]] = tipo
		var s := mo.nuova(cfg, seme0 + k * 7919)
		var passi := 0
		while s.fine == null and passi < 30000:
			if s.att == null:
				push_error("nessuna decisione in attesa: pila " + str(s.pila.back() if not s.pila.is_empty() else "vuota"))
				break
			var opz: Array = s.att.opz
			tipi_dec[s.att.tipo] = tipi_dec.get(s.att.tipo, 0) + 1
			var i := 0
			var p: String = s.att.p
			if mo.e_bot(s, p):
				i = bot.decidi(s)
			elif chi == "ia":
				i = ia.decidi(s)
			else:
				i = r.randi_range(0, opz.size() - 1)
			mo.applica(s, i)
			passi += 1
		if s.fine == null:
			push_error("partita %d non finita dopo %d passi (turno %d)" % [k, passi, s.turno])
			print(s.log.slice(-12))
			continue
		var v: String = "+".join(s.fine.vince)
		vitt[v] = vitt.get(v, 0) + 1
		print("partita %d (%s diff %d): vince %s al turno %d, %d decisioni. PV %s. %s" % [k, modo, cfg.diff, v, s.turno, passi, str(s.pv), s.fine.motivo])
		if args.size() > 4 and args[4] == "log":
			for riga in s.log:
				print("   ", riga)
		# lo stato deve sopravvivere a un salvataggio in JSON
		var copia = Motore.normalizza(JSON.parse_string(JSON.stringify(s)))
		if JSON.stringify(copia) != JSON.stringify(s):
			push_error("lo stato cambia dopo il passaggio in JSON")
	print("Vittorie: %s. Tempo %d ms" % [str(vitt), Time.get_ticks_msec() - t0])
	print(tipi_dec)
	quit()
