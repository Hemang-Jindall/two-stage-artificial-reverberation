% Sweep the low-shelf crossover used by the proposed two-stage filter.
% This is a diagnostic experiment; it does not alter the paper's 300 Hz setting.
clear; close all; clc;
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(projectRoot,'src')));
S = load(fullfile(projectRoot,'data','RT_pori.mat'));
RT = S.RT_(:);
fs = 44100;
delaySamples = round(0.100*fs);
centres = 1000*2.^((-17:13)/3);

% Include the paper's 300 Hz example and a wider range for the Pori profile.
shelfFrequencies = [100 150 200 300 500 750 1000 1500 2000 3000 4000 6000];
rmse = zeros(numel(shelfFrequencies),1);
maxAbs = zeros(numel(shelfFrequencies),1);

for k = 1:numel(shelfFrequencies)
    [H,w,targetDb,~,~,~] = twoFilters(RT,delaySamples,fs,'shelf',shelfFrequencies(k));
    magDb = 20*log10(max(abs(H(:)),1e-14));
    targetT60 = -60*delaySamples./(fs*targetDb(:));
    estimatedT60 = -60*delaySamples./(fs*magDb);
    estAtCentres = interp1(w(:),estimatedT60,centres,'linear','extrap');
    targetAtCentres = interp1(w(:),targetT60,centres,'linear','extrap');
    err = estAtCentres(:)-targetAtCentres(:);
    rmse(k) = sqrt(mean(err.^2,'omitnan'));
    maxAbs(k) = max(abs(err),[],'omitnan');
end

T = table(shelfFrequencies(:),rmse,maxAbs, ...
    'VariableNames',{'ShelfCrossover_Hz','BandCentre_RMSE_s','BandCentre_MaxAbsError_s'});
resultsDir = fullfile(projectRoot,'results');
if ~exist(resultsDir,'dir'), mkdir(resultsDir); end
writetable(T,fullfile(resultsDir,'shelf_crossover_sweep.csv'));
disp(T);

figure('Name','Shelf crossover diagnostic');
semilogx(shelfFrequencies,rmse,'o-','LineWidth',1.5);
grid on; xlabel('Low-shelf crossover (Hz)'); ylabel('Band-centre T_{60} RMSE (s)');
title('Proposed two-stage filter: crossover sensitivity');
exportgraphics(gcf,fullfile(resultsDir,'shelf_crossover_sweep.png'),'Resolution',300);
