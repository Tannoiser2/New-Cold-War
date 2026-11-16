## Dati fissi di New Cold War: potenze, regioni, sottoregioni, paesi, obiettivi e tabelle dei bot.
## Le carte Evento stanno in carte.gd.
class_name Dati
extends RefCounted

const POTENZE := ["US", "EU", "CN", "RU"]
const NOME := {"US": "Stati Uniti", "EU": "Unione Europea", "CN": "Cina", "RU": "Russia", "N": "Neutrale"}
const NOME_BREVE := {"US": "USA", "EU": "UE", "CN": "Cina", "RU": "Russia", "N": "Neutrale"}
const BLOCCO := {"US": "B", "EU": "B", "CN": "R", "RU": "R"}
const ALLEATO := {"US": "EU", "EU": "US", "CN": "RU", "RU": "CN"}
const NOME_BLOCCO := {"B": "blocco blu", "R": "blocco rosso"}
## Prestigio iniziale (dalle bandiere sul tracciato)
const PREST_INIZ := {"US": 1, "EU": 0, "CN": -1, "RU": -2}

## Regioni: nome, paesi minimi per il controllo, premio per potenza al Punteggio Globale
const REGIONI := {
	"EUR": {"n": "Europa", "min": 5, "premio": {"EU": 4, "US": 8, "RU": 6, "CN": 0}},
	"MEA": {"n": "Medio Oriente", "min": 4, "premio": {"EU": 8, "US": 3, "RU": 3, "CN": 8}},
	"CAM": {"n": "America Centrale", "min": 4, "premio": {"EU": 4, "US": 2, "RU": 5, "CN": 7}},
	"SAM": {"n": "Sud America", "min": 4, "premio": {"EU": 5, "US": 5, "RU": 4, "CN": 7}},
	"AFR": {"n": "Africa", "min": 9, "premio": {"EU": 3, "US": 6, "RU": 5, "CN": 5}},
	"ASI": {"n": "Asia", "min": 4, "premio": {"EU": 9, "US": 5, "RU": 6, "CN": 4}},
	"SEA": {"n": "Sud-est asiatico", "min": 3, "premio": {"EU": 7, "US": 4, "RU": 5, "CN": 2}},
}
## Ordine del Punteggio Globale
const ORDINE_REG := ["EUR", "MEA", "CAM", "SAM", "AFR", "ASI", "SEA"]
## Regioni senza accesso all'inizio (la Cina in Europa non entra mai)
const CHIUSE := {"US": [], "RU": [], "CN": ["EUR", "MEA", "CAM", "SAM", "AFR"], "EU": ["MEA", "CAM", "SAM", "ASI", "SEA"]}
## Decennio stampato sui lucchetti (solo per la grafica)
const LUCCHETTI := {"CAM_EU": 1, "SAM_EU": 1, "ASI_EU": 2, "SEA_EU": 2, "MEA_EU": 2, "AFR_CN": 2, "CAM_CN": 2, "MEA_CN": 3, "SAM_CN": 3}

