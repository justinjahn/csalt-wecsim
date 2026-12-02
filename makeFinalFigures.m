% makeFinalFigures.m - design review figures from FINAL runs (SwingCase, team tile spec 12/2, fixed wave seed)
root = fullfile(getenv('HOME'),'Documents','csalt-wecsim'); sc = fullfile(root,'SwingCase'); out = fullfile(root,'results');
teal = [0.06 0.46 0.43]; rust = [0.76 0.31 0.18]; gray = [0.6 0.6 0.6]; sand = [0.85 0.65 0.13];
set(groot,'defaultAxesFontSize',12)
C_GEN = 80; Wc = 22.5*9.81; Bmax = 1025*9.81*0.762^2*0.1107; lim = Bmax/2 - Wc;   % ~103 N allowable pull at 50%
files = {'runFINAL_Hs1.0_output.mat','runFINAL_Hs1.6_output.mat'}; lab = {'Typical (Hs 1.0 m)','Rough (Hs 1.6 m)'};
P = zeros(2,2); PL = zeros(2,2); J = zeros(2,3);
for c = 1:2
    S = load(fullfile(sc,files{c})); o = S.output; t = o.bodies(1).time; k = t > 100;
    cb = [1 4];
    for m = 1:2
        u = o.bodies(cb(m)).velocity(:,3); F = C_GEN*u.*(u>0);
        P(c,m) = mean(C_GEN*u(k).^2.*(u(k)>0)); PL(c,m) = max(F(k));
        if c == 2, Fr{m} = F; tr = t; kr = k; end
    end
    for j = 1:3, J(c,j) = max(vecnorm(o.ptos(j).forceConstraint(k,1:3),2,2)); end
    if c == 2, orough = o; end
end

%% Fig 1: rough seas - both corners, tether pull and foam submerged
figure('Color','w','Position',[100 100 1200 600]);
subplot(2,1,1)
plot(tr(kr),Fr{1}(kr),'Color',teal,'LineWidth',1); hold on; plot(tr(kr),Fr{2}(kr),'Color',sand,'LineWidth',1)
yline(lim,'--',sprintf('50%% foam limit (%.0f N)',lim),'Color',rust,'LineWidth',1.5,'LabelHorizontalAlignment','left');
ylabel('Tether pull (N)'); grid on; ylim([0 160]); legend('Corner tile 1','Corner tile 4','Location','northeastoutside')
title(sprintf('Rough seas (Hs 1.6 m): %.1f W per span, peak pull %.0f N',sum(P(2,:)),max(PL(2,:))))
subplot(2,1,2)
plot(tr(kr),(Wc+Fr{1}(kr))/Bmax*100,'Color',teal,'LineWidth',1); hold on; plot(tr(kr),(Wc+Fr{2}(kr))/Bmax*100,'Color',sand,'LineWidth',1)
yline(50,'--','Team limit 50%','Color',rust,'LineWidth',1.5,'LabelHorizontalAlignment','left');
yline(Wc/Bmax*100,':',sprintf('At rest %.0f%%',Wc/Bmax*100),'Color',gray,'LineWidth',1.2,'LabelHorizontalAlignment','left');
ylabel('Corner foam submerged (%)'); xlabel('Time (s)'); grid on; ylim([25 65]); legend('Corner tile 1','Corner tile 4','Location','northeastoutside')
exportgraphics(gcf,fullfile(out,'FINAL_fig1_corners_rough.png'),'Resolution',200)

