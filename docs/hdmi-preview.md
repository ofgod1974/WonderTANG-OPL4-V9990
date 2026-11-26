> Documento storico della preview1. Per il candidato attuale vedere [preview2](hdmi-preview2.md).
> La preview1 ha mostrato instabilità su Monkey Island; vedere [test hardware](hardware-tests.md).

# OPL4 stereo su HDMI — variante sperimentale

Base: v0.2.0 / Versione 1, commit `62f21e8171e6d0d9f75bd0d557048b7464a84044`.
Questa variante locale non sostituisce la release pubblicata e non è ancora
provata sulla cartuccia.

## Cosa cambia

Il trasmettitore DVI viene sostituito da un codificatore HDMI con pacchetti
audio PCM stereo a 16 bit / 48 kHz, AVI, Audio InfoFrame, SPD e ACR.
Il mixer OPL4 alimenta contemporaneamente HDMI in stereo e l'uscita analogica
preesistente in mono. PSG dell'MSX, SCC della Pico+ e sorgenti analogiche esterne
non sono inclusi nel flusso HDMI.

Le funzioni V9990, i suoi registri e la correzione P6 della v0.2.0 restano uguali.
Restano uguali anche UMA, ROM, RAM, indirizzi e frequenze dei motori audio.

## Video e trasmissione

Si conserva il front end di `board_rev1_tmds.sv`: campionamento RGB, ritardo,
conteggi di sincronismo e finestra attiva. Clock pixel 27 MHz, serializzazione
135 MHz DDR con OSER10, buffer TLVDS_OBUF e vincoli dei pin della v0.2.0.
Il nuovo codificatore aggiunge un ritardo comune ai dati e ai segnali video.

Il raster ereditato da tnCart ha 855 pixel per linea, 720 pixel attivi.
Non viene sostituito dal generatore autonomo di `hdl-util/hdmi`, che per il
modo CTA 480p impiegherebbe 858 pixel. Si dichiara quindi VIC 0 (timing custom),
RGB e rapporto 4:3. La compatibilità con il ricevitore HDMI va provata sulla TV.

Coordinate nel conteggio originale del wrapper:

| Intervallo orizzontale | Contenuto |
|---|---|
| 58–65, sulle righe attive | Preambolo video, 8 pixel |
| 66–67, sulle righe attive | Guard band video |
| 68–787, sulle righe attive | RGB, 720 pixel |
| 792–799 | Preambolo Data Island, 8 pixel |
| 800–801 | Guard band iniziale |
| 802–833 | Pacchetto HDMI, 32 pixel |
| 834–835 | Guard band finale |

I segnali di modo vengono ritardati insieme a DE/HS/VS. C'è un pacchetto per
linea anche durante il blanking verticale, sufficiente per audio a 48 kHz
(quattro campioni stereo per pacchetto), ACR e InfoFrame.

## Audio e attraversamento dei clock

Due richieste ogni 1125 clock pixel generano una cadenza media di 48 kHz
(intervalli alternati di 562/563 clock). Un handshake a toggle porta la
richiesta dal dominio a 27 MHz al mixer a 54 MHz. Il mixer cattura L/R insieme,
mantiene il bus stabile e invia ACK. Due registri sincronizzano ACK prima della
lettura del bus nel dominio pixel. Non viene introdotto un clock audio globale.

I campioni sono prelevati dal mixer esistente senza nuovo filtro di
ricampionamento. Non cambia il generatore OPL4. L'errore medio della frequenza
audio segue quello dell'oscillatore che alimenta il clock pixel.

La coda HDMI contiene 16 campioni stereo in una block RAM interna; quattro
campioni vengono preletti in un unico registro di pacchetto, che resta fermo
durante la trasmissione. Non ci sono nuovi accessi alla SDRAM condivisa.
La scelta sostituisce i buffer in registri del primo prototipo, che superava
la simulazione ma falliva il timing (report conservati in
`reports/rejected-hdmi-attempt1/`).

ACR fisso: N=6144, CTS=27000; `27 MHz * N / (128 * CTS) = 48 kHz`.
Il pacchetto ACR viene richiesto ogni millisecondo. Buffer audio e contatore
IEC 60958 vengono ripristinati dal reset. Il contatore IEC avanza una sola volta
per pacchetto audio completato, anziché restare dipendente dal contatore di
pixel fermo durante il blanking.

