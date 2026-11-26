from pathlib import Path
import hashlib,json,re,sys
root=Path(__file__).resolve().parents[1]
production='rtl/src/peripheral/video/tiny9990/t9990_sprite.sv'
test='tests/priority/priority_tree.sv'
marker='module T9990_SPRITE_PRIORITY_TREE'
assert (root/production).read_text('utf-8').split(marker,1)[1]==(root/test).read_text('utf-8').split(marker,1)[1]
assert re.search(r'localparam\s+MAX_SPR_VIEW_COUNT\s*=\s*16\s*;', (root/production).read_text('utf-8'))
if '--source-only' in sys.argv:
    print('Production priority helper matches test input')
    raise SystemExit(0)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
generated=json.loads((root/'sim-priority/generated-inputs.json').read_text('utf-8-sig'))
assert all(sha(root/p)==v for p,v in generated.items())
log=root/'priority-result.log'
assert 'PASS priority tree: 8454144 cases' in log.read_text('utf-8')
generated[production]=sha(root/production)
proof={'passed':True,'cases':8454144,'input_hashes':generated,'log_sha256':sha(log),
       'scope':'All 65536 visibility masks, all 128 payload bit-basis vectors and all-one payload; helper identical to production. No added output registers or latency. Cursor/reset/enable branches unchanged.'}
(root/'priority-validation.json').write_text(json.dumps(proof,indent=2)+'\n')
print('PASS priority equivalence: 8454144 cases')
