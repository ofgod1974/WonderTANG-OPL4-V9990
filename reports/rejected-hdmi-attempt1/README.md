# Primo prototipo HDMI — non distribuibile per il flash

Gowin 1.9.12, placement 2 / routing 0. Il circuito entra nella GW2AR-18,
ma non rispetta il timing: 209 endpoint di setup sul clock a 108 MHz e
20 sul clock a 54 MHz. Peggior slack di setup: -2,448 ns.

Occupazione: Logic 20.196/20.736, CLS 10.332/10.368, registri 10.070,
BSRAM 42/46. Non è stato copiato alcun bitstream di questo tentativo nel kit.

La simulazione del protocollo era positiva; il risultato di place-and-route
dimostra perché la sola simulazione funzionale non basta per proporre un `.fs`.

Il prototipo impiegava buffer audio realizzati in registri e multiplexer.
`packet_picker-original.sv.txt` conserva quella versione del picker.
Il tentativo successivo usa `audio_packet_fifo.sv`: coda stereo da 16 campioni
in una block RAM, prelettura seriale di quattro campioni e un solo registro
di pacchetto, bloccato fino a fine trasmissione. Non impiega la SDRAM condivisa.
