extends SceneTree
## Sfida fra due IA: in ogni partita a quattro una potenza (a rotazione) usa l'IA nuova, le altre quella di confronto.
## godot --headless --path . -s res://tests/sfida.gd -- [partite] [seme] [res://tests/ia_vecchia.gd]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 8
	var seme0 := int(args[1]) if args.size() > 1 else 1
	var altra: String = args[2] if args.size() > 2 else "res://tests/ia_vecchia.gd"
	var mo := Motore.new()
	var bot = load("res://scripts/bot.gd").new(mo)
	var nuova = load("res://scripts/ia.gd").new(mo, bot)
	var vecchia = load(altra).new(mo, bot)
	var vinte := {}
	var giocate := {}
	var t0 := Time.get_ticks_msec()
	var t_nuova := 0
	var n_nuova := 0
	for k in n:
		var io: String = Dati.POTENZE[k % 4]
		var s := mo.nuova({"modo": "4", "diff": 0, "scen": 0, "tipi": {"US": "IA", "EU": "IA", "CN": "IA", "RU": "IA"}}, seme0 + (k / 4) * 7919)
		var passi := 0
		while s.fine == null and s.att != null and passi < 30000:
			var i := 0
			if s.att.p == io:
				var t1 := Time.get_ticks_usec()
				i = nuova.decidi(s)
				t_nuova += Time.get_ticks_usec() - t1
				n_nuova += 1
			else:
				i = vecchia.decidi(s)
			mo.applica(s, i)
			passi += 1
		giocate[io] = giocate.get(io, 0) + 1
		var ok: bool = s.fine != null and io in s.fine.vince
		if ok:
			vinte[io] = vinte.get(io, 0) + 1
		print("partita %d: nuova IA con %s %s. PV %s. %s" % [k, io, "VINCE" if ok else "perde", str(s.pv), s.fine.motivo if s.fine != null else "non finita"])
	var tot := 0
	for p in vinte:
		tot += vinte[p]
	print("Nuova IA: %d vittorie su %d (%s su %s). Tempo %d s, %.1f ms a decisione" % [tot, n, str(vinte), str(giocate), (Time.get_ticks_msec() - t0) / 1000, float(t_nuova) / 1000.0 / max(1, n_nuova)])
	quit()
