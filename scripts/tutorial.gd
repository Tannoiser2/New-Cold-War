## Il tutorial: lezioni a pagine che compaiono al momento giusto di una partita guidata,
## il consiglio del tutor per ogni decisione (la mossa che farebbe l'IA, spiegata) e il manuale di strategia.
class_name Tutorial
extends RefCounted

const PA := Dati.PAESI
const BL := Dati.BLOCCO
const AL := Dati.ALLEATO
const CA := Carte.C
const NB := Dati.NOME_BREVE

## Partita del tutorial: Stati Uniti contro tre IA, sempre la stessa distribuzione
const SEME := 1989
const CFG := {"modo": "4", "diff": 0, "scen": 0, "tut": true, "tipi": {"US": "U", "EU": "IA", "CN": "IA", "RU": "IA"}}

# ---------------------------------------------------------------- lezioni
## chiave -> elenco di pagine [titolo, testo]
const LEZIONI := {
	"intro": [
		["Benvenuto nella Nuova Guerra Fredda", """In questa partita guidata comandi gli [b]Stati Uniti[/b] dal 1989 al 2019. Con te nel [b]blocco blu[/b] c'è l'Unione Europea; di fronte hai il [b]blocco rosso[/b], Russia e Cina. Le altre tre potenze le muove l'intelligenza artificiale.

Attenzione però: [b]vince una potenza sola[/b]. L'alleato ti aiuta finché gli conviene, e tu fai lo stesso. Nei primi turni si collabora per tenere a bada il blocco opposto; più ci si avvicina alla fine, più ognuno pensa a sé.

Si vince in due modi:
- [b]subito[/b], realizzando e dichiarando due [b]obiettivi segreti[/b] (fra il turno 2 e il turno 8);
- altrimenti con più [b]Punti Vittoria[/b] (PV) alla fine del turno 9.

La partita dura nove turni, tre per decennio. Il tutorial ti accompagna passo passo: ogni volta che arriva una decisione nuova si apre una lezione, e nel pannello a destra trovi sempre il [b]consiglio del tutor[/b] con il perché."""],
		["La mappa: i paesi", """Ogni cerchio sulla mappa è un [b]paese[/b]. Un paese può essere [b]tuo[/b], [b]non controllato[/b] oppure [b]di un'altra potenza[/b]: quando è controllato ci sta sopra la bandiera di chi lo controlla.

Il numero accanto al cerchio è la [b]stabilità[/b]: quanti punti operazione costa spostare il paese di una posizione (da un avversario a libero, oppure da libero a te). Per strappare un paese a un avversario e farlo tuo servono quindi due passi.

I paesi in [b]ORBITA[/b] di una potenza hanno due numeri: costano di più al blocco avversario. Il Messico per esempio è nell'orbita degli Stati Uniti: a te costa 2, ai rossi 3.

Contano anche i tipi di paese:
- [b]non geostrategico[/b]: vale 1 PV al Punteggio Globale;
- [b]geostrategico[/b]: vale 2 PV;
- [b]potenza regionale[/b] (Brasile, India, Sudafrica...): vale 3 PV ed è protetta da molti eventi.
Un paese nell'orbita del blocco avversario vale 1 PV in più: rubare in casa d'altri rende.

[b]Tocca un paese[/b] per leggerne i dati. Trascina per spostare la mappa, usa la rotella o due dita per ingrandire, doppio tocco per tornare alla vista intera."""],
		["La mappa: regioni e accesso", """I paesi sono raggruppati in sette [b]regioni[/b]: Europa, Medio Oriente, America Centrale, Sud America, Africa, Asia, Sud-est asiatico.

[b]Controlli una regione[/b] quando hai almeno il numero minimo di paesi indicato nel suo riquadro [b]e[/b] più PV di ogni altra potenza presa da sola. Al Punteggio Globale chi controlla una regione prende un [b]premio[/b] diverso per ogni potenza. Per gli Stati Uniti i premi più ricchi sono Europa (8), Africa (6), Sud America e Asia (5).

Dentro le regioni ci sono le [b]sottoregioni[/b] (Caraibi, Maghreb, Golfo Persico...): la prima potenza che ne controlla tutti i paesi a fine turno prende il segnalino con i suoi PV.

Non tutti possono giocare ovunque: serve l'[b]accesso[/b]. Stati Uniti e Russia entrano dappertutto. La Cina parte solo con Asia e Sud-est asiatico, l'Unione Europea solo con Europa e Africa; le altre regioni si aprono con gli eventi (i lucchetti sulla mappa). La Cina in Europa non entra mai.

Il pulsante [b]Regioni[/b] in alto mostra in ogni momento chi controlla che cosa."""],
		["I tre tracciati", """[b]Punti Vittoria.[/b] Tutti partono da 20. È il tracciato che decide la partita al turno 9 e gli spareggi durante il gioco: chi ha più PV risolve prima la sua carta.

[b]Prestigio.[/b] Va da -5 a +5. Gli Stati Uniti partono a +1, l'UE a 0, la Cina a -1, la Russia a -2. Alla fine dei turni 2, 5 e 8 c'è il [b]controllo del Prestigio[/b]: chi sta in positivo incassa (4 PV a +2 e +3, 9 PV a +4, 8 PV e due punti gratis a +5), chi sta in negativo paga lo stesso prezzo. Chi è da solo in testa prende altri 3 PV.

[b]Media.[/b] Un solo segnalino conteso fra i due blocchi, da 5 blu a 5 rosso. Il blocco in vantaggio conta come se avesse una o due caselle in più al controllo del Prestigio, e al Punteggio Globale può togliere paesi agli avversari o avanzare nelle proprie orbite.

Prestigio e media sembrano lontani dalla mappa, ma valgono moltissimi punti: un Prestigio a +4 a tutti e tre i controlli fa 27 PV, quanto il controllo di quattro regioni."""],
		["Le carte", """Ogni carta ha in alto a sinistra il suo [b]valore[/b] in punti operazione (OP) e sul bordo la [b]potenza proprietaria[/b] (oppure Neutral).

Una carta si gioca in due modi:
- per l'[b]evento[/b]: succede quello che c'è scritto;
- per i [b]punti operazione[/b]: spendi il valore sulla mappa e sui tracciati.

Ma non sempre puoi scegliere:
- le [b]tue carte[/b] e quelle [b]neutrali[/b]: scegli tu, evento oppure punti;
- le carte di un'[b]altra potenza[/b]: le giochi per i punti e subito dopo l'evento scatta comunque, eseguito dal proprietario;
- le carte [b]negative[/b] (numero su fondo nero): sempre per i punti, e poi l'evento colpisce il proprietario. Una carta negativa altrui in mano tua è un regalo;
- le carte [b]crisi[/b] (valore 0): vanno giocate per forza e nessuno le può fermare.

Tocca una carta della mano per ingrandirla: a fianco trovi il testo, gli effetti delle icone e i pulsanti per giocarla."""],
		["Come si svolge il turno", """Ogni turno ricevi [b]quattro carte[/b].

1. [b]Scambio[/b]: nei turni 1, 2, 4, 5, 7 e 8 passi una carta all'alleato e ne ricevi una. Nei turni 3, 6 e 9 chi è indietro nei PV può invece pescare dalla pila degli avanzi.
2. [b]Tre round[/b]: in ogni round tutti scelgono in segreto una carta e come giocarla, poi si rivelano insieme. Prima si risolvono gli eventi, poi le carte giocate per i punti.
3. La [b]quarta carta[/b] non si gioca: finisce nella pila degli avanzi.
4. [b]Fine turno[/b]: sottoregioni, obiettivi da dichiarare, e ai turni giusti il controllo del Prestigio (2, 5, 8) o il Punteggio Globale (3, 6, 9).

Ora cominciamo: per prima cosa scegli i tuoi obiettivi segreti."""],
	],
	"ob_scarta": [
		["Gli obiettivi segreti", """Hai pescato [b]tre obiettivi[/b]: ne tieni due e ne scarti uno. Ogni obiettivo chiede di controllare certe regioni (o di raggiungere certe posizioni) e vale dei PV quando lo dichiari. Con [b]due obiettivi dichiarati[/b] fra il turno 2 e il turno 8 vinci subito.

[b]Come scegliere.[/b]
- Guarda dove sei già forte: gli Stati Uniti hanno orbite in America Centrale (Messico, Panama), Sud America (Colombia) e alleati naturali in Asia e Medio Oriente.
- Preferisci due obiettivi che [b]condividono una regione[/b]: ogni punto speso lì lavora per entrambi.
- Diffida degli obiettivi che chiedono le regioni preferite dei rivali (l'Asia per la Cina, l'Europa per l'UE): saranno contese fino alla fine.
- Un obiettivo che vale pochi PV di solito è anche il più facile.

Gli obiettivi restano segreti: non far capire troppo presto dove punti, o gli altri tre ti chiuderanno la strada. Li rivedi quando vuoi con il pulsante [b]Obiettivi[/b]."""],
	],
	"schier": [
		["Lo schieramento iniziale", """Prima del turno 1 ogni potenza mette il suo controllo su alcuni paesi, scegliendo fra due gruppi.

[b]Come scegliere.[/b] Prendi il gruppo che ti porta più vicino al controllo di una regione dei tuoi obiettivi. A parità, preferisci i paesi che valgono di più (geostrategici e potenze regionali) e quelli con stabilità alta, perché sono più difficili da strappare."""],
	],
	"alleati": [
		["Lo scambio fra alleati", """All'inizio di questo turno passi [b]una carta all'Unione Europea[/b] e ne ricevi una da lei, in contemporanea.

[b]Che cosa dare.[/b]
- Una [b]carta dell'UE[/b]: in mano tua varrebbe solo i suoi punti, in mano sua vale l'evento pieno.
- Mai una carta crisi (non si può) e, se ci tieni all'alleanza, non una carta negativa dell'UE: gliela faresti scattare contro.
- Le [b]carte dei rossi[/b] conviene tenerle se sono negative (le giochi tu e fanno male a loro) e darle via se sono forti: l'alleato potrebbe avere un veto libero per fermarle.
- Tieni le tue carte migliori e quelle neutrali che servono ai tuoi obiettivi.

Nei primi turni essere generosi paga: un'UE forte tiene occupata la Russia in Europa. Più avanti, ricorda che vince uno solo."""],
	],
	"regalo": [
		["La carta per il bot alleato", """Quando l'alleato è un bot, lo scambio diventa un regalo: gli passi una carta e lui la giocherà a caso. Dagli la carta che a te serve meno, meglio se sua."""],
	],
	"carta": [
		["Il round: una carta, in segreto", """Ogni round tutti scelgono [b]una carta e come giocarla[/b], poi le carte si rivelano insieme. Non sai che cosa faranno gli altri: è il cuore del gioco.

[b]L'ordine di risoluzione.[/b]
1. Prima gli [b]eventi[/b]: le crisi per prime, poi dal valore più alto al più basso.
2. Poi le carte giocate per i [b]punti operazione[/b], sempre dal valore più alto.
A parità decide chi ha più PV, poi più Prestigio, poi i media.

Questo conta: un evento che ti dà un paese si risolve [b]prima[/b] dei punti con cui un avversario voleva prenderselo. E una carta da 3 giocata per i punti agisce prima di una da 2: chi agisce dopo trova la mappa già cambiata, ma può anche reagire."""],
		["Evento o punti operazione?", """[b]Gioca l'evento[/b] quando:
- ti dà il [b]controllo[/b] di paesi che con i punti costerebbero di più (un paese a stabilità 3 preso con una carta da 1 è un affare);
- apre l'[b]accesso[/b] a una regione, o porta Prestigio e media;
- è una carta [b]unica[/b] e forte: dopo l'uso esce dal gioco, quindi nessuno potrà rigiocarla contro di te.

[b]Gioca i punti[/b] quando:
- ti servono [b]mosse precise[/b] sulla mappa: chiudere una regione, rispondere a un attacco;
- l'evento in questo momento non ha effetto (i paesi sono già tuoi);
- vuoi salire di Prestigio prima di un controllo.

[b]Che cosa lasciare negli avanzi.[/b] Delle quattro carte una non la giochi: di solito la tua carta negativa peggiore o la carta forte di un avversario. Ma attento: ai turni 3, 6 e 9 chi è indietro può ripescarla.

Tocca una carta nella mano per ingrandirla e sceglierne l'uso."""],
	],
	"op": [
		["I punti operazione: il controllo", """Hai dei punti da spendere, uno o più alla volta, finché non finiscono o scegli [b]Termina[/b]. I paesi su cui puoi agire hanno un [b]anello arancione[/b]: toccane uno e a destra compaiono le azioni possibili con il costo fra parentesi.

[b]Controllo.[/b] Muovere un paese di una posizione costa la sua stabilità:
- da [b]libero a tuo[/b]: un passo;
- da [b]avversario a libero[/b]: un passo;
- quindi da avversario a tuo: due passi, cioè un [b]colpo di stato[/b] se li fai con la stessa carta.

[b]Colpo di stato.[/b] Vale solo nei paesi a stabilità 1 o 2 (o in orbita con stabilità 3 se destabilizzati), al massimo tre per turno, e dà subito 1 o 2 PV. È la mossa più redditizia del gioco quando costa poco.

Puoi agire anche sui paesi dell'alleato: stabilizzarli per aiutarlo, oppure togliergli il controllo quando è lui il rivale da fermare."""],
		["I punti operazione: stabilità", """Con [b]1 punto[/b] metti un segnalino stabilità:
- [b]Stabilizza[/b] un paese tuo o dell'alleato: il prossimo attacco avversario costa 1 in più. Usalo sui paesi che reggono il controllo di una regione, soprattutto prima di un Punteggio Globale.
- [b]Destabilizza[/b] un paese libero o avversario: la prossima mossa del tuo blocco lì costa 1 in meno. Serve a preparare un colpo: destabilizzi oggi con un punto avanzato, prendi domani a sconto.

Il segnalino si consuma la prima volta che viene usato. Sulla mappa la lettera S o D dice se il paese è stabilizzato o destabilizzato."""],
		["I punti operazione: tracciati e riserve", """Con una carta giocata per i suoi punti puoi anche:
- [b]Aumentare il Prestigio[/b]: 2 punti per una casella (3 nelle caselle estreme), una volta per carta;
- [b]Spostare i media[/b]: 2 punti per una posizione verso il tuo blocco;
- [b]Riserva media[/b]: 1 punto. Quando ce l'avete entrambi, tu e l'alleato, i due segnalini si scartano e i media si spostano di una posizione: metà prezzo, se vi coordinate;
- [b]Riserva OP[/b]: 1 punto messo da parte, da aggiungere a una carta futura dello stesso decennio. Trasforma una carta da 2 in una da 3, che agisce prima e arriva dove una da 2 non arriva.

[b]Regola pratica.[/b] La mappa dà punti solo ai turni 3, 6 e 9; il Prestigio ai turni 2, 5 e 8. Spendi sulla mappa quello che serve a tenere le tue regioni, e il punto o i due punti che avanzano mettili sul Prestigio o in riserva: un punto sprecato in [b]Termina[/b] è un punto regalato."""],
	],
	"veto": [
		["Il veto", """Sta per risolversi un evento e tu hai il diritto di [b]veto[/b], come al Consiglio di Sicurezza.

Ogni potenza ha tre segnalini veto, da 1, 2 e 3: bloccano l'evento di una carta di quel valore o inferiore e costano [b]altrettanti PV[/b]. Se ne può usare uno solo per turno, e ognuno una volta sola in tutta la partita. Stati Uniti e Russia hanno un veto in più, valido solo nel primo decennio: ferma carte fino a 3, costa quanto il valore della carta e 1 PV in meno contro gli eventi di Cina e UE (una loro carta da 1 si ferma gratis).

Il veto ferma l'[b]evento[/b], non i punti: se la carta era giocata per i punti, quelli si spendono lo stesso. Non si possono fermare le crisi, le carte da 4 e quelle con la scritta apposita.

[b]Quando usarlo.[/b]
- Per un evento che consegna a un rivale una regione o un paese chiave dei tuoi obiettivi.
- Per un evento che dà Prestigio o media agli avversari subito prima di un controllo.
- Per salvarti da una [b]tua carta negativa[/b] giocata da un altro.
Non usarlo per eventi piccoli: tre veti in nove turni sono pochi, e i PV che costano sono veri. Il veto in più del primo decennio invece va speso entro il turno 3, altrimenti è perso."""],
	],
	"paese": [
		["Scegliere i paesi di un evento", """L'evento ti chiede di scegliere uno o più paesi fra quelli con l'[b]anello arancione[/b]. Toccane uno sulla mappa, oppure usa l'elenco a destra.

[b]Come scegliere.[/b] A parità di effetto prendi il paese che vale più PV, quello che ti avvicina al numero minimo per controllare una regione, o quello che toglie il controllo di una regione a un rivale. Se l'evento destabilizza, colpisci i paesi su cui pensi di giocare punti nei prossimi round."""],
	],
	"ev_scelta": [
		["Una scelta dell'evento", """Alcuni eventi lasciano una scelta: una regione, un avversario, punti oppure Prestigio. Leggi bene le opzioni nel pannello a destra.

[b]Regola pratica.[/b] Fra PV subito e Prestigio, il Prestigio conviene se manca poco a un controllo (turni 2, 5, 8) e la casella in più ti fa cambiare fascia; altrimenti i PV sono sicuri."""],
	],
	"potenza": [
		["Scegliere una potenza", """L'evento colpisce o premia una potenza a tua scelta. Colpisci chi è [b]in testa nei PV[/b] o chi minaccia di più i tuoi obiettivi; nel dubbio, un avversario del blocco opposto. Ma verso la fine della partita anche l'alleato è un rivale."""],
	],
	"media_bonus": [
		["Il vantaggio dei media", """Il segnalino dei media è dalla parte del tuo blocco, quindi prima del Punteggio Globale hai diritto a un [b]vantaggio[/b]: togliere il controllo di un avversario su un paese debole oppure avanzare di una posizione in un paese della tua orbita. Più i media sono a tuo favore, più pesanti sono i paesi che puoi toccare.

[b]Come scegliere.[/b] Guarda il pulsante Regioni: cerca il paese che fa [b]perdere a un rivale il controllo di una regione[/b] (gli togli il premio) o che la fa prendere a te. Subito dopo si contano i punti, e nessuno può più rimediare."""],
	],
	"scambio": [
		["Lo scambio con gli avanzi", """Nei turni 3, 6 e 9 non c'è scambio fra alleati: chi è [b]indietro nei PV[/b] può invece cambiare una o due carte con quelle della [b]pila degli avanzi[/b], cioè le carte che nei turni scorsi nessuno ha giocato.

È il meccanismo che tiene in gioco chi insegue. Cerca negli avanzi le tue carte forti rimaste fuori o le carte negative degli avversari, e in cambio lascia le tue carte negative."""],
	],
	"scambio_dai": [
		["Che cosa lasciare negli avanzi", """Hai preso una carta: ora ne scarti una in cambio. Lascia la tua carta negativa peggiore o una carta debole. Ricorda che al prossimo scambio un altro giocatore potrà pescarla."""],
	],
	"dichiara": [
		["Dichiarare un obiettivo", """Hai realizzato un obiettivo! A fine turno puoi [b]dichiararlo[/b]: incassi i suoi PV e lo riveli. Se ne puoi dichiarare uno solo per turno.

[b]Dichiarare o aspettare?[/b]
- Con il [b]secondo[/b] obiettivo dichiarato (turni 2-8) vinci subito: dichiara sempre.
- Con il primo: i PV sono sicuri e nessuno potrà più toglierti le condizioni, ma da quel momento tutti sanno che sei a un passo dalla vittoria e dove punti. Di solito conviene dichiarare subito, perché le regioni si perdono in fretta."""],
	],
	"paga": [
		["Prestigio a -5", """Il tuo Prestigio è crollato a -5: oltre ai PV persi devi [b]togliere il tuo controllo[/b] da paesi per 2 punti. Rinuncia ai paesi che non reggono il controllo di una regione."""],
	],
	"t2": [
		["Turno 2: arriva il controllo del Prestigio", """Alla fine di questo turno c'è il primo [b]controllo del Prestigio[/b]. Ogni potenza guarda la sua casella:

- +1: una riserva OP gratis;
- +2: 4 PV;
- +3: 4 PV e una riserva media;
- +4: 9 PV;
- +5: 8 PV e 2 punti operazione da giocare subito;
- in negativo le stesse cifre diventano [b]penalità[/b].
Chi è [b]da solo in testa[/b] prende altri 3 PV. Il blocco in vantaggio nei media conta una casella in più (due con i media a 4 o 5).

[b]Che cosa fare.[/b] Sei a +1: con 2 punti sali a +2 e incassi 4 PV, più i 3 del primato se nessuno ti raggiunge. È il miglior investimento di questo turno. Tieni d'occhio anche i media: se i rossi vanno in vantaggio, la Russia e la Cina risalgono di una casella proprio al momento del conto.

Da questo turno si possono anche [b]dichiarare gli obiettivi[/b]."""],
	],
	"t3": [
		["Turno 3: il primo Punteggio Globale", """Alla fine di questo turno si chiude il primo decennio con il [b]Punteggio Globale[/b]:

1. il blocco in vantaggio nei media usa il suo [b]vantaggio[/b] sulla mappa;
2. ogni potenza prende i PV dei [b]paesi che controlla[/b] (1, 2 o 3 secondo il tipo, +1 nelle orbite avversarie);
3. chi [b]controlla una regione[/b] prende il suo premio.

[b]Che cosa fare.[/b] Apri [b]Regioni[/b] e conta: dove ti manca un paese per il controllo, prendilo; dove un rivale controlla per un solo paese o un solo PV, toglieglielo. Stabilizza i paesi che reggono le tue regioni. Le mosse dell'ultimo round sono le più preziose perché nessuno può rispondere: tieni per ultima la carta con più punti.

Ricorda inoltre che a fine decennio si perdono le [b]riserve OP[/b] non usate e il [b]veto in più[/b] di Stati Uniti e Russia: spendili adesso.

In questo turno non c'è scambio fra alleati: chi è indietro nei PV pesca dagli avanzi."""],
	],
	"t4": [
		["Turno 4: il secondo decennio", """Comincia il [b]secondo decennio[/b] (1999-2009). Entra in gioco un mazzo nuovo: l'11 settembre, le guerre in Afghanistan e Iraq, l'ascesa di Putin, la Cina nel WTO.

[b]Che cosa cambia.[/b]
- Le carte sono più forti e ci sono più crisi: tieni un veto pronto.
- Al turno 5 la Cina ottiene l'accesso all'Africa e l'UE al Sud America, anche senza eventi: aspettati concorrenza.
- I modificatori di PV delle regioni sono stati azzerati.

[b]Fai il punto.[/b] Guarda i PV: chi è in testa? Da qui in poi conviene colpire il primo, anche se è il tuo alleato, e non regalare più carte forti nello scambio. Controlla i tuoi obiettivi: se uno è irraggiungibile, concentra tutto sull'altro e sui PV."""],
	],
	"t5": [
		["Turno 5: secondo controllo del Prestigio", """A fine turno c'è di nuovo il [b]controllo del Prestigio[/b]. Chi è rimasto in negativo paga ancora: se un rivale è a -2 o peggio, non aiutarlo a risalire; se ci sei tu, due punti spesi per tornare a zero ne valgono quattro.

È anche il turno in cui si aprono da sole l'Africa per la Cina e il Sud America per l'UE."""],
	],
	"t6": [
		["Turno 6: secondo Punteggio Globale", """Si chiude il secondo decennio. Vale tutto quello che hai visto al turno 3: conta le regioni, chiudi quelle che ti mancano di poco, rompi quelle dei rivali, stabilizza i paesi chiave e spendi le riserve OP prima che scadano.

Chi insegue nei PV può pescare dagli avanzi: se sei in testa, pensa a che cosa hai lasciato lì dentro."""],
	],
	"t7": [
		["Turno 7: l'ultimo decennio", """Terzo decennio (2009-2019): Primavera araba, Crimea, Brexit, Trump, Xi Jinping. Le carte ripetibili non tornano più nel mazzo.

[b]Ormai ognuno gioca per sé.[/b] La vittoria per obiettivi è possibile solo fino al turno 8: se qualcuno ha già dichiarato un obiettivo, capire qual è il secondo e impedirglielo viene prima di tutto, anche prima dei tuoi punti. Se sei tu a essere vicino, prepara il colpo per il turno 7 o 8 tenendo le carte con più punti per l'ultimo round."""],
	],
	"t8": [
		["Turno 8: ultima occasione per gli obiettivi", """È l'ultimo turno in cui si vince [b]per obiettivi[/b], e a fine turno c'è l'ultimo [b]controllo del Prestigio[/b]. Dal turno 9 contano solo i PV.

Fai i conti: Prestigio di tutti, obiettivi dichiarati, distacchi nei PV. Poi decidi se giocare per chiudere il tuo secondo obiettivo o per fermare quello di un altro."""],
	],
	"t9": [
		["Turno 9: il conto finale", """Ultimo turno. Alla fine c'è l'ultimo [b]Punteggio Globale[/b] e vince chi ha più PV.

Non c'è più niente da risparmiare: usa i veti rimasti (i PV che costano valgono meno dell'evento che fermano), spendi ogni punto, e tieni la carta più alta per l'ultimo round, quando nessuno può più rispondere. Guarda [b]Regioni[/b] prima di ogni mossa: un solo paese può valere il premio di una regione intera."""],
	],
	"dopo_prestigio": [
		["Che cosa è successo al controllo del Prestigio", """Il controllo del Prestigio è stato risolto: apri il [b]Diario[/b] per leggere riga per riga chi ha preso e chi ha pagato.

Nota come pochi punti spesi sul tracciato si siano trasformati in PV, e come il segnalino dei media abbia spostato di una casella il blocco in vantaggio. Il prossimo controllo è fra tre turni: il Prestigio non si azzera, quindi quello che hai costruito continua a rendere."""],
	],
	"dopo_globale": [
		["Che cosa è successo al Punteggio Globale", """Il Punteggio Globale è stato risolto: nel [b]Diario[/b] trovi, regione per regione, i punti dei paesi e i premi di controllo.

Guarda soprattutto [b]chi ha preso i premi di regione[/b]: sono quelle le posizioni da attaccare nel prossimo decennio, e quelle da difendere se sono tue. I paesi restano dove sono: il prossimo Punteggio Globale parte dalla mappa di adesso."""],
	],
	"fine": [
		["Fine del tutorial", """La partita è finita. Hai visto tutte le fasi del gioco: obiettivi, scambi, round, eventi, punti operazione, veto, Prestigio, media e Punteggio Globale.

Ora prova una partita vera dal menu: in solitario contro i [b]bot ufficiali[/b] del regolamento, a quattro contro l'IA, oppure online con gli amici. Nel [b]Manuale[/b] trovi le regole e i consigli di strategia per ognuna delle quattro potenze."""],
	],
}

