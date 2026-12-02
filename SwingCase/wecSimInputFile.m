%% Coral Lattice - chain of NT tiles: corner tile (spool + float) + interior tiles,
%% joined by ball-and-socket corners (free hinges along each shared edge)
tileParams;

%% Simulation
simu = simulationClass();
simu.simMechanicsFile = 'chain.slx';
simu.mode = 'normal';
simu.explorer = 'off';
simu.startTime = 0;
simu.rampTime = 50;
simu.endTime = 200;
simu.solver = 'ode4';
simu.dt = 0.005;
simu.rho = rho;

%% Waves - travel along +x (along the chain)
waves = waveClass('irregular');
waves.height = 1.6;
waves.period = 6.5;
waves.spectrumType = 'PM';

%% Bodies (tile 1 = corner tile)
for i = 1:NT
    if i == 1, m = MASS_CORNER; h = H_CORNER; else, m = MASS; h = H; end
    body(i) = bodyClass('hydroData/chain.h5');
    body(i).geometryFile = sprintf('geometry/tile%d.stl', i);
    body(i).mass = 'equilibrium';
    body(i).inertia = [m*(L^2+h^2)/12, m*(L^2+h^2)/12, m*2*L^2/12];
    body(i).nonlinearHydro = 0;   % linear (stable); set 2 later to confirm
end

%% PTO 1 - spool on the corner tile (vertical tether to seabed)
pto(1) = ptoClass('Spool');
pto(1).stiffness = 0;
pto(1).damping = C_GEN;
pto(1).location = [0 0 0];

%% PTOs 2..NT - ball-and-socket connections between neighbouring tiles
% Two corner ball joints on each shared edge act as a free hinge (bending about y).
for j = 1:NT-1
    pto(j+1) = ptoClass(sprintf('Joint%d', j));
    pto(j+1).stiffness = K_CONN;
    pto(j+1).damping = C_CONN;
    pto(j+1).location = [(j-1)*(L+GAP) + (L+GAP)/2, 0, 0];
end

% ---- angled tether (anchor offset outward in -x) ----
TETHER_DEG = 90;   % angle from horizontal; 90 = vertical
pto(1).orientation.z = [-cosd(TETHER_DEG) 0 sind(TETHER_DEG)];
pto(1).orientation.y = [0 1 0];

% ---- tile 4 = second corner tile: spool + anchor (tether = damper along line + sideways swing spring) ----
body(4).inertia = body(4).inertia * (MASS_CORNER/MASS);
body(4).mass = MASS_CORNER;
K_SWING = 10;   % N/m, sideways swing stiffness of a taut tether (~tension/length)
e4 = [cosd(TETHER_DEG) 0 sind(TETHER_DEG)];    % along tether (anchor offset outward, +x)
p4 = [sind(TETHER_DEG) 0 -cosd(TETHER_DEG)];   % swing direction (perpendicular to tether)
mooring(1) = mooringClass('Tether4');
mooring(1).location = [3*(L+GAP) 0 0];
mooring(1).matrix.stiffness = zeros(6); mooring(1).matrix.damping = zeros(6);
mooring(1).matrix.stiffness(1:3,1:3) = K_SWING*(p4'*p4);
mooring(1).matrix.damping(1:3,1:3) = C_GEN*(e4'*e4);
% ==== SwingCase: both corner tiles on swinging tethers (no rail) ====
pto = pto(2:end);   % drop the old rail spool; the 3 joints become pto(1)-pto(3)
constraint(1) = constraintClass('Float1');   % Floating (6DOF): links chain to Global Ref, adds no force
constraint(1).location = [0 0 0];
e1 = [-cosd(TETHER_DEG) 0 sind(TETHER_DEG)];   % tile 1 tether direction (anchor offset outward, -x)
p1 = [ sind(TETHER_DEG) 0 cosd(TETHER_DEG)];   % tile 1 swing direction
mooring(2) = mooringClass('Tether1');
mooring(2).location = [0 0 0];
mooring(2).matrix.stiffness = zeros(6); mooring(2).matrix.damping = zeros(6);
mooring(2).matrix.stiffness(1:3,1:3) = K_SWING*(p1'*p1);
mooring(2).matrix.stiffness(2,2) = K_SWING;   % sideways (out-of-plane) swing
mooring(2).matrix.damping(1:3,1:3) = C_GEN*(e1'*e1);
mooring(1).matrix.stiffness(2,2) = K_SWING;

% team geometry inertia: foam tube mass at the rim (interior ~1.75, corner ~1.8 kg*m^2)
for b = 2:3, body(b).inertia = [1.56 1.56 3.1]; end
body(1).inertia = [1.6 1.6 3.2]; body(4).inertia = [1.6 1.6 3.2];

body(1).mass = MASS_CORNER;   % corner tile incl. any added foam

waves.phaseSeed = 1;   % fixed wave sequence so runs are directly comparable
