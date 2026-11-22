% tileParams.m - THE ONE PLACE to set tile size and mass.
% tile.py, setupTile.m, wecSimInputFile.m and userDefinedFunctions.m all read this.
% After changing anything here: python3.12 tile.py -> setupTile -> wecSim

L    = 0.60;     % side length (m)
H    = 0.05;     % overall thickness (m)
MASS = 5.7;      % total mass incl. anything mounted on it, e.g. spool (kg)

% --- Option B: corner float carrying the spool + generator ---
% L = 0.60; H = 0.20; MASS = 12;   % ~6 kg tile structure + ~6 kg spool/generator/housing

rho = 1025; g = 9.81;
