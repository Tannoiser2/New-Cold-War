# New Cold War - versione digitale

Adattamento digitale per uso personale di **New Cold War** di Andoni Orive e Igor Plaza (VUCA Simulations),
fatto in Godot 4.7 per la ludoteca: https://tannoiser2.github.io/

Si gioca qui: https://tannoiser2.github.io/New-Cold-War/

## Cosa c'è

- **Regole complete**: nove turni in tre decenni, scambio di carte fra alleati e con la pila degli avanzi, round
  con scelta segreta e ordine di risoluzione (crisi, eventi, punti operazione), controllo dei paesi, colpi di stato,
  stabilità, ORBITA, Prestigio, media e riserve, veti (compreso quello in più del primo decennio e la Presidenza del
  Consiglio di Sicurezza), accesso alle regioni, sottoregioni, obiettivi segreti, controllo del Prestigio (turni 2,
  5, 8) e Punteggio Globale (turni 3, 6, 9) con il vantaggio dei media.
- **Tutte le 135 carte Evento e le 32 carte Obiettivo in italiano sulla grafica originale** (`tools/carte.py`
  ricompone titolo e testo sulle carte del modulo Tabletop Simulator, con le icone ritagliate dalle originali).
  Mappa e pedine sono quelle del modulo.
- **Bot ufficiali** del regolamento (capitolo 6) per il solitario e le partite a due e a tre: carte a caso,
  punti spesi secondo il diagramma di flusso, vittoria con il controllo delle tre regioni, tre livelli di difficoltà.
- **IA per le partite a quattro**: parte dalle priorità dei bot, ma ha obiettivi segreti propri, valuta ogni mossa
  provandola su una copia della partita, sceglie carte, veti e scambi.
- **Tutorial guidato**: una partita con gli Stati Uniti in cui ogni fase e ogni tipo di decisione apre una lezione,
  con il «consiglio del tutor» (mossa suggerita e motivo) a ogni scelta e una lezione all'inizio di ogni turno.
  Il **Manuale** raccoglie regole in breve, lezioni e strategie per ognuna delle quattro potenze e contro i bot.
- **Online** fino a quattro giocatori con stanze a codice e **salvataggi** su Firebase (radice `newcoldwar`).
- Mappa con trascinamento, zoom con rotella o due dita, doppio tocco per la vista intera (anche su iPad).

## Prove

```
godot --headless --path . -s res://tests/sim.gd -- 40 4 caso 1     # partite automatiche: 4 | 3 | 2 | solo, caso | ia
python3 tests/firebase_mock.py 8765 &                              # finto Firebase
FR_DB_URL=http://127.0.0.1:8765/db FR_AUTH_URL=http://127.0.0.1:8765/signup FR_REFRESH_URL=http://127.0.0.1:8765/refresh \
  godot --headless --path . -s res://tests/rete.gd
NCW_PROVA=/tmp/foto godot --path .                                 # schermate di una partita (NCW_COSA=tut: tutorial)
python3 tools/controlla_glifi.py .                                 # ogni carattere usato esiste nei font
```

## Pubblicazione

Il workflow `Pubblica` non parte a ogni modifica: si avvia a mano da Actions oppure con un commit che contiene
`[pubblica]` nel messaggio. Pubblica su GitHub Pages e, se ci sono i segreti `CLOUDFLARE_API_TOKEN` e
`CLOUDFLARE_ACCOUNT_ID`, sulla ludoteca privata.

## Note sulle regole

- I segnalini veto si usano una volta sola in tutta la partita (e uno solo per turno).
- Il materiale di gioco appartiene ai rispettivi autori ed editore: questa versione è per uso personale.
