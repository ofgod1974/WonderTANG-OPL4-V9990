# Coda audio in block RAM, assembler generico — timing non valido

Placement 2 / routing 0, Gowin 1.9.12. Simulazione del protocollo superata.
160 endpoint di setup violati sul clock a 108 MHz, 20 a 54 MHz.
Logic 20.270/20.736, CLS 10.318/10.368, registri 9.698, BSRAM 43/46.
Nessun bitstream di questa prova è stato copiato nel kit.

Il generatore generico dei pacchetti è stato successivamente sostituito
dal generatore seriale `packet_stream.sv`, con template costanti in ROM.
