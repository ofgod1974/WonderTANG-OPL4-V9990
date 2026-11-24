# Prova sulla cartuccia: HDMI OPL4 + V9990

La variante è sperimentale. Prima di utilizzarne il file `.fs`, leggere
il risultato di compilazione nel documento `hdmi-preview.md`: un file generato
con violazioni di timing non viene distribuito come candidato da provare.

## File e indirizzi

| File | Operazione Gowin Programmer | Start Address |
|---|---|---|
| `wonder_opl4_v9990_hdmi_preview.fs` | `exFlash Erase,Program thru GAO-Bridge` | Inizio flash, zero |
| ROM YRW801 già usata nella v0.2.0, 2.097.152 byte | Solo se assente: `exFlash C Bin Erase,Program thru GAO-Bridge` | `0x0200000` = `0x200000` = 2.097.152 byte |

Per passare dalla v0.2.0 a questa variante si programma **soltanto il file
`.fs`**. La ROM dei campioni rimane dove si trova. Non eseguire un erase completo
della flash. Non servono nuovi file Nextor o BIOS FM per questa integrazione.

`0x0200000` ha sette cifre esadecimali dopo `0x`: è la stessa quantità di
`0x200000` con uno zero iniziale. Non usare `0x20000` né `0x2000000`.
Controllare il valore salvato nella finestra del Programmer; non dedurlo
dal solo modo in cui gli indirizzi sono stampati nel log.

## Procedura

1. Spegnere l'MSX. Inserire o rimuovere la cartuccia sempre a MSX spento.
2. Collegare la Tang al PC per la programmazione, come nelle prove precedenti.
3. Selezionare GW2AR-18 e il cavo USB Debugger A/0 già utilizzato.
4. Abilitare soltanto la riga del bitstream `.fs`; selezionare l'operazione
   `exFlash Erase,Program thru GAO-Bridge` e il nuovo file HDMI.
5. Avviare la programmazione e verificare che termini senza errori.
6. Dopo la programmazione, ripartire da uno spegnimento completo. Collegare
   l'HDMI della Tang alla TV e selezionare quell'ingresso anche per l'audio.
7. Avviare dall'assetto Pico+/MSX già collaudato. Provare un programma V9990
   noto e poi Monkey Island 1 e 2 nelle stesse versioni usate per la v0.2.0.
8. Annotare aggancio video, colori, glitch, presenza dell'audio, distorsione,
   interruzioni e recupero dopo reset. Una prova stereo deve usare un brano
   con canali sinistro e destro distinti.

L'uscita analogica J3/SOUNDIN continua a funzionare come prima e può essere
usata per confronto. L'audio HDMI comprende soltanto il mixer OPL4 interno:
PSG dell'MSX e SCC della Pico+ non vengono raccolti da questa variante.

## Ritorno alla v0.2.0 / Versione 1

Ripetere la stessa operazione `.fs` selezionando `wonder_opl4_v9990_v0.2.0.fs`.
Non cambiare l'indirizzo della ROM YRW801. Non è richiesto un erase completo.

SHA256 del bitstream di ripristino:
`256c658fbe7e0be09aeeb57c3cd7ef7174c82f88c55fc688895a505c40b55734`.

La release di riferimento è [v0.2.0](https://github.com/ofgod1974/WonderTANG-OPL4-V9990/releases/tag/v0.2.0).