# ---------------------------------------------------------------- manuale di strategia
const STRATEGIE := [
	["Strategia: i principi", """[b]1. Conta i punti prima di spenderli.[/b] I PV arrivano da quattro fonti: Prestigio (turni 2, 5, 8), Punteggio Globale (turni 3, 6, 9), eventi e colpi di stato, obiettivi. La mappa rende solo tre volte in tutta la partita: un paese preso al turno 1 e perso al turno 3 non ha reso niente.

[b]2. Le regioni si vincono di misura.[/b] Per il controllo servono il numero minimo di paesi e più PV di ogni rivale preso da solo. Basta togliere un paese, o pareggiare i PV, per far perdere il premio. Prima di ogni Punteggio Globale apri Regioni e cerca queste mosse da un solo passo, per te e contro gli altri.

[b]3. L'ultimo round vale doppio.[/b] Chi agisce per ultimo non subisce risposte. Tieni per il terzo round dei turni 3, 6 e 9 la carta con più punti; e ricorda che una carta più alta si risolve prima, quindi a volte conviene quella più bassa per muovere dopo.

[b]4. Il Prestigio è l'investimento migliore.[/b] Due punti per una casella che rende 4 PV a ogni controllo, più 3 PV al primo in classifica. Chi parte in negativo (Russia, Cina) deve risalire subito almeno a zero; chi parte in positivo deve difendere il primato.

[b]5. I media si vincono in due.[/b] Una riserva media a testa costa 1 punto e sposta il segnalino: metà del prezzo normale. Accordati con l'alleato nei primi turni, quando gli interessi coincidono.

[b]6. Le carte degli altri.[/b] Una carta avversaria in mano tua scatterà comunque: giocala quando l'evento fa meno danni (i paesi sono già suoi, la regione è chiusa) oppure lasciala negli avanzi. Le carte negative altrui invece giocale sempre: punti per te e danno per loro.

[b]7. Il veto è una minaccia.[/b] Finché ce l'hai, gli avversari esitano a giocare i loro eventi migliori. Usalo per gli eventi che spostano una regione o un obiettivo, non per un PV.

[b]8. Nascondi gli obiettivi, leggi quelli degli altri.[/b] Chi spende punti in una regione dove il premio per lui è basso sta inseguendo un obiettivo. Quando un giocatore dichiara il primo, fermare il secondo è affare di tutti e tre gli altri.

[b]9. L'alleato è un rivale a scadenza.[/b] Primo decennio: collaborate. Secondo: collaborate contro chi è in testa. Terzo: ognuno per sé."""],
	["Strategia: Stati Uniti", """[b]Punti di forza.[/b] Accesso a tutte le regioni fin dall'inizio, Prestigio di partenza a +1 (il più alto), un veto in più nel primo decennio, orbite in America Centrale e Sud America (Messico, Panama, Colombia) e tante carte che danno il controllo diretto di paesi (Egitto, Perù, Indonesia, Iraq).

[b]Punti deboli.[/b] Le carte peggiori del gioco sono tue: l'11 settembre toglie 3 Prestigio in un colpo, Al-Qaeda svuota il Medio Oriente, il conflitto israelo-palestinese blocca Israele. E sei il bersaglio naturale di tutti perché parti in testa.

[b]Premi di regione.[/b] Europa 8, Africa 6, Sud America e Asia 5, Sud-est asiatico 4, Medio Oriente 3, America Centrale 2. L'Europa però è casa dell'UE e terreno della Russia: è cara. Africa e Sud America sono più aperte.

[b]Piano di gioco.[/b]
- Primo decennio: difendi il primato nel Prestigio e sali a +2 prima del turno 2. Usa gli eventi di controllo (valgono più dei loro punti) e spendi il veto in più entro il turno 3.
- Secondo decennio: metti da parte Prestigio prima che arrivi l'11 settembre; gioca le guerre in Afghanistan e Iraq solo dopo. Non lasciare che Al-Qaeda ti trovi con tutto il Medio Oriente in mano.
- Terzo decennio: Obama (4 punti, non si può fermare) e Trump portano PV e media; chiudi le regioni con le carte alte negli ultimi round."""],
	["Strategia: Unione Europea", """[b]Punti di forza.[/b] L'Europa orientale è tua orbita (Polonia, Repubblica Ceca, Slovacchia, Ungheria costano 4 ai rossi) e hai accesso all'Africa. I tuoi premi lontani sono i più alti del gioco: Asia 9, Medio Oriente 8, Sud-est asiatico 7.

[b]Punti deboli.[/b] Parti chiusa in due regioni: per entrare altrove servono gli eventi (Vertice iberoamericano, visita del Papa a Cuba, Delocalizzazione industriale, Arabia Saudita partner privilegiato) o la Missione diplomatica. Il premio dell'Europa per te è solo 4. Molte carte negative nel secondo e terzo decennio (crisi finanziaria, terrorismo, Brexit).

[b]Piano di gioco.[/b]
- Primo decennio: chiudi l'Europa con le carte tue (Riunificazione tedesca, Guerre balcaniche) e sali nel Prestigio con Maastricht e le Olimpiadi di Barcellona. Prendi l'Africa del nord, dove sei quasi sola.
- Apri una regione ricca appena puoi: ogni turno di ritardo è un Punteggio Globale in meno. Con l'accesso al Medio Oriente o all'Asia bastano pochi paesi per incassare premi enormi.
- Tieni un veto per le rivoluzioni e per Brexit, e ricorda che la Russia può destabilizzare la tua orbita: stabilizza i paesi che reggono l'Europa prima dei turni 3, 6 e 9."""],
	["Strategia: Cina", """[b]Punti di forza.[/b] L'Asia e il Sud-est asiatico sono vicini e pieni di paesi; molte carte danno PV diretti (WTO, seconda economia mondiale, Nuova via della seta) e controlli a pacchetto (Filo di perle, Investimenti in Africa). I premi fuori casa sono altissimi: Medio Oriente 8, America Centrale e Sud America 7.

[b]Punti deboli.[/b] Parti con Prestigio -1 e la crisi di Tienanmen in arrivo (-2 Prestigio). Hai accesso solo a due regioni e in Europa non entri mai. Nel tuo cortile i premi sono bassi (Asia 4, Sud-est asiatico 2) e Giappone, Corea del Sud e Taiwan sono contesi dagli Stati Uniti.

[b]Piano di gioco.[/b]
- Primo decennio: prima di tutto il Prestigio. Restare in negativo al turno 2 costa PV a ogni controllo. Poi consolida il Sud-est asiatico, dove i paesi costano poco.
- Secondo decennio: è il tuo momento. Le carte aprono Africa e America Centrale e ti consegnano paesi interi; l'Africa si apre comunque al turno 5. Punta alle sottoregioni africane.
- Terzo decennio: Xi Jinping (4 punti, non si può fermare) e gli investimenti in Sud America aprono l'ultima regione ricca. Con la Russia dividetevi le zone: lei in Europa e Medio Oriente, tu in Asia, Africa e Americhe."""],
	["Strategia: Russia", """[b]Punti di forza.[/b] Accesso a tutte le regioni, un veto in più nel primo decennio, orbite a Cuba, Nicaragua e Venezuela, e carte che prendono e stabilizzano paesi in un colpo (Hezbollah, Mugabe, Chávez, Assad). Putin vale 4 punti e non si può fermare.

[b]Punti deboli.[/b] Parti ultima nel Prestigio, a -2, e la dissoluzione del Patto di Varsavia ti toglie ancora Prestigio, media e PV. L'Europa orientale è orbita dell'UE: ti costa 4 a paese. Le rivoluzioni colorate e le sanzioni ti colpiscono nel secondo e terzo decennio.

[b]Premi di regione.[/b] Europa e Asia 6, America Centrale, Africa e Sud-est asiatico 5, Sud America 4, Medio Oriente 3.

[b]Piano di gioco.[/b]
- Primo decennio: sopravvivi. Ogni punto libero va sul Prestigio finché non sei almeno a zero; la CSI e la guerra cecena ti danno Bielorussia, Kazakistan e Caucaso senza spendere punti. Usa il veto in più del primo decennio: contro le carte di Cina e UE costa 1 PV in meno, ma quelle da fermare davvero sono le americane.
- Secondo decennio: Putin, Gazprom (PV per ogni repubblica ex sovietica che controlli) e i governi populisti in America Latina. Prendi i Caraibi e le Ande dove le tue orbite costano poco.
- Terzo decennio: Crimea e Siria. Destabilizza l'orbita europea prima dei Punteggi Globali per togliere all'UE il controllo dell'Europa: a te basta che non lo prenda nessuno."""],
	["Strategia: contro i bot", """Nelle partite in solitario, a due e a tre giocatori le potenze senza giocatore sono guidate dai [b]bot ufficiali[/b] del regolamento.

[b]Come giocano.[/b] Un bot gioca le sue carte a caso: le proprie e le neutrali come evento se l'evento ha effetto, altrimenti per i punti. I punti li spende seguendo il suo diagramma di flusso, sempre nelle sue [b]tre regioni[/b]: Cina in Asia, Sud-est asiatico e Africa; UE in Europa, Africa e Sud America; Russia in Sud America, Medio Oriente ed Europa; Stati Uniti in Medio Oriente, America Centrale e Asia.

[b]Come vincono.[/b] Un bot vince subito se alla fine di un turno (dall'1 all'8) controlla tutte e tre le sue regioni. Non ha obiettivi segreti.

[b]Come batterli.[/b]
- Non serve fermarli ovunque: basta [b]una regione su tre[/b]. Scegli quella dove il bot è più debole e tienila tu, o tienila contesa.
- I bot sono prevedibili: guardano l'ordine di priorità dei paesi. Stabilizza i paesi in cima alla loro lista e spenderanno punti a vuoto.
- Non sprecano mai punti e non si distraggono: se li lasci fare, chiudono. Controlla il pulsante Regioni a ogni turno.
- In solitario, a difficoltà più alta devi dichiarare più obiettivi per vincere e i bot prendono premi di regione più ricchi: gioca per i PV fin dall'inizio.
- Nello scambio dai al bot alleato le carte che a te non servono: le giocherà comunque a caso."""],
]

