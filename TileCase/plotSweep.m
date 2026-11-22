% plotSweep.m - plot sweepResults.csv
R = readtable('sweepResults.csv');
disp(R(:, {'damping_Nspm','avgPower_payoutOnly_W','peakPull_N','reserveBuoyancy_N','feasible','stroke_m'}))
figure;
subplot(2,1,1)
semilogx(R.damping_Nspm, R.avgPower_payoutOnly_W, 'o-', 'LineWidth', 1.5); grid on
ylabel('Avg power, payout only (W)')
title(sprintf('%.2f x %.2f x %.2f m, %.1f kg: Hs %.1f m, Tp %.1f s', ...
      R.L_m(1), R.L_m(1), R.H_m(1), R.mass_kg(1), R.Hs_m(1), R.Tp_s(1)))
subplot(2,1,2)
semilogx(R.damping_Nspm, R.peakPull_N, 's-', 'LineWidth', 1.5); hold on; grid on
yline(R.reserveBuoyancy_N(1), 'r--', 'Reserve buoyancy limit', 'LineWidth', 1.5);
xlabel('PTO damping (N·s/m)'); ylabel('Peak tether pull (N)')
okR = R(R.feasible == 1, :);
if ~isempty(okR)
    [~, i] = max(okR.avgPower_payoutOnly_W);
    fprintf('Best FEASIBLE damping: %g N·s/m -> %.1f W (payout only)\n', ...
            okR.damping_Nspm(i), okR.avgPower_payoutOnly_W(i));
else
    disp('No feasible cases - lower the damping or use a bigger float.');
end
