% tileParams.m - settings for the chain (ChainCase). Tile 1 = corner tile with spool + float.
% After changing anything here: python3.12 chain.py -> setupChain -> wecSim

L     = 0.762;   % tile side (m) = 2.5 ft. Panel 1.7 x 1.13 ft = 0.518 x 0.344 m
MASS  = 10.5;    % interior tile (kg): 3/8in polycarbonate 6.6, panel 0.82, foam 1.0, joints 1.0, frame/wiring 1.0
H     = 0.0441;  % EFFECTIVE buoyant thickness (m): only the foam around the panel floats,
                 % equivalent to a 3.75 cm solid slab -> ~136 N reserve buoyancy
GAP   = 0.03;    % gap between tile edges for the corner ball-and-socket joints (m)
NT    = 4;       % tiles in the chain

SPOOL_MASS = 5.5;    % spool + generator + housing on the corner tile (kg) - estimate
FLOAT_VOL  = 0.032;  % extra foam float under the corner tile (m^3); 0.032 = 32 L (~25 W target)

C_GEN  = 200;    % spool generator damping (N*s/m) ~ peak pull 250 N
K_CONN = 0;      % connector bending stiffness (N*m/rad); ball-and-socket = 0 (free hinge)
C_CONN = 1;      % connector damping (N*m*s/rad) - small joint friction

rho = 1025; g = 9.81;
MASS_CORNER = MASS + SPOOL_MASS + 50*FLOAT_VOL;   % foam ~50 kg/m^3
H_CORNER    = H + FLOAT_VOL/L^2;
