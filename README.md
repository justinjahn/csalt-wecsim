# CSalt – Coral Lattice WEC-Sim Models

Wave-energy simulations of the Coral Lattice (CSalt, Cornell) in WEC-Sim.
Each tile floats on the surface; corner tiles carry a spool + generator tethered to the
electrochemical cages; tiles are joined by ball-and-socket corners.

## Folders
| Folder | What it models |
|---|---|
| `TileCase/` | One tile with a vertical tether + spool (generator = PTO damper). Damping sweeps, buoyancy-limited power. |
| `ChainCase/` | A chain of tiles: corner tile (spool + float) + interior tiles joined by ball-and-socket hinges. Joint bend and force. |

## What you need installed
- MATLAB **R2026b** (or a recent release) with Simulink, Simscape, Simscape Multibody
  - R2026b: also install the **MATLAB Support for OpenJDK** add-on (needed for the animation window)
- **WEC-Sim 7.1** – `git clone https://github.com/WEC-Sim/WEC-Sim` into `~/Documents/WEC-Sim` (needs Git LFS)
- **Python 3.12** + **Capytaine 3.0** – `python3.12 -m pip install capytaine`

Every MATLAB session:
```matlab
cd ~/Documents/WEC-Sim
addWecSimSource
cd <path to this repo>/TileCase      % or ChainCase
```

## Running a case
| You changed... | Do this |
|---|---|
| Tile size / mass / thickness (`tileParams.m`) | Terminal: `python3.12 tile.py` (or `chain.py`) → MATLAB: `setupTile` (or `setupChain`) → `wecSim` |
| Waves, damping, run length (`wecSimInputFile.m`) | MATLAB: `wecSim` (or `wecSimMCR` if a setting is a list) |
| Blocks/connections (`tile.slx` / `chain.slx`) | Save the model → `wecSim` |

Results are appended automatically to `sweepResults.csv` / `chainResults.csv` by `userDefinedFunctions.m`.

## Key assumptions (current)
- Tile 0.762 m (2.5 ft) square; 3/8" polycarbonate plate + 30 W flexible panel (0.518 × 0.344 m, 0.82 kg) + foam; ~10.5 kg
- Corner tile: + spool/generator (~5.5 kg est.) + 32 L foam float → ~406 N reserve buoyancy
- Ball-and-socket corners modeled as a free hinge along each shared edge
- Vertical tether, generator = linear damper, power counted only during payout (one-way clutch)
- Irregular waves Hs 1.6 m, Tp 6.5 s (offshore GBR average, outer-reef proxy); 20 m depth
- Each tile's BEM solved separately (no tile-to-tile hydrodynamic interaction)
- Spool power ≈ 0.1 × peak tether pull; tether pull can't exceed corner-tile reserve buoyancy

## Team workflow (Git)
1. **Before you start:** `git pull`
2. Make your change, run it, check it works
3. `git add -A` → `git commit -m "what you changed"` → `git push`
4. **Simulink `.slx` files are binary and can't be merged.** Tell the team before editing one, and only one person edits a given `.slx` at a time.
5. For bigger experiments, make a branch: `git checkout -b my-experiment`, push it, open a Pull Request.
6. Generated files (`.nc`, `.h5`, `output/`, `slprj/`, plots) are **not** committed – everyone regenerates them by running the case.
