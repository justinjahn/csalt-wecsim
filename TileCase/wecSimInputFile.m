%% Coral Lattice - single square tile/float, vertical tether to seabed
% Size and mass come from tileParams.m

tileParams;

%% Simulation
simu = simulationClass();
simu.simMechanicsFile = 'tile.slx';
simu.mode = 'normal';
simu.explorer = 'off';       % 'on' to see the animation (slower)
simu.startTime = 0;
simu.rampTime = 50;
simu.endTime = 300;
simu.solver = 'ode4';
simu.dt = 0.01;
simu.rho = rho;

%% Waves - outer-reef Cairns proxy (offshore GBR average)
waves = waveClass('irregular');
waves.height = 1.6;
waves.period = 6.5;
waves.spectrumType = 'PM';

%% Body
body(1) = bodyClass('hydroData/tile.h5');
body(1).geometryFile = 'geometry/tile.stl';
body(1).mass = 'equilibrium';
body(1).inertia = [MASS*(L^2+H^2)/12, MASS*(L^2+H^2)/12, MASS*2*L^2/12];
body(1).nonlinearHydro = 2;  % buoyancy + wave pressure from the real shape
                             % and instantaneous water surface (can sink/emerge)

%% PTO - spool (vertical tether to seabed)
pto(1) = ptoClass('PTO1');
pto(1).stiffness = 0;
pto(1).damping = [25 50 100 200 400];   % sweep (wecSimMCR). ONE value for plain wecSim
% Corner float (Option B in tileParams): try [100 200 400 800 1600]
pto(1).location = [0 0 0];
