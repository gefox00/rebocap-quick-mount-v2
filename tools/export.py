#!/usr/bin/env python3
"""Export reproducible OpenSCAD STL sets; no external Python packages needed."""
import argparse, concurrent.futures, pathlib, shutil, subprocess
ROOT=pathlib.Path(__file__).resolve().parents[1]

def jobs(full=False):
    for p in ('mount','holder','male','female','torso','keeper','hinge_hard','hinge_soft','hinge_trials','pin_coupon','hole_coupon','mesh_coupon','plain_coupon'):
        yield p,{'part':p}
    yield 'mount_flat',{'part':'mount','orientation':'flat'}
    for d in (2.1,2.2,2.3):
        yield f'hinge_hard_{d}',{'part':'hinge_hard','hard_bore':d}
    for p,L in [('male',45),('female',64)]:
        yield f'{p}_short',{'part':p,f'{p}_length':L,'hole_count':1}
    if full:
        for b in ('hand','wrist','forearm','upper_arm','foot','ankle','shin','thigh'):
            for p in ('male','female'):yield f'{b}_{p}',{'part':p,'body':b}

def render(job,out,exe):
    name,params=job
    args=[exe,'-o',str(out/(name+'.stl'))]
    for k,v in params.items():args+=['-D',f'{k}="{v}"' if isinstance(v,str) else f'{k}={v}']
    r=subprocess.run(args+[str(ROOT/'cad/rebocap.scad')],capture_output=True,text=True)
    log=r.stdout+r.stderr
    if r.returncode or 'ERROR:' in log or 'WARNING:' in log:raise RuntimeError(f'{name}: {log}')
    return name

def main():
    p=argparse.ArgumentParser();p.add_argument('--out',type=pathlib.Path,default=ROOT/'stl');p.add_argument('--full',action='store_true');p.add_argument('--workers',type=int,default=2);a=p.parse_args()
    exe=shutil.which('openscad')
    if not exe:raise SystemExit('OpenSCAD executable not found on PATH')
    a.out.mkdir(parents=True,exist_ok=True)
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.workers) as pool:
        for name in pool.map(lambda j:render(j,a.out,exe),jobs(a.full)):print(name,flush=True)
if __name__=='__main__':main()