## Paesi: n nome, reg regione, sb stabilità per il blocco blu, sr per il blocco rosso,
## t tipo (1 non geostrategico, 2 geostrategico, 3 potenza regionale), orb potenza di cui è in ORBITA
const PAESI := {
	"cuba": {"n": "Cuba", "reg": "CAM", "sb": 3, "sr": 2, "t": 2, "orb": "RU"},
	"haiti": {"n": "Haiti", "reg": "CAM", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"dominicana": {"n": "Rep. Dominicana", "reg": "CAM", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"mexico": {"n": "Messico", "reg": "CAM", "sb": 2, "sr": 3, "t": 3, "orb": "US"},
	"guatemala": {"n": "Guatemala", "reg": "CAM", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"salvador": {"n": "El Salvador", "reg": "CAM", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"honduras": {"n": "Honduras", "reg": "CAM", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"costarica": {"n": "Costa Rica", "reg": "CAM", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"nicaragua": {"n": "Nicaragua", "reg": "CAM", "sb": 2, "sr": 1, "t": 1, "orb": "RU"},
	"panama": {"n": "Panama", "reg": "CAM", "sb": 2, "sr": 3, "t": 2, "orb": "US"},
	"colombia": {"n": "Colombia", "reg": "SAM", "sb": 2, "sr": 3, "t": 1, "orb": "US"},
	"ecuador": {"n": "Ecuador", "reg": "SAM", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"peru": {"n": "Perù", "reg": "SAM", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"bolivia": {"n": "Bolivia", "reg": "SAM", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"chile": {"n": "Cile", "reg": "SAM", "sb": 3, "sr": 3, "t": 1, "orb": ""},
	"argentina": {"n": "Argentina", "reg": "SAM", "sb": 2, "sr": 2, "t": 2, "orb": ""},
	"uruguay": {"n": "Uruguay", "reg": "SAM", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"paraguay": {"n": "Paraguay", "reg": "SAM", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"brazil": {"n": "Brasile", "reg": "SAM", "sb": 2, "sr": 2, "t": 3, "orb": ""},
	"venezuela": {"n": "Venezuela", "reg": "SAM", "sb": 2, "sr": 1, "t": 2, "orb": "RU"},
	"poland": {"n": "Polonia", "reg": "EUR", "sb": 3, "sr": 4, "t": 1, "orb": "EU"},
	"cechia": {"n": "Rep. Ceca", "reg": "EUR", "sb": 3, "sr": 4, "t": 1, "orb": "EU"},
	"slovakia": {"n": "Slovacchia", "reg": "EUR", "sb": 3, "sr": 4, "t": 1, "orb": "EU"},
	"hungary": {"n": "Ungheria", "reg": "EUR", "sb": 3, "sr": 4, "t": 1, "orb": "EU"},
	"balcani": {"n": "Rep. Balcaniche", "reg": "EUR", "sb": 2, "sr": 2, "t": 2, "orb": ""},
	"baltici": {"n": "Rep. Baltiche", "reg": "EUR", "sb": 3, "sr": 3, "t": 1, "orb": ""},
	"belarus": {"n": "Bielorussia", "reg": "EUR", "sb": 3, "sr": 2, "t": 1, "orb": "RU"},
	"ukraine": {"n": "Ucraina", "reg": "EUR", "sb": 3, "sr": 2, "t": 1, "orb": "RU"},
	"romania": {"n": "Romania", "reg": "EUR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"bulgaria": {"n": "Bulgaria", "reg": "EUR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"caucaso": {"n": "Rep. Caucasiche", "reg": "EUR", "sb": 3, "sr": 2, "t": 2, "orb": "RU"},
	"turkey": {"n": "Turchia", "reg": "EUR", "sb": 2, "sr": 3, "t": 2, "orb": "US"},
	"israel": {"n": "Israele", "reg": "MEA", "sb": 3, "sr": 4, "t": 2, "orb": "US"},
	"jordan": {"n": "Giordania", "reg": "MEA", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"egypt": {"n": "Egitto", "reg": "MEA", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"lebanon": {"n": "Libano", "reg": "MEA", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"syria": {"n": "Siria", "reg": "MEA", "sb": 2, "sr": 1, "t": 1, "orb": "RU"},
	"yemen": {"n": "Yemen", "reg": "MEA", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"arabia": {"n": "Arabia Saudita", "reg": "MEA", "sb": 3, "sr": 4, "t": 1, "orb": "US"},
	"iraq": {"n": "Iraq", "reg": "MEA", "sb": 1, "sr": 1, "t": 2, "orb": ""},
	"iran": {"n": "Iran", "reg": "MEA", "sb": 3, "sr": 2, "t": 2, "orb": "RU"},
	"golfo": {"n": "Stati del Golfo", "reg": "MEA", "sb": 3, "sr": 4, "t": 1, "orb": "US"},
	"morocco": {"n": "Marocco", "reg": "AFR", "sb": 2, "sr": 3, "t": 1, "orb": "EU"},
	"algeria": {"n": "Algeria", "reg": "AFR", "sb": 2, "sr": 3, "t": 2, "orb": "EU"},
	"tunisia": {"n": "Tunisia", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"libya": {"n": "Libia", "reg": "AFR", "sb": 2, "sr": 1, "t": 2, "orb": "RU"},
	"mauritania": {"n": "Mauritania", "reg": "AFR", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"mali": {"n": "Mali", "reg": "AFR", "sb": 1, "sr": 2, "t": 1, "orb": "EU"},
	"niger": {"n": "Niger", "reg": "AFR", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"chad": {"n": "Ciad", "reg": "AFR", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"sudan": {"n": "Sudan", "reg": "AFR", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"somalia": {"n": "Somalia", "reg": "AFR", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"ethiopia": {"n": "Etiopia", "reg": "AFR", "sb": 2, "sr": 1, "t": 1, "orb": "RU"},
	"kenya": {"n": "Kenya", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"cameroon": {"n": "Camerun", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"congo": {"n": "Congo", "reg": "AFR", "sb": 1, "sr": 1, "t": 2, "orb": ""},
	"angola": {"n": "Angola", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"senegal": {"n": "Senegal", "reg": "AFR", "sb": 2, "sr": 3, "t": 1, "orb": "EU"},
	"avorio": {"n": "Costa d'Avorio", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"nigeria": {"n": "Nigeria", "reg": "AFR", "sb": 2, "sr": 2, "t": 2, "orb": ""},
	"tanzania": {"n": "Tanzania", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"zimbabwe": {"n": "Zimbabwe", "reg": "AFR", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"namibia": {"n": "Namibia", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"botswana": {"n": "Botswana", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"mozambique": {"n": "Mozambico", "reg": "AFR", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"sudafrica": {"n": "Sudafrica", "reg": "AFR", "sb": 2, "sr": 3, "t": 3, "orb": "US"},
	"kazakhstan": {"n": "Kazakistan", "reg": "ASI", "sb": 3, "sr": 2, "t": 1, "orb": "RU"},
	"afghanistan": {"n": "Afghanistan", "reg": "ASI", "sb": 2, "sr": 1, "t": 1, "orb": "RU"},
	"pakistan": {"n": "Pakistan", "reg": "ASI", "sb": 2, "sr": 2, "t": 2, "orb": ""},
	"india": {"n": "India", "reg": "ASI", "sb": 3, "sr": 3, "t": 3, "orb": ""},
	"bangladesh": {"n": "Bangladesh", "reg": "ASI", "sb": 1, "sr": 1, "t": 1, "orb": ""},
	"coreanord": {"n": "Corea del Nord", "reg": "ASI", "sb": 3, "sr": 2, "t": 2, "orb": "CN"},
	"coreasud": {"n": "Corea del Sud", "reg": "ASI", "sb": 3, "sr": 4, "t": 2, "orb": "US"},
	"japan": {"n": "Giappone", "reg": "ASI", "sb": 3, "sr": 4, "t": 3, "orb": "US"},
	"taiwan": {"n": "Taiwan", "reg": "ASI", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"australia": {"n": "Australia", "reg": "ASI", "sb": 3, "sr": 4, "t": 1, "orb": "US"},
	"myanmar": {"n": "Myanmar", "reg": "SEA", "sb": 2, "sr": 1, "t": 1, "orb": "CN"},
	"laos": {"n": "Laos", "reg": "SEA", "sb": 2, "sr": 1, "t": 1, "orb": "CN"},
	"cambodia": {"n": "Cambogia", "reg": "SEA", "sb": 2, "sr": 1, "t": 1, "orb": "CN"},
	"thailand": {"n": "Thailandia", "reg": "SEA", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"malaysia": {"n": "Malesia", "reg": "SEA", "sb": 2, "sr": 2, "t": 1, "orb": ""},
	"indonesia": {"n": "Indonesia", "reg": "SEA", "sb": 2, "sr": 2, "t": 2, "orb": ""},
	"vietnam": {"n": "Vietnam", "reg": "SEA", "sb": 3, "sr": 2, "t": 1, "orb": "RU"},
	"philippines": {"n": "Filippine", "reg": "SEA", "sb": 2, "sr": 3, "t": 1, "orb": "US"},
}

## Sottoregioni: nome, paesi, premio per potenza (una volta sola in tutta la partita)
const SOTTO := {
	"caraibi": {"n": "Caraibi", "p": ["cuba", "haiti", "dominicana"], "premio": {"CN": 7, "RU": 3, "EU": 5, "US": 5}},
	"ande": {"n": "Comunità Andina", "p": ["colombia", "ecuador", "peru", "bolivia"], "premio": {"CN": 7, "RU": 5, "EU": 4, "US": 3}},
	"conosud": {"n": "Cono Sud", "p": ["argentina", "uruguay", "chile"], "premio": {"CN": 6, "RU": 4, "EU": 5, "US": 4}},
	"marnero": {"n": "Mar Nero", "p": ["ukraine", "caucaso", "bulgaria", "romania"], "premio": {"CN": 0, "RU": 5, "EU": 7, "US": 9}},
	"golfo": {"n": "Golfo Persico", "p": ["arabia", "golfo", "iraq", "iran"], "premio": {"CN": 12, "RU": 7, "EU": 10, "US": 5}},
	"maghreb": {"n": "Maghreb", "p": ["morocco", "algeria", "tunisia", "libya"], "premio": {"CN": 6, "RU": 6, "EU": 3, "US": 5}},
	"sahel": {"n": "Sahel", "p": ["mauritania", "mali", "niger", "chad", "sudan"], "premio": {"CN": 5, "RU": 5, "EU": 2, "US": 3}},
	"corno": {"n": "Corno d'Africa", "p": ["ethiopia", "somalia", "kenya"], "premio": {"CN": 2, "RU": 2, "EU": 4, "US": 4}},
	"africacentrale": {"n": "Africa Centrale", "p": ["cameroon", "congo", "angola"], "premio": {"CN": 3, "RU": 3, "EU": 3, "US": 3}},
	"asiacentrale": {"n": "Asia Centrale", "p": ["kazakhstan", "afghanistan"], "premio": {"CN": 2, "RU": 1, "EU": 9, "US": 5}},
	"india": {"n": "Subcontinente Indiano", "p": ["pakistan", "india", "bangladesh"], "premio": {"CN": 3, "RU": 4, "EU": 8, "US": 4}},
	"corea": {"n": "Penisola Coreana", "p": ["coreanord", "coreasud"], "premio": {"CN": 4, "RU": 4, "EU": 8, "US": 4}},
	"marcinese": {"n": "Mar Cinese Meridionale", "p": ["taiwan", "philippines", "vietnam", "malaysia", "indonesia"], "premio": {"CN": 4, "RU": 5, "EU": 9, "US": 5}},
}

## Schieramento iniziale (partita a 4 e a 3)
const SCHIER := {
	"US": [["turkey", "israel", "philippines"], ["panama", "colombia", "coreasud"]],
	"EU": [["poland", "slovakia", "algeria"], ["cechia", "morocco", "senegal"]],
	"CN": [["coreanord", "laos"]],
	"RU": [["cuba", "caucaso", "syria", "vietnam"], ["venezuela", "ukraine", "iran", "libya"]],
}
## Solitario: schieramento del giocatore per difficoltà (0 principiante, 1 intermedio, 2 esperto)
const SCHIER_SOLO := {
	"US": [[["turkey", "israel", "philippines"], ["turkey", "philippines"], ["turkey"]], [["panama", "colombia", "coreasud"], ["colombia", "coreasud"], ["coreasud"]]],
	"EU": [[["poland", "slovakia", "algeria"], ["poland", "algeria"], ["algeria"]], [["cechia", "morocco", "senegal"], ["cechia", "morocco"], ["cechia"]]],
	"CN": [[["coreanord", "laos"], ["coreanord"], []]],
	"RU": [[["cuba", "caucaso", "syria", "vietnam"], ["cuba", "caucaso", "syria"], ["cuba", "syria"]], [["venezuela", "ukraine", "iran", "libya"], ["venezuela", "ukraine", "iran"], ["venezuela", "ukraine"]]],
}
## Schieramento dei bot per difficoltà
const SCHIER_BOT := {
	"CN": [["coreanord", "laos"], ["coreanord", "laos", "sudan"], ["coreanord", "laos", "cambodia", "sudan"]],
	"EU": [["poland", "algeria"], ["poland", "algeria", "morocco"], ["poland", "slovakia", "algeria", "morocco"]],
	"RU": [["venezuela", "ukraine", "iran", "libya"], ["venezuela", "ukraine", "iran", "libya", "cuba"], ["venezuela", "ukraine", "iran", "libya", "cuba", "vietnam"]],
	"US": [["turkey", "philippines"], ["turkey", "philippines", "israel"], ["turkey", "philippines", "israel", "colombia"]],
}
## Scenari a due giocatori: potenze umane, obiettivi tolti, lucchetti aperti, schieramenti A e B
const SCENARI := [
	{"n": "La Guerra Fredda continua", "sotto": "Stati Uniti contro Russia", "g": ["US", "RU"], "via": [], "apre": {},
		"sch": {"US": [["israel", "colombia", "turkey"], ["arabia", "panama", "australia"]], "RU": [["iran", "venezuela", "ukraine", "angola"], ["iran", "cuba", "vietnam", "afghanistan"]]}},
	{"n": "Lotta per il dominio del mondo", "sotto": "Cina contro Stati Uniti", "g": ["CN", "US"], "via": [15], "apre": {"CN": ["AFR", "SAM"]},
		"sch": {"CN": [["coreanord", "myanmar", "sudan", "chile"], ["coreanord", "cambodia", "nigeria", "ecuador"]], "US": [["coreasud", "malaysia", "colombia"], ["australia", "philippines", "tanzania"]]}},
	{"n": "Confronto sull'Europa", "sotto": "Russia contro Unione Europea", "g": ["RU", "EU"], "via": [22], "apre": {"EU": ["SAM"]},
		"sch": {"RU": [["caucaso", "belarus", "bolivia", "libya"], ["ukraine", "belarus", "venezuela", "ethiopia"]], "EU": [["cechia", "romania", "senegal"], ["poland", "bulgaria", "uruguay"]]}},
	{"n": "Le nuove potenze e la periferia", "sotto": "Cina contro Unione Europea", "g": ["CN", "EU"], "via": [6, 31], "apre": {"CN": ["AFR", "SAM"], "EU": ["SAM"]},
		"sch": {"CN": [["laos", "nigeria", "chile"], ["coreanord", "sudan", "chile"]], "EU": [["poland", "algeria", "uruguay"], ["cechia", "morocco", "argentina"]]}},
]
## Obiettivi tolti nel solitario
const VIA_SOLO := {"CN": [1, 7], "US": [10, 15], "RU": [20, 23], "EU": [29, 31]}

## Obiettivi: p potenza, pv premio, t testo, c condizioni (tutte da soddisfare):
## ["reg", R] controllo della regione; ["reg_o", [R1, R2]] una delle due; ["paesi", n] almeno n paesi;
## ["pr", n] almeno n potenze regionali; ["prest", n] prestigio sopra n; ["media", n] media del blocco sopra n;
## ["geo_reg", n] almeno un geostrategico in n regioni; ["orbita", n] almeno n paesi della propria ORBITA (0 = tutti);
## ["ha", [paesi]] controlla tutti; ["uno", [paesi]] almeno uno; ["tra", [regioni], n, geo] almeno n paesi fra le regioni (con geo geostrategici)
const OBIETTIVI := {
	1: {"p": "CN", "pv": 17, "t": "Asia + Sud America", "c": [["reg", "ASI"], ["reg", "SAM"]]},
	2: {"p": "CN", "pv": 16, "t": "Asia + Africa", "c": [["reg", "ASI"], ["reg", "AFR"]]},
	3: {"p": "CN", "pv": 15, "t": "Sud America + Sud-est asiatico", "c": [["reg", "SAM"], ["reg", "SEA"]]},
	4: {"p": "CN", "pv": 14, "t": "Controlla almeno 18 paesi (comprese 2 Potenze Regionali)", "c": [["paesi", 18], ["pr", 2]]},
	5: {"p": "CN", "pv": 14, "t": "Africa + Sud-est asiatico", "c": [["reg", "AFR"], ["reg", "SEA"]]},
	6: {"p": "CN", "pv": 13, "t": "Sud-est asiatico + almeno 2 Potenze Regionali + Prestigio sopra 2", "c": [["reg", "SEA"], ["pr", 2], ["prest", 2]]},
	7: {"p": "CN", "pv": 11, "t": "Asia + Sud-est asiatico + Media sopra 1", "c": [["reg", "ASI"], ["reg", "SEA"], ["media", 1]]},
	8: {"p": "CN", "pv": 9, "t": "Asia + almeno 1 paese GEO in 4 regioni", "c": [["reg", "ASI"], ["geo_reg", 4]]},
	9: {"p": "US", "pv": 17, "t": "Asia + Medio Oriente", "c": [["reg", "ASI"], ["reg", "MEA"]]},
	10: {"p": "US", "pv": 15, "t": "Sud-est asiatico + America Centrale o Sud America", "c": [["reg", "SEA"], ["reg_o", ["CAM", "SAM"]]]},
	11: {"p": "US", "pv": 15, "t": "Controlla almeno 11 paesi della tua ORBITA + Prestigio sopra 2", "c": [["orbita", 11], ["prest", 2]]},
	12: {"p": "US", "pv": 14, "t": "Medio Oriente + Sud America", "c": [["reg", "MEA"], ["reg", "SAM"]]},
	13: {"p": "US", "pv": 13, "t": "Sud America + America Centrale", "c": [["reg", "SAM"], ["reg", "CAM"]]},
	14: {"p": "US", "pv": 13, "t": "Africa", "c": [["reg", "AFR"]]},
	15: {"p": "US", "pv": 10, "t": "Medio Oriente + America Centrale", "c": [["reg", "MEA"], ["reg", "CAM"]]},
	16: {"p": "US", "pv": 10, "t": "Asia (compresi Giappone, Corea del Sud e Australia) + Media sopra 1", "c": [["reg", "ASI"], ["ha", ["japan", "coreasud", "australia"]], ["media", 1]]},
	17: {"p": "RU", "pv": 16, "t": "Controlla Rep. Caucasiche, Ucraina, Bielorussia e una fra Rep. Baltiche, Bulgaria e Romania + America Centrale", "c": [["ha", ["caucaso", "ukraine", "belarus"]], ["uno", ["baltici", "bulgaria", "romania"]], ["reg", "CAM"]]},
	18: {"p": "RU", "pv": 15, "t": "Controlla almeno 11 paesi della tua ORBITA + Prestigio sopra 0", "c": [["orbita", 11], ["prest", 0]]},
	19: {"p": "RU", "pv": 15, "t": "Medio Oriente + almeno 2 Potenze Regionali + Media sopra 1", "c": [["reg", "MEA"], ["pr", 2], ["media", 1]]},
	20: {"p": "RU", "pv": 15, "t": "Sud America + America Centrale", "c": [["reg", "SAM"], ["reg", "CAM"]]},
	21: {"p": "RU", "pv": 14, "t": "Africa", "c": [["reg", "AFR"]]},
	22: {"p": "RU", "pv": 12, "t": "Controlla almeno 7 paesi fra Asia e Sud-est asiatico (compreso 1 GEO)", "c": [["tra", ["ASI", "SEA"], 7, 1]]},
	23: {"p": "RU", "pv": 10, "t": "Medio Oriente + Sud America", "c": [["reg", "MEA"], ["reg", "SAM"]]},
	24: {"p": "RU", "pv": 10, "t": "Europa", "c": [["reg", "EUR"]]},
	25: {"p": "EU", "pv": 16, "t": "Africa + America Centrale o Sud America", "c": [["reg", "AFR"], ["reg_o", ["CAM", "SAM"]]]},
	26: {"p": "EU", "pv": 13, "t": "Europa + almeno 2 Potenze Regionali + Media sopra 2", "c": [["reg", "EUR"], ["pr", 2], ["media", 2]]},
	27: {"p": "EU", "pv": 15, "t": "Controlla tutti i paesi della tua ORBITA + almeno 1 paese GEO in 4 regioni", "c": [["orbita", 0], ["geo_reg", 4]]},
	28: {"p": "EU", "pv": 15, "t": "Europa + Sud America", "c": [["reg", "EUR"], ["reg", "SAM"]]},
	29: {"p": "EU", "pv": 14, "t": "Europa + Africa", "c": [["reg", "EUR"], ["reg", "AFR"]]},
	30: {"p": "EU", "pv": 13, "t": "Sud America (compresi Brasile e Argentina) + Prestigio sopra 3", "c": [["reg", "SAM"], ["ha", ["brazil", "argentina"]], ["prest", 3]]},
	31: {"p": "EU", "pv": 12, "t": "Europa + America Centrale", "c": [["reg", "EUR"], ["reg", "CAM"]]},
	32: {"p": "EU", "pv": 10, "t": "Controlla almeno 18 paesi (comprese 2 Potenze Regionali)", "c": [["paesi", 18], ["pr", 2]]},
}

## Scambio con la pila degli avanzi (turni 3, 6, 9): carte scambiabili per posizione nei PV, secondo il numero di giocatori
const SCAMBIO := {
	4: {3: [0, 0, 1, 1], 6: [0, 0, 1, 2], 9: [0, 1, 1, 2]},
	3: {3: [0, 0, 1], 6: [0, 0, 1], 9: [0, 1, 2]},
	2: {3: [0, 1], 6: [0, 1], 9: [0, 2]},
}

## Effetti del tracciato del Prestigio ai controlli (turni 2, 5, 8): [PV, effetto]
## effetto: "" niente, "op" riserva OP, "mr" riserva media, "op2" 2 OP da giocare (o da pagare se negativo)
const PRESTIGIO := {5: [8, "op2"], 4: [9, ""], 3: [4, "mr"], 2: [4, ""], 1: [0, "op"], 0: [0, ""]}

# ---------------------------------------------------------------- bot ufficiali
## Le tre regioni di ogni bot, in ordine di priorità
const BOT_REG := {"CN": ["ASI", "SEA", "AFR"], "EU": ["EUR", "AFR", "SAM"], "RU": ["SAM", "MEA", "EUR"], "US": ["MEA", "CAM", "ASI"]}
## Paesi da controllare per il "controllo rinforzato" (uno più del minimo)
## Ordine dei paesi nelle tabelle di priorità
const BOT_ORD := {
	"CN": {"ASI": ["coreanord", "india", "pakistan", "bangladesh", "afghanistan", "kazakhstan", "taiwan", "coreasud", "japan", "australia"],
		"SEA": ["laos", "cambodia", "myanmar", "indonesia", "vietnam", "malaysia", "philippines", "thailand"],
		"AFR": ["somalia", "kenya", "ethiopia", "congo", "cameroon", "angola", "sudafrica", "mozambique", "botswana", "avorio", "nigeria", "libya", "niger", "chad", "mauritania", "sudan", "mali"]},
	"EU": {"EUR": ["turkey", "bulgaria", "romania", "hungary", "cechia", "balcani", "baltici", "poland", "slovakia", "caucaso", "ukraine", "belarus"],
		"AFR": ["mali", "mauritania", "chad", "niger", "sudan", "sudafrica", "algeria", "morocco", "tunisia", "libya", "senegal", "congo", "cameroon", "angola", "somalia", "kenya", "ethiopia"],
		"SAM": ["brazil", "argentina", "uruguay", "chile", "colombia", "ecuador", "bolivia", "peru", "paraguay", "venezuela"]},
	"RU": {"SAM": ["brazil", "venezuela", "ecuador", "bolivia", "colombia", "peru", "paraguay", "argentina", "uruguay", "chile"],
		"MEA": ["iran", "syria", "jordan", "iraq", "yemen", "lebanon", "egypt", "israel", "arabia", "golfo"],
		"EUR": ["caucaso", "ukraine", "romania", "bulgaria", "belarus", "baltici", "balcani", "turkey", "hungary", "poland", "cechia", "slovakia"]},
	"US": {"MEA": ["israel", "arabia", "golfo", "jordan", "egypt", "iraq", "yemen", "iran", "lebanon", "syria"],
		"CAM": ["mexico", "panama", "dominicana", "haiti", "cuba", "guatemala", "salvador", "honduras", "costarica", "nicaragua"],
		"ASI": ["japan", "coreasud", "australia", "india", "pakistan", "bangladesh", "taiwan", "coreanord", "afghanistan", "kazakhstan"]},
}
## Premio dei bot per le loro regioni: [principiante, intermedio, esperto] per prima e seconda regione
const BOT_PREMIO := {"CN": [[4, 4, 8], [2, 4, 4]], "EU": [[4, 4, 8], [3, 6, 6]], "RU": [[4, 4, 8], [3, 6, 6]], "US": [[3, 3, 6], [2, 4, 4]]}
## Paesi dell'ORBITA fuori dalle tre regioni (per i vantaggi dei media)
const BOT_ORBITA_EXTRA := {"US": ["sudafrica", "turkey", "colombia", "philippines"], "RU": ["cuba", "libya", "kazakhstan", "vietnam", "nicaragua", "ethiopia", "afghanistan"], "EU": [], "CN": []}
## Carte neutrali che i bot giocano come evento
const BOT_EVENTO_N := {
	"CN": [55, 56, 62, 64, 72, 73, 77, 78],
	"RU": [55, 56, 59, 76, 77, 78, 79],
	"EU": [55, 62, 64, 72, 77, 78],
	"US": [56, 76, 77, 78, 79],
}
const NOMI_DIFF := ["Principiante", "Intermedio", "Esperto"]

static func paesi_di(reg: String) -> Array:
	var out := []
	for id in PAESI:
		if PAESI[id].reg == reg:
			out.append(id)
	return out

static func orbita_di(p: String) -> Array:
	var out := []
	for id in PAESI:
		if PAESI[id].orb == p:
			out.append(id)
	return out