%% Fig 2: power and peak pull by sea state
figure('Color','w','Position',[100 100 1200 450]);
subplot(1,2,1); sp = sum(P,2)'; b = bar(1:2,sp,'FaceColor',teal); grid on; ylim([0 30])
text(b.XEndPoints,b.YEndPoints+1,compose('%.1f W (~%.0f W elec.)',sp',0.7*sp'),'HorizontalAlignment','center')
set(gca,'XTick',1:2,'XTickLabel',lab); ylabel('Span power, 2 corners (W)'); title('Power per 4-tile span')
subplot(1,2,2); pk = max(PL,[],2)'; b = bar(1:2,pk,'FaceColor',teal); hold on; grid on; ylim([0 160])
yline(lim,'--',sprintf('50%% foam limit %.0f N',lim),'Color',rust,'LineWidth',1.5,'LabelHorizontalAlignment','left');
text(b.XEndPoints,b.YEndPoints+5,compose('%.0f N',pk'),'HorizontalAlignment','center')
set(gca,'XTick',1:2,'XTickLabel',lab); ylabel('Peak tether pull per corner (N)'); title('Tether pull vs buoyancy limit')
exportgraphics(gcf,fullfile(out,'FINAL_fig2_power_pull.png'),'Resolution',200)

%% Fig 3: link-bar forces
figure('Color','w','Position',[100 100 900 450]);
b = bar(1:3,J'); b(1).FaceColor = gray; b(2).FaceColor = teal; hold on; grid on; ylim([0 110])
for i = 1:2, text(b(i).XEndPoints,b(i).YEndPoints+3,compose('%.0f N',b(i).YData'),'HorizontalAlignment','center'); end
set(gca,'XTick',1:3,'XTickLabel',{'Joint 1 (tile 1-2)','Joint 2 (tile 2-3)','Joint 3 (tile 3-4)'})
ylabel('Peak link-bar force (N)'); legend(lab,'Location','northeast'); title('Link-bar design loads')
exportgraphics(gcf,fullfile(out,'FINAL_fig3_link_loads.png'),'Resolution',200)

%% Fig 4: motion in rough seas
o = orough; t = o.bodies(1).time; k = t > 100;
figure('Color','w','Position',[100 100 1200 600]);
subplot(2,1,1)
plot(t(k),o.wave.elevation(k),'Color',gray); hold on
plot(t(k),o.bodies(1).position(k,3)-o.bodies(1).position(1,3),'Color',teal,'LineWidth',1.2)
ylabel('Height (m)'); grid on; legend('Wave surface','Corner tile heave','Location','northeastoutside'); title('Corner tile rides the waves (heave drives the spool)')
subplot(2,1,2)
x = o.bodies(1).position(:,1)-o.bodies(1).position(1,1);
plot(t(k),x(k),'Color',teal,'LineWidth',1.2); grid on
ylabel('Forward/back drift (m)'); xlabel('Time (s)'); title(sprintf('Span drift with the waves: %.1f m range',max(x(k))-min(x(k))))
exportgraphics(gcf,fullfile(out,'FINAL_fig4_motion_rough.png'),'Resolution',200)

%% Fig 5: anchor load - operating vs 100-year cyclone (hand calc)
vals = [max(PL(:)) 450 4000 13000];
labs = {'Operating: rough seas (Hs 1.6 m)','Survival: tile rides the storm','Survival: held under (Hs 8 m)','Survival: held under (15 m wave)'};
figure('Color','w','Position',[100 100 1100 420]);
b = barh(1:4,vals,'FaceColor','flat'); b.CData = [teal; sand; rust; rust]; hold on; grid on
set(gca,'XScale','log','YTick',1:4,'YTickLabel',labs,'YDir','reverse'); xlim([50 40000])
xline(6000,'--','Smallest helical anchor 6 kN','Color',[0.2 0.2 0.2],'LineWidth',1.5,'LabelVerticalAlignment','bottom');
text(vals*1.15,1:4,{sprintf('%.0f N',vals(1)),'~450 N','~4 kN','~13 kN'})
xlabel('Anchor pull (N, log scale)'); title('Anchor load: operating vs 100-year cyclone wave')
exportgraphics(gcf,fullfile(out,'FINAL_fig5_anchor_loads.png'),'Resolution',200)
disp('Saved FINAL_fig1-5 to results/')