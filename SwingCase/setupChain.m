% setupChain.m - tile1.nc, tile2.nc ... -> ONE hydroData/chain.h5 (body1, body2, ...)
% Run in MATLAB from the ChainCase folder after python3.12 chain.py
tileParams;
[~,~] = mkdir(fullfile(pwd,'hydroData'));
[~,~] = mkdir(fullfile(pwd,'geometry'));
delete('*.h5');
clear hydro
for i = 1:NT
    x = (i-1)*(L+GAP);
    if i == 1, m = MASS_CORNER; h = H_CORNER; else, m = MASS; h = H; end
    draft = m/(rho*L*L);
    hi = readCAPYTAINE(struct(), sprintf('tile%d.nc', i));   % read each tile separately
    V = L*L*draft; zb = -draft/2;
    hi.Vo = V; hi.cg = [x;0;0]; hi.cb = [x;0;zb];
    K = zeros(6); K(3,3) = rho*g*L^2; K(4,4) = rho*g*(L^4/12 + V*zb); K(5,5) = K(4,4);
    hi.Khs = K/(rho*g);                                      % WEC-Sim stores Khs/(rho*g)
    hi = orderfields(hi);
    if i == 1, hydro = hi; else, hydro(i) = hi; end
    writeBoxSTL(fullfile(pwd,'geometry',sprintf('tile%d.stl',i)), L, h, x, -draft, 0.05);
    fprintf('Tile %d: x = %.3f m, mass %.1f kg, draft %.2f cm, reserve buoyancy %.0f N\n', ...
            i, x, m, draft*100, rho*g*L*L*h - m*g);
end
hydro = combineBEM(hydro);
hydro = radiationIRF(hydro, [], [], [], [], []);
hydro = excitationIRF(hydro, [], [], [], [], []);
writeBEMIOH5(hydro);
f = dir('*.h5');
movefile(f(1).name, fullfile(pwd,'hydroData','chain.h5'), 'f');
disp('Ready: hydroData/chain.h5 with all bodies')

function writeBoxSTL(fname, L, H, x0, z0, ds)
a = L/2;
faces = { [x0-a -a z0],   [0 L 0], [L 0 0];
          [x0-a -a z0+H], [L 0 0], [0 L 0];
          [x0-a -a z0],   [0 0 H], [0 L 0];
          [x0+a -a z0],   [0 L 0], [0 0 H];
          [x0-a -a z0],   [L 0 0], [0 0 H];
          [x0-a  a z0],   [0 0 H], [L 0 0] };
fid = fopen(fname,'w'); fprintf(fid,'solid tile\n');
for k = 1:size(faces,1)
    o = faces{k,1}; u = faces{k,2}; w = faces{k,3};
    nu = max(1, ceil(norm(u)/ds)); nw = max(1, ceil(norm(w)/ds));
    nrm = cross(u,w); nrm = nrm/norm(nrm);
    for i = 0:nu-1
        for j = 0:nw-1
            p00 = o + (i/nu)*u + (j/nw)*w;         p10 = o + ((i+1)/nu)*u + (j/nw)*w;
            p11 = o + ((i+1)/nu)*u + ((j+1)/nw)*w; p01 = o + (i/nu)*u + ((j+1)/nw)*w;
            tri = {p00,p10,p11; p00,p11,p01};
            for t = 1:2
                fprintf(fid,' facet normal %g %g %g\n  outer loop\n', nrm);
                fprintf(fid,'   vertex %.6f %.6f %.6f\n', tri{t,1}, tri{t,2}, tri{t,3});
                fprintf(fid,'  endloop\n endfacet\n');
            end
        end
    end
end
fprintf(fid,'endsolid tile\n'); fclose(fid);
end
