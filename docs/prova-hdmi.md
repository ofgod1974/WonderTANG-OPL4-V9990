# HDMI preview2 — scaler più leggero, audio stereo invariato

Versione `0.3.0-hdmi-preview2`, compilata il 26 novembre 2026. Test hardware positivi riferiti il 1 dicembre 2026.

## Cosa cambia rispetto alla preview1

Lo scaler orizzontale usa `BLEND=0` (nearest-neighbor): sceglie il pixel più vicino
invece di interpolare i colori. L'immagine può risultare più netta o scalettata.
Non si abbassano risoluzione, colori, FPS, frequenze o qualità audio.
Audio HDMI OPL4 stereo 16 bit / 48 kHz e SOUNDIN mono restano invariati.
UMA, RAM, ROM, P6, funzioni V9990/OPL4 e raster HDMI restano invariati.

È inclusa anche un'ottimizzazione locale della selezione fra i 16 sprite:
la catena di priorità è sostituita da un albero combinatorio bilanciato.
Vince sempre lo stesso sprite; registri di uscita, abilitazioni, reset e latenza
in pixel restano uguali. Il test su tutte le 65.536 maschere di visibilità e
su ogni bit dei dati selezionati passa 8.454.144 casi. Questa modifica locale
non è attribuita all'upstream V9990TANG.


Port mirato da [Papipapito/V9990TANG](https://github.com/Papipapito/V9990TANG/tree/312e2691fe61a64373bebfea5a13d84f5693a021),
commit `312e2691fe61a64373bebfea5a13d84f5693a021`: parametro BLEND,
ramo nearest-neighbor e avanzamento di lettura B4. Non importa PAL, nuove
correzioni al core V9990 o modifiche al bus. Avvisi BSD originali conservati.

## Verifiche completate

Gowin 1.9.12, placement 2 / routing 2: zero violazioni setup/hold nei percorsi
analizzati. Setup minimo **0.143 ns**, hold minimo **0.060 ns**.
Replicazione automatica risorse ad alto fanout: **disattiva**.
Soglia routing fanout: 23; ordine routing clock: 0.

| Risorsa | Preview1 | Preview2 |
|---|---|---|
| Logic | 19856/20736 | 17761/20736 |
| CLS | 10281/10368 | 9874/10368 |
| BSRAM | 44/46 | 44/46 |

Passati 24/24 casi dello scaler: B1–B4, progressivo/interlacciato, tre pattern,
due frame controllati dopo il riscaldamento; equivalenza del ramo BLEND=1 con
il vecchio scaler e controlli sui pixel e sincronismi del ramo BLEND=0.
Passato anche il test HDMI (audio, ACR, InfoFrame, video e reset).
Report in `reports/hdmi-preview2/`. I modelli di RAM e serializzatore usati
nei test non sostituiscono la prova fisica. PAL e sistema MSX completo non simulati.

La preview1 ha mostrato glitch e schermo nero con Monkey Island.
Il proprietario riferisce la preview2 funzionante con Monkey Island 1 e 2,
Go Figure, Life on Earth e Myths and Dragons. Conferma gli stessi test anche
per la v0.2.0 precedente (audio analogico). Sono test positivi iniziali:
durata, build dei giochi e partite complete non sono specificate; altre prove
sono in corso. Il guasto della preview1 resta documentato senza attribuirgli
una causa certa. Vedere [registro dei test](hardware-tests.md).

## Come flashare

1. Spegni l'MSX prima di inserire o rimuovere la cartuccia. Collega la Tang
   via USB al PC per programmarla, con l'MSX spento.
2. In Gowin Programmer seleziona GW2AR-18 e `External Flash Mode`.
3. Usa **`exFlash Erase,Program thru GAO-Bridge`** per il file
   **`wonder_opl4_v9990_hdmi_nearest_preview2.fs`**, configurazione FPGA a indirizzo **0x000000**.
   Non scegliere l'operazione C Bin per il `.fs`. Abilita soltanto questa riga.
4. Programma e attendi `Program flash finished` senza errori.
5. Non riprogrammare YRW801: la ROM già presente resta a **0x200000**.
   Non serve cancellare tutta la flash. Nessun nuovo file Nextor o fmbios.
6. Termina la programmazione, scollega l'USB e avvia nuovamente l'MSX
   con la stessa configurazione Pico+ / WonderTANG usata per Monkey Island.

Prova la stessa intro e lo skip che portavano al nero. Annota se scompaiono
i glitch, se lo skip funziona e se l'audio continua senza fischio.
L'HDMI trasporta soltanto l'OPL4 della WonderTANG, non PSG/SCC esterni.

## Ripristino

Per tornare alla **v0.2.0 / Versione 1 già provata**, programma
`wonder_opl4_v9990_v0.2.0.fs` con la stessa operazione FPGA a indirizzo zero.
YRW801 resta invariata. In questa versione l'audio torna all'uscita analogica.
La preview1 precedente è conservata separatamente nel kit `06_HDMI_OPL4_preview1`.

SHA256 del nuovo firmware: `aab291ac0115f24c906dfe3e6d18663cdb3041f111a5834ac13700d94ee741ca`.
