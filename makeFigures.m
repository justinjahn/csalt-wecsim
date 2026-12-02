% makeFigures.m - main design-review figures. Run from the repo root: makeFigures
root = fullfile(getenv('HOME'),'Documents','csalt-wecsim');
out  = fullfile(root,'results');
teal = [0.06 0.46 0.43]; rust = [0.76 0.31 0.18]; gray = [0.6 0.6 0.6]; sand = [0.85 0.65 0.13];
set(groot,'defaultAxesFontSize',12)

%% Fig 1: two-anchor span, vertical tethers (Run F90)
S = load(fullfile(root,'SpanCase','runF90_output.mat')); o = S.output;
t = o.ptos(1).time; k = t > 100; C_GEN = 80;
v1 = o.ptos(1).velocity(:,3);  F1 = abs(o.ptos(1).forceInternalMechanics(:,3)) .* (v1 > 0);
u4 = o.bodies(4).velocity(:,3); F4 = C_GEN*u4 .* (u4 > 0);
sub1 = (265 + F1)/642*100;  sub4 = (265 + F4)/642*100;
figure('Color','w','Position',[100 100 1200 600]);
subplot(2,1,1)
plot(t(k),F1(k),'Color',teal,'LineWidth',1); hold on
plot(t(k),F4(k),'Color',sand,'LineWidth',1)
yline(56,'--','50% foam limit (56 N)','Color',rust,'LineWidth',1.5,'LabelHorizontalAlignment','left');
ylabel('Tether pull (N)'); grid on; ylim([0 140])
legend('Corner tile 1','Corner tile 4','Location','northeastoutside')
title('Two-anchor span, vertical tethers, rough seas (Hs 1.6 m): ~11 W per corner')
subplot(2,1,2)
plot(t(k),sub1(k),'Color',teal,'LineWidth',1); hold on
plot(t(k),sub4(k),'Color',sand,'LineWidth',1)
yline(50,'--','Team limit 50%','Color',rust,'LineWidth',1.5,'LabelHorizontalAlignment','left');
yline(41,':','At rest 41%','Color',gray,'LineWidth',1.2,'LabelHorizontalAlignment','left');
ylabel('Corner foam submerged (%)'); xlabel('Time (s)'); grid on; ylim([30 70])
legend('Corner tile 1','Corner tile 4','Location','northeastoutside')
exportgraphics(gcf,fullfile(out,'fig1_span_baseline.png'),'Resolution',200)

%% Fig 2: sea states (Runs A, B1, B2 - early tile estimate, trends)
lab = {'Calm (Hs 0.5 m)','Typical (Hs 1.0 m)','Rough (Hs 1.6 m)'};
pw = [2.4 5.3 11.5];  pull = [53 74 111];
figure('Color','w','Position',[100 100 1100 420]);
subplot(1,2,1); bar(1:3,pw,'FaceColor',teal); grid on; ylim([0 14])
set(gca,'XTick',1:3,'XTickLabel',lab); ylabel('Corner spool power (W)'); title('Power vs sea state')
text(1:3,pw+0.5,{'2.4 W','5.3 W','11.5 W'},'HorizontalAlignment','center')
subplot(1,2,2); bar(1:3,pull,'FaceColor',teal); hold on; grid on; ylim([0 140])
yline(118,'--','Buoyancy limit 118 N','Color',rust,'LineWidth',1.5,'LabelHorizontalAlignment','left');
set(gca,'XTick',1:3,'XTickLabel',lab); ylabel('Peak tether pull (N)'); title('Tether pull vs sea state')
text(1:3,pull+5,{'53 N','74 N','111 N'},'HorizontalAlignment','center')
sgtitle('Early tile estimate (Runs A, B1, B2): trends','FontSize',12,'Color',[0.4 0.4 0.4])
exportgraphics(gcf,fullfile(out,'fig2_sea_states.png'),'Resolution',200)

%% Fig 3: tether angle - rail model (Runs D/E) vs swinging tether (Runs F, tile 4)
ang = [90 60 45];
railP = [11.5 15.5 20.3];  swingP = [11.1 4.6 4.1];
railS = [0 59 110];        swingS = [0 53 48];
figure('Color','w','Position',[100 100 1200 450]);
subplot(1,2,1)
plot(ang,railP,'--o','Color',gray,'LineWidth',1.5,'MarkerFaceColor',gray); hold on
plot(ang,swingP,'-o','Color',teal,'LineWidth',2,'MarkerFaceColor',teal)
set(gca,'XDir','reverse','XTick',[45 60 90]); grid on; ylim([0 25])
xlabel('Tether angle from horizontal (deg)'); ylabel('Corner spool power (W)')
legend('Rail model (tile forced along tether)','Swinging tether (realistic)','Location','northwest')
title('Angling the tether cuts power ~60%')
subplot(1,2,2)
plot(ang,railS,'--o','Color',gray,'LineWidth',1.5,'MarkerFaceColor',gray); hold on
plot(ang,swingS,'-o','Color',teal,'LineWidth',2,'MarkerFaceColor',teal)
set(gca,'XDir','reverse','XTick',[45 60 90]); grid on; ylim([0 130])
xlabel('Tether angle from horizontal (deg)'); ylabel('Peak sideways pull on anchor (N)')
legend('Rail model','Swinging tether','Location','northwest')
title('...and adds sideways anchor load')
exportgraphics(gcf,fullfile(out,'fig3_tether_angle.png'),'Resolution',200)

%% Fig 4: link-bar loads (team tile spec, rough seas)
J = [206 197; 156 139; 89 72];
figure('Color','w','Position',[100 100 900 450]);
b = bar(1:3,J); b(1).FaceColor = gray; b(2).FaceColor = teal; hold on; grid on; ylim([0 240])
for i = 1:2
    text(b(i).XEndPoints, b(i).YEndPoints+6, string(b(i).YData)+" N",'HorizontalAlignment','center')
end
set(gca,'XTick',1:3,'XTickLabel',{'Joint 1 (tile 1-2)','Joint 2 (tile 2-3)','Joint 3 (tile 3-4)'})
ylabel('Peak link-bar force (N)'); legend('Single anchor (Run D)','Two anchors (Run F90)','Location','northeast')
title('Link-bar loads, rough seas: highest next to the corner')
exportgraphics(gcf,fullfile(out,'fig4_link_loads.png'),'Resolution',200)

%% Fig 5: anchor load - operating vs 100-year cyclone (hand calc)
vals = [106 450 4000 13000];
labs = {'Operating: rough seas (Hs 1.6 m)','Survival: tile rides the storm', ...
    'Survival: tile held under (Hs 8 m)','Survival: held under (15 m wave)'};
figure('Color','w','Position',[100 100 1100 420]);
b = barh(1:4,vals,'FaceColor','flat'); b.CData = [teal; sand; rust; rust]; hold on; grid on
set(gca,'XScale','log','YTick',1:4,'YTickLabel',labs,'YDir','reverse'); xlim([50 40000])
xline(6000,'--','Smallest helical anchor 6 kN','Color',[0.2 0.2 0.2],'LineWidth',1.5,'LabelVerticalAlignment','bottom');
text(vals*1.15,1:4,{'106 N','~450 N','~4 kN','~13 kN'})
xlabel('Anchor pull (N, log scale)'); title('Anchor load: operating vs 100-year cyclone wave')
exportgraphics(gcf,fullfile(out,'fig5_anchor_loads.png'),'Resolution',200)

disp('Saved fig1-fig5 to results/')