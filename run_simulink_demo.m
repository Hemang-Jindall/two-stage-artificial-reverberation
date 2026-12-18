function run_simulink_demo(shelfFc)
% RUN_SIMULINK_DEMO Build and run the Simulink feedback reverberator.
% The GEQ-only branch is expected to approach instability at DC/Nyquist;
% the proposed low-shelf + GEQ branch is designed to avoid that endpoint problem.
if nargin < 1 || isempty(shelfFc), shelfFc = 300; end
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(projectRoot,'src')));
oldFolder = pwd;
cleanup = onCleanup(@() cd(oldFolder));
cd(projectRoot);

fs = 44100;
stopTime = 3.0;
delaySamples = round(0.100*fs);

% Add two zero samples beyond StopTime so the From Workspace block never
% requests data past the supplied time vector at the simulation endpoint.
nSamples = round(stopTime*fs) + 3;
impulse = zeros(nSamples,1);
impulse(1) = 1;
timeVector = (0:nSamples-1)'/fs;
impulseInput = timeseries(impulse,timeVector);
assignin('base','impulseInput',impulseInput);

build_simulink_model(shelfFc);
modelFile = fullfile(projectRoot,'Two_Stage_Attenuation_Simulink.slx');
load_system(modelFile);
simOut = sim('Two_Stage_Attenuation_Simulink','StopTime',num2str(stopTime));

yG = get_timeseries(simOut,'y_geq');
yP = get_timeseries(simOut,'y_proposed');
xG = yG.Data(:);
xP = yP.Data(:);
tG = yG.Time(:);
tP = yP.Time(:);
n = min([numel(xG),numel(xP),numel(tG),numel(tP)]);
xG = xG(1:n); xP = xP(1:n);
t = tG(1:n);

resultsDir = fullfile(projectRoot,'results');
if ~exist(resultsDir,'dir'), mkdir(resultsDir); end

% Fixed-window RMS envelopes make decay and growth easy to compare.
win = round(0.100*fs);
nWin = floor(n/win);
rmsG = zeros(nWin,1); rmsP = zeros(nWin,1); envTime = zeros(nWin,1);
for k = 1:nWin
    idx = (k-1)*win + (1:win);
    rmsG(k) = sqrt(mean(xG(idx).^2));
    rmsP(k) = sqrt(mean(xP(idx).^2));
    envTime(k) = mean(t(idx));
end

fig = figure('Name','Simulink feedback reverberator validation','Color','w');
subplot(3,1,1);
plot(t,xG,'Color',[0.80 0.25 0.20]); grid on; xlim([0 stopTime]);
title('GEQ-only reference branch'); xlabel('Time (s)'); ylabel('Amplitude');
subplot(3,1,2);
plot(t,xP,'Color',[0.10 0.35 0.75]); grid on; xlim([0 stopTime]);
title('Proposed low-shelf + GEQ branch'); xlabel('Time (s)'); ylabel('Amplitude');
subplot(3,1,3);
semilogy(envTime,max(rmsG,1e-14),'Color',[0.80 0.25 0.20],'LineWidth',1.2); hold on;
semilogy(envTime,max(rmsP,1e-14),'Color',[0.10 0.35 0.75],'LineWidth',1.2);
grid on; xlim([0 stopTime]);
title('100 ms RMS envelope'); xlabel('Time (s)'); ylabel('RMS amplitude');
legend('GEQ-only','Proposed two-stage','Location','best');
exportgraphics(fig,fullfile(resultsDir,'simulink_reverberator_comparison.png'),'Resolution',300);

% Preserve raw signals for analysis. Normalize only the listening copies.
rawGEQ = xG; rawProposed = xP;
audioGEQ = rawGEQ/(max(abs(rawGEQ))+eps);
audioProposed = rawProposed/(max(abs(rawProposed))+eps);
audiowrite(fullfile(resultsDir,'simulink_geq_only.wav'),audioGEQ,fs);
audiowrite(fullfile(resultsDir,'simulink_proposed.wav'),audioProposed,fs);
save(fullfile(resultsDir,'simulink_outputs.mat'), ...
    'rawGEQ','rawProposed','audioGEQ','audioProposed','t','rmsG','rmsP','envTime','fs','shelfFc','delaySamples');

firstRms = mean(rmsP(1:min(3,nWin)));
lastRms = mean(rmsP(max(1,nWin-2):nWin));
peakG = max(abs(rawGEQ));
peakP = max(abs(rawProposed));
fid = fopen(fullfile(resultsDir,'simulink_validation.txt'),'w');
fprintf(fid,'Simulink feedback reverberator run\n');
fprintf(fid,'Sampling rate: %.0f Hz\nDelay: %d samples (%.3f s)\nShelf crossover: %.0f Hz\n', ...
    fs,delaySamples,delaySamples/fs,shelfFc);
fprintf(fid,'GEQ-only peak absolute amplitude: %.9g\n',peakG);
fprintf(fid,'Proposed peak absolute amplitude: %.9g\n',peakP);
fprintf(fid,'Proposed first 300 ms RMS mean: %.9g\n',firstRms);
fprintf(fid,'Proposed final 300 ms RMS mean: %.9g\n',lastRms);
fprintf(fid,'Proposed final/initial RMS ratio: %.9g\n',lastRms/(firstRms+eps));
fprintf(fid,'Note: GEQ-only endpoint instability is the comparison problem discussed in the paper.\n');
fprintf(fid,'The two-stage branch should remain bounded and decay.\n');
fclose(fid);

fprintf('\nSimulink simulation completed.\n');
fprintf('GEQ-only peak = %.6g | proposed peak = %.6g\n',peakG,peakP);
fprintf('Proposed RMS (first 300 ms) = %.6g | final 300 ms = %.6g\n',firstRms,lastRms);
fprintf('Saved full output traces, figure, and WAV files in results/.\n');
end

function ts = get_timeseries(simOut,name)
try
    value = simOut.get(name);
catch
    value = simOut.(name);
end
if isa(value,'timeseries')
    ts = value;
elseif isa(value,'Simulink.SimulationData.Signal')
    ts = value.Values;
else
    error('Expected a timeseries output named %s, but received %s.',name,class(value));
end
end
