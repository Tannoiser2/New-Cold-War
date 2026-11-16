extends SceneTree
## Prova del collegamento online contro il finto Firebase (tests/firebase_mock.py):
## stanza, avvio, mosse numerate, rientro e salvataggio in rete.
## FR_DB_URL=http://127.0.0.1:8765/db FR_AUTH_URL=.../signup FR_REFRESH_URL=.../refresh godot --headless -s res://tests/rete.gd

func _init() -> void:
	_prova.call_deferred()

func _prova() -> void:
	var net := Rete.new()
	root.add_child(net)
	var errori := 0
	var codice: String = await net.create_room("Stefano", {"cfg": {"modo": "4"}, "posti": ["US", "EU"]})
	if codice.length() != 4:
		push_error("stanza non creata: " + net.last_error); errori += 1
	var room: Dictionary = await net.room(codice)
	if str(room.get("status", "")) != "lobby" or not Rete._as_dict(room.get("seats", {})).has("0"):
		push_error("stanza letta male: " + str(room)); errori += 1
	if await net.join_room(codice, "Stefano", 4) != 0:
		push_error("il rientro non ritrova il posto 0"); errori += 1
	if not await net.start_room(codice, {"seme": 42}):
		push_error("avvio fallito: " + net.last_error); errori += 1
	for n in 3:
		if not await net.post_decision(codice, n, {"i": n + 1, "p": "US"}):
			push_error("mossa %d non scritta: %s" % [n, net.last_error]); errori += 1
	if await net.post_decision(codice, 1, {"i": 9, "p": "US"}):
		push_error("una mossa già scritta è stata sovrascritta"); errori += 1
	var fatte: Dictionary = await net.get_decisions(codice, 0)
	if fatte.size() != 3 or int(fatte[1].i) != 2:
		push_error("mosse rilette male: " + str(fatte)); errori += 1
	var una = await net.get_decision(codice, 2)
	if not (una is Dictionary) or int(una.get("i", 0)) != 3:
		push_error("mossa 2 riletta male"); errori += 1
	if await net.get_decision(codice, 3) != null:
		push_error("la mossa 3 non dovrebbe esistere"); errori += 1
	var mo := Motore.new()
	var s := mo.nuova({"modo": "4", "diff": 0, "scen": 0, "tipi": {"US": "U", "EU": "IA", "CN": "IA", "RU": "IA"}}, 7)
	if not await net.salva_partita({"s": s, "locali": ["US"]}):
		push_error("salvataggio in rete fallito: " + net.last_error); errori += 1
	var letto: Dictionary = await net.carica_partita()
	if not letto.has("s") or JSON.stringify(Motore.normalizza(letto.s)) != JSON.stringify(s):
		push_error("il salvataggio riletto è diverso"); errori += 1
	print("PROVA RETE: %s" % ("tutto bene" if errori == 0 else "%d errori" % errori))
	quit(1 if errori > 0 else 0)
