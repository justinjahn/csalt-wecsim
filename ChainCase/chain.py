# chain.py - Capytaine BEM for each tile in the chain at its real position.
# Tile 1 = corner tile (heavier: spool + float). Tile-to-tile interaction NOT included.
import re
import numpy as np
import xarray as xr
import capytaine as cpt

def param(name):
    for line in open("tileParams.m"):
        code = line.split("%")[0]
        m = re.match(r"\s*" + name + r"\s*=\s*([0-9.eE+-]+)\s*;", code)
        if m:
            return float(m.group(1))
    raise ValueError(name + " not found in tileParams.m")

L, MASS, GAP, NT = param("L"), param("MASS"), param("GAP"), int(param("NT"))
SPOOL, FV = param("SPOOL_MASS"), param("FLOAT_VOL")
MASS_CORNER = MASS + SPOOL + 50 * FV          # same formula as tileParams.m
DEPTH, RHO = 20.0, 1025.0
n = max(12, int(round(L / 0.04)))

for i in range(NT):
    x = i * (L + GAP)
    m = MASS_CORNER if i == 0 else MASS
    draft = m / (RHO * L * L)
    name = f"tile{i+1}"
    mesh = cpt.mesh_parallelepiped(size=(L, L, 2 * draft), center=(x, 0, 0),
                                   resolution=(n, n, 2))
    body = cpt.FloatingBody(mesh=mesh,
                            dofs=cpt.rigid_body_dofs(rotation_center=(x, 0, 0)),
                            center_of_mass=(x, 0, 0), name=name).immersed_part()
    tm = xr.Dataset(coords={
        "omega": np.linspace(0.3, 10.0, 60),
        "wave_direction": [0.0],
        "radiating_dof": list(body.dofs),
        "water_depth": [DEPTH],
        "rho": [RHO],
    })
    ds = cpt.BEMSolver().fill_dataset(tm, body)
    ds = ds.assign_coords(body_name=name)
    cpt.export_dataset(f"{name}.nc", ds, format="netcdf")
    print(f"Saved {name}.nc  (x = {x:.3f} m, mass {m:.1f} kg, draft {draft*100:.2f} cm)")
print("Done")