Il file SDC eredita le eccezioni tra domini della v0.2.0: il percorso bundled
data non è una normale connessione sincrona coperta dal solo setup slack.
La simulazione verifica coerenza dei campioni e handshake; non modella
metastabilità, ritardi analogici dei pin o caratteristiche della TV.

## Provenienza

Packetizzazione, BCH, InfoFrame, IEC 60958 e codifica TMDS/TERC4 provengono da
`Papipapito/MoonTANG`, commit `b2770265d02cdf30c721a8ace12793e63ec6e776`,
cartella `fpga/hdmi`, a sua volta da [hdl-util/hdmi](https://github.com/hdl-util/hdmi)
di Sameer Puri. Licenza scelta per questi moduli: MIT, testo conservato in
`LICENSES/HDMI-MIT.txt`. Gli header originali sono conservati.

Modifiche locali: packet picker pilotato da enable pixel, ACR fisso,
reset dei buffer, contatore IEC pilotato da fine pacchetto; wrapper HDMI con
timing esterno e handshake stereo. `hdmi.sv`, `serializer.sv` e il generatore
ACR upstream sono conservati come riferimento ma non compilati nella variante.
Il front end video mantiene la licenza BSD-3-Clause di Shinobu Hashimoto.

## Verifiche

La regressione `tests/hdmi_audio_tb.sv` controlla BCH dei cinque blocchi di
ogni pacchetto, checksum degli InfoFrame, N/CTS, ordinamento e integrità stereo,
parità IEC, cadenza dei campioni, codifica TERC4 e decodifica RGB dal TMDS,
preamboli/guard band e recupero dopo un reset durante un pacchetto.
OSER10 e buffer di uscita sono sostituiti da stub nella simulazione: la verifica
fisica richiede Gowin place-and-route e prova sulla cartuccia.

Esecuzione in PowerShell: `./tests/run_hdmi_sim.ps1 -VerilatorRoot <cartella-verilator> -Zig <zig.exe>`.
Build FPGA: dalla cartella progetto, `gw_sh.exe build.tcl` con Gowin 1.9.12.
Il file `.fs` può essere proposto per la prova solo dopo aver controllato
occupazione, timing e risultati della regressione.

Simulazione completata: 2.099 pacchetti, 797 pacchetti audio, 65 ACR,
6 AVI, 6 Audio InfoFrame, 6 SPD; 1.382.400 pixel attivi verificati.
Passati anche contatore di inizio blocco e stato dei canali IEC 60958,
con 2 campioni residui in coda alla fine della prova.
Durata simulata: circa 67 ms, tre frame più una prova di reset e un altro frame.
Questa è una verifica funzionale limitata, non una prova audio su TV.

Place-and-route completato con Gowin 1.9.12, placement 2 / routing 0.
Zero endpoint con slack negativo nei percorsi analizzati; minimo setup **0.004 ns**, minimo hold **0.060 ns**.

| Risorsa | Utilizzo |
|---|---|
| Logic | 19856/20736 |
| Register | 9816/15915 |
| CLS | 10281/10368 |
| BSRAM | 44/46 |

Questi esiti non sostituiscono la prova sulla TV. Report completi in `reports/hdmi-preview1/`.


## Riduzione dell'area del generatore

La versione corrente usa `packet_stream.sv` e `packet_templates.mem`, anziché
il picker e assembler generici. ACR, AVI, Audio InfoFrame e SPD, incluso il
loro BCH, vengono letti da una ROM interna sincronizzata con lettura anticipata
di un pixel. Il payload PCM e il suo BCH vengono generati in serie durante
il Data Island, con gli stessi 16 bit stereo e lo stesso formato IEC 60958.
I quattro campioni del pacchetto sono esplicitamente implementati in registri;
la coda da 16 campioni resta in block RAM.

Il generatore riproducibile `tests/generate_hdmi_packet_rom.py --check` verifica
la ROM. La regressione HDL include checksum, BCH, bit IEC e confronto di ogni
campione, ed è superata anche con questo generatore. Gli hash dei sorgenti e
della ROM simulati sono conservati in `sim-validation.json` nei report validati.
I moduli generici HDMI upstream restano come riferimento, ma il build corrente
compila solo il nuovo stream, la coda e `tmds_channel.sv`.

Il tentativo compatto con assembler generico non rispettava ancora il timing;
è documentato in `reports/rejected-hdmi-compact-p2r0/`. La versione a ROM ha superato la verifica FPGA riportata sopra; il candidato
è disponibile per la prova fisica. Non ci sono ancora risultati sulla cartuccia.
