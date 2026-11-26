from pathlib import Path
import concurrent.futures
import hashlib
import itertools
import json
import subprocess

base=Path(__file__).resolve().parents[1]
out=base/'nearest-results'
out.mkdir(exist_ok=True)
cases=list(itertools.product(range(1,5),range(2),range(3)))
def run(case):
    mode,interlace,pattern=case
    label=f'B{mode}_IL{interlace}_PAT{pattern}'
    r=subprocess.run([str(base/'sim-nearest/tb_video.exe'),f'+MODE={mode}','+PAL=0',
        f'+IL={interlace}',f'+PAT={pattern}','+FRAMES=2'],cwd=base,capture_output=True,text=True)
    log=r.stdout+r.stderr
    (out/(label+'.txt')).write_text(log,encoding='utf-8')
    good=r.returncode==0 and 'RESULT PASS' in log and 'RESULT FAIL' not in log
    print(label,'PASS' if good else 'FAIL',flush=True)
    return {'case':label,'passed':good,'exit_code':r.returncode}
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
    results=list(pool.map(run,cases))
generated=json.loads((base/'sim-nearest/generated-inputs.json').read_text(encoding='utf-8-sig'))
assert all(hashlib.sha256((base/p).read_bytes()).hexdigest()==v for p,v in generated.items())
proof={'passed':all(r['passed'] for r in results),'cases':results,'input_hashes':generated,
       'scope':'B1-B4, NTSC, progressive/interlaced, ramp/alternating/noise; baseline equivalence BLEND=1 and nearest pixel properties BLEND=0. DPB/DVI models; no physical TV test.'}
(out/'validation.json').write_text(json.dumps(proof,indent=2)+'\n',encoding='utf-8')
if not proof['passed']: raise SystemExit(1)
print('PASS nearest scaler: 24/24 cases')