# ---------------------------------------------------------------- consiglio del tutor
var mo: Motore
var ia: IA

func _init(m: Motore, i: IA) -> void:
	mo = m
	ia = i

func _carta_di(c: int, p: String) -> String:
	var d: Dictionary = CA[c]
	if d.p == "N":
		return "neutrale"
	if d.p == p:
		return "tua"
	return "dell'alleato" if d.p == AL[p] else "di un avversario (%s)" % NB[d.p]

func _utile(s: Dictionary, p: String, id: String) -> String:
	var reg: String = PA[id].reg
	var parti := []
	var pv := mo.pv_paese(s, id, p)
	parti.append("vale %d PV al Punteggio Globale" % pv)
	if ia.regioni_utili(s, p).has(reg):
		parti.append("sta in una regione dei tuoi obiettivi (%s)" % Dati.REGIONI[reg].n)
	var c := mo.conta_reg(s, reg)
	var manca: int = int(Dati.REGIONI[reg].min) - int(c[p][0])
	if manca == 1:
		parti.append("è l'ultimo paese che ti manca per il minimo in %s" % Dati.REGIONI[reg].n)
	return ", ".join(parti)

## Spiegazione della mossa consigliata (indice i fra le opzioni della decisione in corso)
func perche(s: Dictionary, i: int) -> String:
	var testo := _perche(s, i)
	var conti := _conti(s, i)
	return testo + ("\n" + conti if conti != "" else "")

