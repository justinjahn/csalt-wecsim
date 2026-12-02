% userDefinedFunctions.m (SwingCase): both corners on swinging tethers
th = str2double(regexp(fileread('wecSimInputFile.m'),'TETHER_DEG = (\d+);','tokens','once'));
t = output.bodies(1).time;  k = t > 100;
cb = [1 4];  ev = [-cosd(th) 0 sind(th); cosd(th) 0 sind(th)];
Wc = MASS_CORNER*g;  Bmax = rho*g*L^2*H_CORNER;
R = zeros(2,6);
for c = 1:2
    u = output.bodies(cb(c)).velocity(:,1:3)*ev(c,:)';
    pw = mean(C_GEN*u(k).^2 .* (u(k)>0));
    pull = max(C_GEN*u(k & u>0));
    xs = output.bodies(cb(c)).position(k,1);
    R(c,:) = [pw pull pull*sind(th) pull*cosd(th) (Wc+pull*sind(th))/Bmax*100 max(xs)-min(xs)];
end
nJ = numel(output.ptos);  J = zeros(nJ,2);
for j = 1:nJ
    a = output.ptos(j).position(k,5)*180/pi;  J(j,1) = max(abs(a - mean(a)));
    try, J(j,2) = max(vecnorm(output.ptos(j).forceConstraint(k,1:3),2,2)); catch, J(j,2) = NaN; end
end
fprintf('\n>> SwingCase  tether %d deg, Hs %.1f m, Tp %.1f s  |  span total %.1f W\n', th, waves.height, waves.period, R(1,1)+R(2,1));
for c = 1:2
    fprintf('   corner tile %d: %.1f W, pull %.0f N (down %.0f / side %.0f), foam %.0f%% submerged, swing %.2f m\n', cb(c), R(c,:));
end
for j = 1:nJ
    fprintf('   joint %d (tile %d-%d): bend +/-%.1f deg, peak force %.0f N\n', j, j, j+1, J(j,1), J(j,2));
end
f = 'swingResults.csv';  newf = ~isfile(f);  fid = fopen(f,'a');
if newf, fprintf(fid,'tetherDeg,Hs,Tp,floatVol,cGen,P1_W,pull1_N,foam1_pct,swing1_m,P4_W,pull4_N,foam4_pct,swing4_m,J1_N,J2_N,J3_N\n'); end
fprintf(fid,'%d,%.2f,%.2f,%.4f,%g,%.2f,%.1f,%.1f,%.3f,%.2f,%.1f,%.1f,%.3f,%.0f,%.0f,%.0f\n', th, waves.height, waves.period, FLOAT_VOL, C_GEN, R(1,[1 2 5 6]), R(2,[1 2 5 6]), J(:,2));
fclose(fid);
