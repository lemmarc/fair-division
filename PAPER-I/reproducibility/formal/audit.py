"""Compile the isolated Lean component, audit axioms, and replay its transitive export."""
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

here=Path(__file__).resolve().parent
root=here
if not (root / '.lake/packages/mathlib').is_dir():
    raise SystemExit("First provision the pinned Lake packages and compiled imports.")
lake=shutil.which('lake') or str(Path.home()/'.elan/bin/lake')
names=['FiveGoods.leaf','FiveGoods.directLeaf','FiveGoods.forest','FiveGoods.rankingForest','FiveGoods.orbitForest']
def cmd(*args,**options):
    return subprocess.run(args,cwd=root,check=True,**options)
with TemporaryDirectory() as tmp:
    path=Path(tmp)
    checked=cmd(lake,'env','lean',f'--root={here}','-DwarningAsError=true',
                '-o',str(path/'Leaf.olean'),str(here/'Leaf.lean'),
                capture_output=True,text=True)
    print(checked.stdout,flush=True)
    audit=[s for s in checked.stdout.splitlines() if 'depends on axioms:' in s]
    if audit!=[f"'{name}' depends on axioms: [propext, Classical.choice, Quot.sound]" for name in names]:
        raise ValueError('unexpected axiom report')
    search=cmd(lake,'env','printenv','LEAN_PATH',capture_output=True,text=True).stdout.strip()
    dist=Path(cmd(lake,'env','lean','--print-prefix',capture_output=True,text=True).stdout.strip())
    env=dict(os.environ,LEAN_PATH=tmp+os.pathsep+search)
    challenge=cmd(str(dist/'bin/lean'), f'--root={here}', '-DwarningAsError=true',
                  '-o',str(path/'Challenge.olean'),str(here/'Challenge.lean'),
                  env=env,capture_output=True,text=True)
    print(challenge.stdout,flush=True)
    if "'StatementCheck.conditional' depends on axioms: [propext, Classical.choice, Quot.sound]" not in challenge.stdout.splitlines():
        raise ValueError('unexpected statement check')
    names.append('StatementCheck.conditional')
    out=path/'component.ndjson'
    with out.open('wb') as f:
        result=cmd(str(dist/'bin/leanexport'),'Challenge','--',*names,stdout=f,
                   stderr=subprocess.PIPE,env=env)
    if result.stderr:
        raise ValueError(result.stderr.decode())
    with out.open('rb') as f:
        payload=f.read()
    for name in names:
        if name.split('.')[-1].encode() not in payload:
            raise ValueError('missing target '+name)
    if out.stat().st_size<1000: raise ValueError('empty declaration export')
    cmd(str(dist/'bin/leanchecker'),'--from-export',str(out))
    replay=cmd(str(dist/'bin/lean4lean'),'--import',str(out),capture_output=True,text=True)
    print(replay.stdout, replay.stderr, flush=True)
    if 'checked 5283 declarations' not in replay.stdout+replay.stderr:
        raise ValueError('unexpected replay count')
    print('Passed standard kernel, independent Lean4Lean replay and axiom check.')