## I conti del tutor: quanto vale la mossa scelta rispetto alla migliore alternativa,
## in punti di vantaggio stimati a fine partita (l'IA prova ogni giocata su una copia della partita).
func _conti(s: Dictionary, i: int) -> String:
	var a: Dictionary = s.att
	if not (a.tipo in ["carta", "paese", "ev_scelta", "potenza", "media_bonus"]):
		return ""
	var val: Array = ia.ultimi
	if val.size() != a.opz.size() or val.size() < 2:
		return ""
	var secondo := -1
	for k in val.size():
		if k == i:
			continue
		if a.tipo == "carta" and int(a.opz[k].c) == int(a.opz[i].c) and a.opz[k].m == a.opz[i].m:
			continue  # la stessa giocata, con o senza riserva
		if secondo < 0 or float(val[k]) > float(val[secondo]):
			secondo = k
	if secondo < 0:
		return ""
	var diff := float(val[i]) - float(val[secondo])
	if diff < 0.3:
		return "[i]I conti del tutor: «%s» vale quasi lo stesso. Qui puoi scegliere secondo i tuoi piani.[/i]" % str(a.opz[secondo].t)
	return "[i]I conti del tutor: circa %.1f punti in più rispetto alla migliore alternativa, «%s».[/i]" % [diff, str(a.opz[secondo].t)]

