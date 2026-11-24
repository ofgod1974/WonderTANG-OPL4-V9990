"""Fixed 27 MHz, stereo 48 kHz packet templates, including HDMI BCH.

Formats/polynomial from hdl-util/hdmi (Sameer Puri, MIT, via MoonTANG).
Audio sample payloads and their ECC remain dynamic in packet_stream.sv.
"""
from pathlib import Path
import argparse

def ecc(word,bits):
    crc=0
    for j in range(bits):
        crc=(crc>>1)^(0x83 if (crc^(word>>j))&1 else 0)
    return crc

def encode(header,body):
    h=header|(ecc(header,24)<<24)
    bodies=[v|(ecc(v,56)<<56) for v in body]
    return [(h>>c)&1 | sum(((v>>(2*c))&1)<<(j+1) | ((v>>(2*c+1))&1)<<(j+5)
                           for j,v in enumerate(bodies)) for c in range(32)]

def infoframe(kind,version,length,payload):
    h=kind|(version<<8)|(length<<16)
    pb=[0,*payload]
    pb += [0]*(28-len(pb))
    pb[0]=(-sum([kind,version,length,*pb[1:length+1]]))&255
    subs=[int.from_bytes(bytes(pb[j*7:j*7+7]),'little') for j in range(4)]
    return encode(h,subs)

def generate():
    packets=[[0]*32 for _ in range(8)]
    packets[1]=encode(1,[0x00180078690000]*4) # N=6144, CTS=27000.
    packets[3]=infoframe(0x84,1,10,[1]+[0]*9) # Stereo, coding/rate/size refer to stream.
    packets[4]=infoframe(0x82,2,13,[0,0x18,0,0,0]+[0]*8) # RGB, 4:3, VIC 0.
    # Match the original fixed-width Verilog string parameters, including zero padding.
    vendor=b'ofgod'.rjust(8,b'\0')
    product=b'WonderTANG OPL4'.rjust(16,b'\0')
    packets[5]=infoframe(0x83,1,25,list(vendor+product+b'\0'))
    return ''.join(f'{v:03x}\n' for p in packets for v in p)

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--check',action='store_true')
    args=parser.parse_args()
    target=Path(__file__).resolve().parents[1]/'moon/hdmi/packet_templates.mem'
    expected=generate()
    if args.check:
        assert target.read_text(encoding='ascii')==expected,'Packet ROM differs from generator'
    else:
        target.write_text(expected,encoding='ascii')
    print(target)
