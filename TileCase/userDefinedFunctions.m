% userDefinedFunctions.m - runs automatically after EVERY wecSim run.
% Appends one row to sweepResults.csv (delete it before a new sweep).

tileParams;
tR   = output.ptos.time;
keep = tR > 100;                                       % skip ramp-up
v    = output.ptos.velocity(keep,3);                   % + = tile rising = line paying out
F    = output.ptos.forceInternalMechanics(keep,3);
Pin  = -output.ptos.powerInternalMechanics(keep,3);    % instantaneous absorbed power

P_all  = mean(Pin);                % model as-is (damper works both ways)
P_pay  = mean(Pin .* (v > 0));     % one-way clutch: harvest only while paying out
F_pay  = max(abs(F(v > 0)));       % peak tether pull during payout
Fres   = rho*g*L*L*H - MASS*g;     % reserve buoyancy = max possible tether pull
ok     = F_pay <= Fres;
zR     = output.ptos.position(keep,3);
strk   = max(zR) - min(zR);
vrms   = sqrt(mean(v.^2));

row = table(L, H, MASS, pto(1).damping, waves.height, waves.period, ...
            P_all, P_pay, F_pay, Fres, double(ok), strk, vrms, ...
    'VariableNames', {'L_m','H_m','mass_kg','damping_Nspm','Hs_m','Tp_s', ...
      'avgPower_bothWays_W','avgPower_payoutOnly_W','peakPull_N', ...
      'reserveBuoyancy_N','feasible','stroke_m','vRMS_mps'});
if isfile('sweepResults.csv')
    row = [readtable('sweepResults.csv'); row];
end
writetable(row, 'sweepResults.csv');
if ok, verdict = 'FEASIBLE'; else, verdict = 'NOT feasible (exceeds buoyancy)'; end
fprintf('\n>> damping %g: payout-only power %.1f W, peak pull %.0f N (limit %.0f N) -> %s\n', ...
        pto(1).damping, P_pay, F_pay, Fres, verdict);
