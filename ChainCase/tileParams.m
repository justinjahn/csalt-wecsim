% tileParams.m - settings for the chain (ChainCase). Tile 1 = corner tile with spool + float.
% After changing anything here: python3.12 chain.py -> setupChain -> wecSim

L     = 0.762;   % tile side (m) = 2.5 ft. Panel 1.7 x 1.13 ft = 0.518 x 0.344 m
MASS  = 10.9;    % interior tile (kg): 1/2in polycarbonate 8.9, foam collar 1.0, lugs/links/frame 1.0 (no panel)
H     = 0.0485;  % effective buoyant thickness (m): ~10 cm collar (20.8 L) + plate (7.4 L)
                 % equivalent to a 3.75 cm solid slab -> ~136 N reserve buoyancy
GAP   = 0.10;    % spacing set by the pinned link bars (m) - estimate
NT    = 4;       % tiles in the chain

SPOOL_MASS = 5.9;    % spool box 5.5 + solar panel 0.38 (kg), corner tile only
FLOAT_VOL  = 0;      % extra corner buoyancy (m^3): 0 = as drawn; 0.026 = ~15 cm collar (~25 W)

C_GEN  = 80;     % generator damping (N*s/m) ~ peak pull 100 N
K_CONN = 0;      % connector bending stiffness (N*m/rad); ball-and-socket = 0 (free hinge)
C_CONN = 1;      % connector damping (N*m*s/rad) - small joint friction

rho = 1025; g = 9.81;
MASS_CORNER = MASS + SPOOL_MASS + 50*FLOAT_VOL;   % foam ~50 kg/m^3
H_CORNER    = H + FLOAT_VOL/L^2;
