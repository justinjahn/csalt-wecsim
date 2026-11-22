% setupTile.m - tile.nc -> WEC-Sim hydro data + fine STL for nonlinear buoyancy
% Run in MATLAB from ~/Documents/TileCase after python3.12 tile.py

tileParams;
draft = MASS/(rho*L*L);

[~,~] = mkdir(fullfile(pwd,'hydroData'));
[~,~] = mkdir(fullfile(pwd,'geometry'));
delete('*.h5');

%% 1. Read Capytaine output, build impulse response functions
hydro = struct();
hydro = readCAPYTAINE(hydro, 'tile.nc');
hydro = radiationIRF(hydro, [], [], [], [], []);
hydro = excitationIRF(hydro, [], [], [], [], []);

%% 2. Linear hydrostatics by hand (used for equilibrium mass / reference)
V = L*L*draft; Iwp = L^4/12; zb = -draft/2;
hydro.Vo = V;  hydro.cg = [0;0;0];  hydro.cb = [0;0;zb];
K = zeros(6); K(3,3) = rho*g*L^2; K(4,4) = rho*g*(Iwp + V*zb); K(5,5) = K(4,4);
hydro.Khs = K/(rho*g);                  % WEC-Sim stores Khs / (rho*g)

writeBEMIOH5(hydro);
f = dir('*.h5');
movefile(f(1).name, fullfile(pwd,'hydroData','tile.h5'), 'f');

%% 3. Fine STL of the REAL tile (full thickness) for nonlinear buoyancy
% bottom at -draft, top at H - draft; ~2.5 cm triangles
writeBoxSTL(fullfile(pwd,'geometry','tile.stl'), L, H, -draft, 0.025);

Fres = rho*g*L*L*H - MASS*g;
fprintf(['Draft %.2f cm, freeboard %.2f cm, mass %.2f kg\n' ...
         'Reserve buoyancy (max tether pull before sinking): %.0f N\n'], ...
        draft*100, (H-draft)*100, MASS, Fres);
disp('Ready: hydroData/tile.h5 and geometry/tile.stl')

%% ---- local function ----
function writeBoxSTL(fname, L, H, z0, ds)
a = L/2; z1 = z0 + H;
faces = { [-a -a z0], [0 L 0], [L 0 0];    % bottom (-z)
          [-a -a z1], [L 0 0], [0 L 0];    % top (+z)
          [-a -a z0], [0 0 H], [0 L 0];    % -x
          [ a -a z0], [0 L 0], [0 0 H];    % +x
          [-a -a z0], [L 0 0], [0 0 H];    % -y
          [-a  a z0], [0 0 H], [L 0 0] };  % +y
fid = fopen(fname,'w'); fprintf(fid,'solid tile\n');
for k = 1:size(faces,1)
    o = faces{k,1}; u = faces{k,2}; w = faces{k,3};
    nu = max(1, ceil(norm(u)/ds)); nw = max(1, ceil(norm(w)/ds));
    nrm = cross(u,w); nrm = nrm/norm(nrm);
    for i = 0:nu-1
        for j = 0:nw-1
            p00 = o + (i/nu)*u + (j/nw)*w;     p10 = o + ((i+1)/nu)*u + (j/nw)*w;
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
