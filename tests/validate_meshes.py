#!/usr/bin/env python3
"""Validate STL topology and nominal holder/mount envelopes, not mechanical strength."""
import pathlib,sys
import numpy as np
import trimesh
root=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else pathlib.Path(__file__).resolve().parents[1]/'stl'
files=sorted(root.glob('*.stl'));assert files,'No STL files'
for f in files:
    m=trimesh.load_mesh(f)
    expected={'hinge_trials':3,'pin_coupon':6}.get(f.stem,1)
    assert m.is_watertight and m.is_winding_consistent and m.volume>0,f.name
    assert len(m.split(only_watertight=False))==expected,f.name
    assert abs(m.bounds[0,2])<.01,f'{f.name}: not on bed'
    if f.stem=='holder':assert np.allclose(m.extents,[48,45,13],atol=.01) and abs(m.volume-9830.266)<.01
    if f.stem=='mount':assert np.allclose(m.extents,[48,18.8,45],atol=.01)
    if f.stem=='mount_flat':assert np.allclose(m.extents,[48,45,18.8],atol=.01)
    print(f'{f.name}: PASS, {expected} solid(s), {m.volume:.2f} mm³')
