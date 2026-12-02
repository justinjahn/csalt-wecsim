% userDefinedFunctions.m (ChainCase) - logs every run to chainResults.csv
tileParams;
tR   = output.ptos(1).time;
keep = tR > 100;

% Spool (PTO 1, heave)
v     = output.ptos(1).velocity(keep,3);
F     = output.ptos(1).forceInternalMechanics(keep,3);
Pin   = -output.ptos(1).powerInternalMechanics(keep,3);
P_pay = mean(Pin .* (v > 0));
F_pay = max(abs(F(v > 0)));
Fres  = rho*g*L*L*H_CORNER - MASS_CORNER*g;      % corner tile alone (conservative)

% Joints (PTOs 2..NT): bend range and peak force for each joint
nJ = numel(pto) - 1;
bend = zeros(1,nJ); Fjt = nan(1,nJ);
for j = 1:nJ
    th = output.ptos(j+1).position(keep,5);
    bend(j) = rad2deg(max(th) - min(th));
    try
        Fc = output.ptos(j+1).forceConstraint(keep,1:3);
        Fjt(j) = max(sqrt(sum(Fc.^2,2)));
    catch
    end
end
[maxBend, jB] = max(bend);
[maxFj, jF]   = max(Fjt);

row = table(NT, MASS, K_CONN, pto(1).damping, FLOAT_VOL*1000, waves.height, waves.period, ...
            P_pay, F_pay, Fres, double(F_pay <= Fres), maxBend, jB, maxFj, jF, ...
    'VariableNames', {'nTiles','tileMass_kg','connStiff','genDamping','cornerFloat_L','Hs_m','Tp_s', ...
      'spoolPower_payout_W','spoolPeakPull_N','cornerReserve_N','feasible', ...
      'maxBend_deg','maxBendJoint','maxJointForce_N','maxForceJoint'});
if isfile('chainResults.csv'), row = [readtable('chainResults.csv'); row]; end
writetable(row, 'chainResults.csv');

fprintf('\n>> %d tiles: spool %.1f W, pull %.0f N (limit %.0f N)\n', NT, P_pay, F_pay, Fres);
for j = 1:nJ
    fprintf('   joint %d (tile %d-%d): bend %.1f deg, peak force %.0f N\n', j, j, j+1, bend(j), Fjt(j));
end
