# CSalt – Coral Lattice WEC-Sim Models

Wave-energy simulations of the Coral Lattice (CSalt, Cornell) in WEC-Sim.
Each tile floats on the surface; corner tiles carry a spool + generator tethered to the
electrochemical cages; tiles are joined by ball-and-socket corners.

## Folders
| Folder | What it models |
|---|---|
| `TileCase/` | One tile with a vertical tether + spool (generator = PTO damper). Damping sweeps, buoyancy-limited power. |
| `ChainCase/` | A chain of tiles: corner tile (spool + float) + interior tiles joined by ball-and-socket hinges. Joint bend and force. |

## Setup – Mac
1. **MATLAB** (same release as the team, currently **R2026b**) with Simulink, Simscape, Simscape Multibody.
   R2026b: also install the **MATLAB Support for OpenJDK** add-on (Home → Add-Ons) for the animation window.
2. **Homebrew** (brew.sh), then in Terminal:
   ```
   brew install git git-lfs gh python@3.12
   git lfs install
   python3.12 -m pip install capytaine
   ```
3. **WEC-Sim 7.1**:
   ```
   cd ~/Documents
   git clone https://github.com/WEC-Sim/WEC-Sim
   ```
4. **This repo**: `gh auth login` (GitHub.com → HTTPS → web browser), then
   `gh repo clone justinjahn/csalt-wecsim ~/Documents/csalt-wecsim`
   (or GitHub Desktop → File → Clone repository)

Every MATLAB session:
```matlab
cd ~/Documents/WEC-Sim
addWecSimSource
cd ~/Documents/csalt-wecsim/TileCase      % or ChainCase
```
Capytaine (Terminal): `python3.12 tile.py` / `python3.12 chain.py`

## Setup – Windows
1. **MATLAB** – same as Mac (same release + OpenJDK add-on if R2026b).
2. **Git for Windows** from git-scm.com (includes Git LFS; keep the default options),
   then in **Git Bash** or PowerShell: `git lfs install`
3. **GitHub Desktop** from desktop.github.com (easiest way to pull/commit/push on Windows),
   or the GitHub CLI: `winget install GitHub.cli`
4. **Python 3.12** from python.org – during install, tick **"Add python.exe to PATH"**. Then in PowerShell:
   ```
   py -3.12 -m pip install capytaine
   ```
5. **WEC-Sim 7.1** – in Git Bash or PowerShell:
   ```
   cd ~/Documents
   git clone https://github.com/WEC-Sim/WEC-Sim
   ```
6. **This repo** – GitHub Desktop → File → Clone repository → `justinjahn/csalt-wecsim`,
   saved to `Documents\csalt-wecsim`

Every MATLAB session (Windows MATLAB does not understand `~`; use full paths):
```matlab
cd('C:\Users\YOURNAME\Documents\WEC-Sim')
addWecSimSource
cd('C:\Users\YOURNAME\Documents\csalt-wecsim\TileCase')      % or ChainCase
```
Capytaine (PowerShell, from the case folder): `py -3.12 tile.py` / `py -3.12 chain.py`

**Windows notes**
- Don't put the repo inside a OneDrive-synced folder if you can avoid it – syncing can lock files mid-simulation.
- Line endings are handled automatically by `.gitattributes`; don't change Git's `core.autocrlf` setting.
- Everything inside the scripts uses paths that work on both Mac and Windows.

## Using Git from MATLAB (optional, either OS)
In the Current Folder panel, right-click inside the repo → **Source Control** → Pull / Commit / Push.
On first push MATLAB asks for a password: use a GitHub **personal access token**
(github.com → Settings → Developer settings → Personal access tokens), not your account password.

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
