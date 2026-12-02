% tileParams.m - settings for the chain (ChainCase). Tile 1 = corner tile with spool + float.
% After changing anything here: python3.12 chain.py -> setupChain -> wecSim

L     = 0.762;   % tile side (m) = 2.5 ft. Panel 1.7 x 1.13 ft = 0.518 x 0.344 m
MASS = 16.6;   % team spec 12/2: 1/2" PC plate 18.4 lb + 64.3 L foam 18.2 lb = 36.6 lb    % interior tile (kg): 12.9 assembled tile (team est. 28.4 lbf) + 8.2 foam (64 L @ 8 lb/ft^3)
H = 0.1107;  % effective buoyant thickness (m): ~10 cm collar (20.8 L) + plate (7.4 L)
                 % equivalent to a 3.75 cm solid slab -> ~136 N reserve buoyancy
GAP = 0.405;   % 42 in tile (1.067 m) + 0.10 m link gap = 1.167 m pitch   % team geometry: 15 cm foam tube outside 0.762 m plate -> 1.07 m tile + 0.10 m link gap = 1.17 m pitch    % spacing set by the pinned link bars (m) - estimate
NT    = 4;       % tiles in the chain

SPOOL_MASS = 5.9;    % spool box 5.5 + solar panel 0.38 (kg), corner tile only
FLOAT_VOL = 0;      % as drawn

C_GEN = 80;     % ~100 N peak pull
K_CONN = 0;      % connector bending stiffness (N*m/rad); ball-and-socket = 0 (free hinge)
C_CONN = 1;      % connector damping (N*m*s/rad) - small joint friction

rho = 1025; g = 9.81;
MASS_CORNER = MASS + SPOOL_MASS + 128*FLOAT_VOL;   % foam ~50 kg/m^3
H_CORNER    = H + FLOAT_VOL/L^2;
