clear; close all; clc;
projectRoot=fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(projectRoot,'src')));
resultsDir=fullfile(projectRoot,'results');
if ~exist(resultsDir,'dir'), mkdir(resultsDir); end
fs=44100;
delaySeconds=0.100;
delaySamples=round(delaySeconds*fs);
shelfFc=300;

if isfile(fullfile(projectRoot,'data','RT_pori.mat'))
    S=load(fullfile(projectRoot,'data','RT_pori.mat'));
    RT=S.RT_(:);
    fprintf('Using the authors'' measured Pori concert-hall T60 profile.\n');
else
    fc=1000*2.^((-17:13)/3);
    RT=2.6-2.0*(log2(fc/min(fc))/log2(max(fc)/min(fc)));
    RT=max(RT,0.167);
    warning('RT_pori.mat not found; using a synthetic profile.');
end

fprintf('Two-stage attenuation-filter reproduction\n');
fprintf('fs = %.0f Hz | delay = %.3f s | samples = %d\n',fs,delaySeconds,delaySamples);
fprintf('T60 bands = %d\n',numel(RT));

out=design_filter_bank(RT,delaySamples,fs,shelfFc);
plot_filter_comparison(out,fs);

figure('Name','Pori concert-hall T60 profile');
semilogx(1000*2.^((-17:13)/3),RT,'o-','LineWidth',1.4);
grid on; xlabel('Frequency (Hz)'); ylabel('T_{60} (s)');
title('Measured Pori concert-hall T_{60} profile');

fprintf('\nBand-centre T60 error summary (seconds):\n');
for k=1:numel(out)
    fprintf('%-27s RMSE %.5f | max abs %.5f\n',out(k).name,out(k).rmseT60,out(k).maxAbsT60);
end

% Paper-style Fig. 2 stage decomposition for the proposed filter.
p=out(4);
figure('Name','Two-stage filter: Pori T60 profile');
subplot(2,1,1);
semilogx(p.f,20*log10(max(abs(p.H1),1e-14)),'r','LineWidth',1.5); hold on;
semilogx(p.f,20*log10(max(abs(p.H2),1e-14)),'b','LineWidth',1.5);
grid on; xlim([1 fs/2]); xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
legend('H_I: low-shelf pre-filter','H_{II}: GEQ','Location','best');
title('First and second stages');
subplot(2,1,2);
semilogx(p.f,p.targetDb,'k','LineWidth',1.5); hold on;
semilogx(p.f,p.magDb,'r--','LineWidth',1.5);
grid on; xlim([1 fs/2]); xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
legend('Target','H_{att}=H_I H_{II}','Location','best');
title('Target and final attenuation response');

% Reproduce the IVN architecture from the authors' companion code.
if exist('vnsfiltG','file')==2
    lens=20*4*[79 83 89 97];
    x=[1 zeros(1,100)];
    dur=5; d=1; noseg=3;
    fprintf('\nGenerating four-branch interleaved velvet-noise reverberator...\n');
    yProposed=vnsfiltG(x,lens,RT,dur,d,noseg,fs,'shelf');
    yGEQ=vnsfiltG(x,lens,RT,dur,d,noseg,fs,'GEQ');
    yProposed=yProposed(:); yGEQ=yGEQ(:);
    yProposed=yProposed/(max(abs(yProposed))+eps);
    yGEQ=yGEQ/(max(abs(yGEQ))+eps);
    t=(0:numel(yProposed)-1)'/fs;
    figure('Name','IVN reverberator comparison');
    subplot(2,1,1); plot(t,yGEQ); xlim([0 3]); grid on;
    title('IVN reverberator with GEQ-only attenuation'); xlabel('Time (s)');
    subplot(2,1,2); plot(t,yProposed); xlim([0 3]); grid on;
    title('IVN reverberator with proposed two-stage attenuation'); xlabel('Time (s)');
    audiowrite(fullfile(resultsDir,'ivn_proposed.wav'),yProposed,fs);
    audiowrite(fullfile(resultsDir,'ivn_geq_only.wav'),yGEQ,fs);
end

% Save numerical outputs and publication-quality figures for the report.
save(fullfile(resultsDir,'filter_results.mat'),'out','RT','fs','delaySamples','shelfFc');
methodNames=string({out.name})';
rmse=[out.rmseT60]'; maxErr=[out.maxAbsT60]';
writetable(table(methodNames,rmse,maxErr,'VariableNames', ...
    {'Method','BandCentre_RMSE_s','BandCentre_MaxAbsError_s'}), ...
    fullfile(resultsDir,'metrics.csv'));
figs=findall(0,'Type','figure');
for k=1:numel(figs)
    exportgraphics(figs(k),fullfile(resultsDir,sprintf('figure_%02d.png',k)), ...
        'Resolution',300);
end
fprintf('\nFinished. Figures, metrics and audio have been saved in results/.\n');