func _perche(s: Dictionary, i: int) -> String:
	var a: Dictionary = s.att
	var p: String = a.p
	var o: Dictionary = a.opz[i]
	var t: int = int(s.turno)
	match a.tipo:
		"ob_scarta":
			return "Il tutor scarterebbe questo obiettivo: dalla posizione di partenza è quello che richiede più lavoro, contando i paesi che ti mancano e quanto sono contesi. Tieni gli altri due e ricordali: guideranno tutte le tue scelte."
		"schier":
			return "Questo gruppo di paesi ti avvicina di più alle regioni dei tuoi obiettivi e vale più PV al primo Punteggio Globale."
		"alleati", "regalo":
			var c: int = int(o.c)
			var d: Dictionary = CA[c]
			if d.p == AL[p] and d.k != "neg":
				return "«%s» è una carta dell'alleato: in mano tua varrebbe solo i suoi punti, in mano sua vale l'evento. È il regalo che ti costa meno." % d.it
			return "Fra le tue carte «%s» è quella che ti serve meno in questo turno: le altre danno più punti o eventi migliori per te." % d.it
		"carta":
			var c: int = int(o.c)
			var d: Dictionary = CA[c]
			var testo := "«%s» è una carta %s da %d. " % [d.it, _carta_di(c, p), int(d.op)]
			if d.k == "crisi":
				return testo + "È una crisi: va giocata per forza e nessuno la può fermare. Meglio toglierla di mezzo ora, quando hai ancora tempo per rimediare al danno con le altre carte."
			if o.m == "ev":
				testo += "Il tutor la giocherebbe come [b]evento[/b]: quello che dà vale più dei suoi punti operazione, e gli eventi si risolvono prima delle carte giocate per i punti."
				if d.u:
					testo += " È un evento unico: una volta usato esce dal gioco."
			else:
				if d.k == "neg" and d.p == p:
					testo += "È una tua carta negativa: si gioca solo per i punti e poi l'evento ti colpisce. Il tutor la giocherebbe adesso perché in questo momento il danno è contenuto e i punti servono."
				elif d.k == "neg":
					testo += "È una carta negativa di %s: tu spendi i punti e poi l'evento colpisce lui. Un affare." % NB[d.p]
				elif d.p != "N" and d.p != p:
					testo += "Puoi giocarla solo per i punti, e subito dopo l'evento scatta a favore di %s. Il tutor la giocherebbe ora perché in questo momento quell'evento fa meno danni (o perché hai un veto pronto)." % NB[d.p]
				else:
					testo += "Il tutor la giocherebbe per i [b]punti operazione[/b]: adesso ti servono mosse precise sulla mappa o sui tracciati più dell'evento."
			if o.get("r", false):
				testo += " In più aggiunge il punto che avevi messo in riserva OP."
			if t in [3, 6, 9] and int(s.round) < 3:
				testo += " Ricorda: a fine turno c'è il Punteggio Globale, tieni una carta alta per l'ultimo round."
			return testo
		"veto":
			if str(o.v) == "":
				return "Il tutor [b]non porrebbe il veto[/b]: questo evento non sposta abbastanza da valere un segnalino e i PV che costa. I veti sono pochi: tienili per gli eventi che decidono una regione o un obiettivo."
			return "Il tutor [b]porrebbe il veto[/b]: questo evento ti costerebbe più dei %d PV del veto (paesi chiave, Prestigio o media proprio quando contano)." % int(o.get("costo", 0)) if int(o.get("costo", 0)) > 0 else "Il tutor [b]porrebbe il veto[/b]: qui non costa PV e l'evento ti danneggia."
		"op":
			var az: String = o.a
			var nome: String = PA[o.paese].n if o.has("paese") else ""
			match az:
				"ctrl":
					return "Prendere il controllo di [b]%s[/b] costa %d: %s." % [nome, int(o.costo), _utile(s, p, o.paese)]
				"golpe":
					return "Un [b]colpo di stato[/b] in %s: hai già tolto il controllo avversario con questa carta, ora lo prendi tu e incassi subito PV. In più %s." % [nome, _utile(s, p, o.paese)]
				"via":
					return "Togliere a %s il controllo di [b]%s[/b] (costo %d) gli fa perdere PV e forse il controllo della regione; se ti restano punti, con il secondo passo diventa un colpo di stato." % [NB[o.di], nome, int(o.costo)]
				"stab":
					return "Un punto per [b]stabilizzare %s[/b]: il prossimo attacco avversario costerà 1 in più. Vale la pena sui paesi che reggono una regione." % nome
				"destab":
					return "Un punto per [b]destabilizzare %s[/b]: la prossima mossa del tuo blocco lì costerà 1 in meno. È la preparazione di un colpo." % nome
				"togli":
					return "Un punto per togliere il segnalino stabilità da %s: annulla la preparazione dell'avversario (o la sua difesa)." % nome
				"prest":
					var prossimo := 2 if t <= 2 else (5 if t <= 5 else 8)
					return "[b]Prestigio[/b]: %d punti per una casella. Il prossimo controllo è a fine turno %d: ogni casella in più sono PV a ogni controllo, e chi è solo in testa ne prende altri 3." % [int(o.costo), prossimo]
				"media":
					return "[b]Media[/b]: 2 punti per spostare il segnalino verso il blocco blu. Il blocco in vantaggio guadagna una casella al controllo del Prestigio e un vantaggio al Punteggio Globale."
				"mris":
					return "[b]Riserva media[/b] per 1 punto: quando ce l'avrà anche l'alleato, i media si spostano di una posizione a metà prezzo. Ottimo uso di un punto avanzato."
				"opris":
					return "[b]Riserva OP[/b]: il punto che avanza non va sprecato, lo aggiungerai a una carta futura di questo decennio per farla agire prima e arrivare più lontano."
				"fine":
					return "Con i punti rimasti non c'è una mossa utile: il tutor si fermerebbe qui."
			return ""
		"paese":
			return "Fra i paesi possibili [b]%s[/b] è quello che rende di più: %s." % [PA[o.paese].n, _utile(s, p, o.paese)] if o.has("paese") else "Il tutor sceglierebbe questa opzione."
		"media_bonus":
			if o.a == "no":
				return "Nessuno dei paesi disponibili vale la mossa."
			return "Subito dopo si contano i punti: questa mossa cambia il conto di una regione senza che nessuno possa rispondere."
		"scambio":
			if o.a == "basta":
				return "Negli avanzi non c'è niente di meglio di quello che hai in mano: il tutor non scambierebbe."
			return "«%s» negli avanzi vale più della tua carta peggiore: il tutor la prenderebbe." % CA[int(o.c)].it
		"scambio_dai":
			return "«%s» è la carta che ti serve meno: lasciala negli avanzi." % CA[int(o.c)].it
		"dichiara":
			return "Dichiarare subito mette al sicuro i PV dell'obiettivo: le regioni si perdono in fretta." if int(o.ob) > 0 else "Il tutor aspetterebbe."
		"potenza":
			return "Il tutor sceglierebbe questa potenza: è quella che in questo momento minaccia di più la tua posizione."
		"ev_scelta":
			return "Fra le scelte dell'evento, questa è quella che il tutor valuta meglio per la tua posizione attuale."
		"paga":
			return "Fra i paesi a cui rinunciare, questo è quello che pesa meno sulle tue regioni."
	return ""
