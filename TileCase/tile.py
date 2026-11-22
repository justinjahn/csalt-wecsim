# tile.py - Capytaine BEM run for one square tile/float.
# Reads L and MASS from tileParams.m so everything stays in sync.
# Run from Terminal:  cd ~/Documents/TileCase  then  python3.12 tile.py
import re
import numpy as np
import xarray as xr
import capytaine as cpt

def param(name):
    # read the first uncommented "NAME = value;" line from tileParams.m
    for line in open("tileParams.m"):
        code = line.split("%")[0]
        m = re.match(r"\s*" + name + r"\s*=\s*([0-9.eE+-]+)", code)
        if m:
            return float(m.group(1))
    raise ValueError(name + " not found in tileParams.m")

L, MASS = param("L"), param("MASS")
DEPTH, RHO = 20.0, 1025.0
DRAFT = MASS / (RHO * L * L)
print(f"L = {L} m, mass = {MASS} kg, draft = {DRAFT*100:.2f} cm")

# Only the wetted part matters for BEM: box of height 2*draft centred at z=0
n = max(12, int(round(L / 0.04)))
mesh = cpt.mesh_parallelepiped(size=(L, L, 2 * DRAFT), center=(0, 0, 0),
                               resolution=(n, n, 2))
body = cpt.FloatingBody(mesh=mesh,
                        dofs=cpt.rigid_body_dofs(rotation_center=(0, 0, 0)),
                        center_of_mass=(0, 0, 0), name="tile").immersed_part()

test_matrix = xr.Dataset(coords={
    "omega": np.linspace(0.3, 10.0, 60),
    "wave_direction": [0.0],
    "radiating_dof": list(body.dofs),
    "water_depth": [DEPTH],
    "rho": [RHO],
})
ds = cpt.BEMSolver().fill_dataset(test_matrix, body)
ds = ds.assign_coords(body_name="tile")
cpt.export_dataset("tile.nc", ds, format="netcdf")
print("Done - saved tile.nc")
