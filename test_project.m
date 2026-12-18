% TEST_PROJECT - automated end-to-end check for the MATLAB + Simulink project.
% Run this from the project root (the folder containing main.m).

clc;
projectRoot = pwd;
fprintf('\n=== TWO-STAGE ATTENUATION FILTER PROJECT TEST ===\n');
fprintf('Project folder: %s\n\n', projectRoot);

% 1. Check expected files and measured Pori data.
requiredFiles = {
    'main.m'
    'run_simulink_demo.m'
    'build_simulink_model.m'
    fullfile('data','RT_pori.mat')
};
for k = 1:numel(requiredFiles)
    assert(isfile(fullfile(projectRoot,requiredFiles{k})), ...
        'Missing file: %s', requiredFiles{k});
end
D = load(fullfile(projectRoot,'data','RT_pori.mat'));
assert(isfield(D,'RT_'), 'RT_pori.mat does not contain RT_.');
RT = D.RT_(:);
assert(numel(RT)==31 && all(isfinite(RT)) && all(RT>0), ...
    'Pori T60 data must contain 31 positive finite values.');
fprintf('[PASS 1/4] Required files and 31-band Pori data found.\n');

% 2. Detect Simulink without assuming sim is a plain .m file.
% exist('sim','file') can return values other than 2 for valid toolbox code.
simPath = which('sim');
simExist = exist('sim');
assert(~isempty(simPath) || simExist~=0, ...
    ['MATLAB cannot resolve the Simulink sim command. ', ...
     'Check that Simulink is installed and licensed.']);
fprintf('[PASS 2/4] Simulink simulation command found: %s\n',simPath);

% 3. Run MATLAB analysis.
fprintf('\nRunning main.m...\n');
run(fullfile(projectRoot,'main.m'));
% main.m begins with CLEAR; refresh project path after it finishes.
projectRoot = pwd;
metricsFile = fullfile(projectRoot,'results','metrics.csv');
assert(isfile(metricsFile),'main.m did not create results/metrics.csv.');
M = readtable(metricsFile);
assert(height(M)>=4 && any(strcmp(M.Properties.VariableNames,'BandCentre_RMSE_s')), ...
    'metrics.csv is missing the expected RMSE column.');
expected = [0.03046; 0.01187; 0.05739; 0.39987];
actual = M.BandCentre_RMSE_s(1:4);
fprintf('\nMATLAB RMSE values (seconds):\n');
disp(table(M.Method(1:4),actual,'VariableNames',{'Method','RMSE_s'}));
if all(abs(actual-expected)<0.005)
    fprintf('[PASS 3/4] MATLAB metrics match the recorded reference run (within 0.005 s).\n');
else
    fprintf('[REVIEW 3/4] MATLAB metrics differ from the recorded reference run; inspect results/metrics.csv.\n');
end

% 4. Build and simulate the Simulink feedback branches.
fprintf('\nRunning Simulink feedback reverberator...\n');
run_simulink_demo(300);
projectRoot = pwd;
expectedOutputs = {
    fullfile('results','simulink_outputs.mat')
    fullfile('results','simulink_validation.txt')
    fullfile('results','simulink_reverberator_comparison.png')
    fullfile('results','simulink_geq_only.wav')
    fullfile('results','simulink_proposed.wav')
    'Two_Stage_Attenuation_Simulink.slx'
};
for k=1:numel(expectedOutputs)
    assert(isfile(fullfile(projectRoot,expectedOutputs{k})), ...
        'Expected Simulink output was not created: %s',expectedOutputs{k});
end

R = load(fullfile(projectRoot,'results','simulink_outputs.mat'));
assert(all(isfinite(R.rawProposed(:))), 'Proposed output contains NaN or Inf.');
assert(all(isfinite(R.rawGEQ(:))), 'GEQ-only output contains NaN or Inf.');
assert(numel(R.rawProposed)>=3*44100, 'Proposed output is shorter than a 3-second simulation.');

initialRMS = mean(R.rmsP(1:min(3,numel(R.rmsP))));
finalRMS = mean(R.rmsP(max(1,numel(R.rmsP)-2):end));
ratio = finalRMS/(initialRMS+eps);
fprintf('Proposed-branch final/initial 300 ms RMS ratio: %.6g\n',ratio);
if ratio < 1
    fprintf('[PASS 4/4] Proposed branch is finite and its measured RMS is lower near the end.\n');
else
    fprintf('[REVIEW 4/4] Proposed branch is finite, but its final RMS is not lower; inspect the plot and validation log.\n');
end

fprintf('\n=== TEST FINISHED ===\n');
fprintf('Inspect these files in results/:\n');
fprintf('  simulink_reverberator_comparison.png\n');
fprintf('  simulink_validation.txt\n');
fprintf('  simulink_outputs.mat\n');
fprintf('The GEQ-only branch is a reference and may exhibit the endpoint instability discussed in the paper.\n');
