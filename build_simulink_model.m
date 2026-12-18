function build_simulink_model(shelfFc)
% BUILD_SIMULINK_MODEL Build the paper's single-loop feedback comparison in Simulink.
% The transfer function is H(z) = 1 / (1 - H_att(z) z^-m).
% One branch uses GEQ-only attenuation; the other uses low-shelf + 31-band GEQ.
if nargin < 1 || isempty(shelfFc), shelfFc = 300; end
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(projectRoot,'src')));

S = load(fullfile(projectRoot,'data','RT_pori.mat'));
RT = S.RT_(:);
fs = 44100;
delaySamples = round(0.100*fs);
stopTime = 3.0;

design = design_simulink_sections(RT,fs,delaySamples,shelfFc);
model = 'Two_Stage_Attenuation_Simulink';
if bdIsLoaded(model), close_system(model,0); end
new_system(model);
open_system(model);

set_param(model, ...
    'Solver','FixedStepDiscrete', ...
    'FixedStep',num2str(1/fs,16), ...
    'StopTime',num2str(stopTime,16), ...
    'SaveTime','on', ...
    'TimeSaveName','tout', ...
    'ReturnWorkspaceOutputs','on');

% Use a workspace impulse. The runner supplies one extra zero sample past StopTime
% and enables interpolation to avoid end-of-data extrapolation errors.
add_block('simulink/Sources/From Workspace',[model '/Impulse Input'], ...
    'VariableName','impulseInput','Interpolate','on', ...
    'Position',[40 180 115 220]);

geqPath = [model '/GEQ-only reverberator'];
propPath = [model '/Proposed two-stage reverberator'];
add_reverb_subsystem(geqPath,design.geq,[],delaySamples,[180 80 470 250], ...
    'GEQ-only reference branch');
add_reverb_subsystem(propPath,design.proposed,design.shelf,delaySamples,[180 330 470 520], ...
    'Proposed low-shelf plus GEQ branch');

scopePath = [model '/Output comparison'];
add_block('simulink/Sinks/Scope',scopePath, ...
    'NumInputPorts','2','Position',[760 180 800 240]);
% Disable the Scope viewer's small default history cap. The two To Workspace
% blocks below also retain the complete 3-second traces for offline plotting.
set_param(scopePath,'DataLoggingLimitDataPoints','off');

add_block('simulink/Sinks/To Workspace',[model '/Save GEQ output'], ...
    'VariableName','y_geq','SaveFormat','Timeseries', ...
    'Position',[590 100 690 130]);
add_block('simulink/Sinks/To Workspace',[model '/Save proposed output'], ...
    'VariableName','y_proposed','SaveFormat','Timeseries', ...
    'Position',[590 380 690 410]);

add_line(model,'Impulse Input/1','GEQ-only reverberator/1','autorouting','on');
add_line(model,'Impulse Input/1','Proposed two-stage reverberator/1','autorouting','on');
add_line(model,'GEQ-only reverberator/1','Output comparison/1','autorouting','on');
add_line(model,'Proposed two-stage reverberator/1','Output comparison/2','autorouting','on');
add_line(model,'GEQ-only reverberator/1','Save GEQ output/1','autorouting','on');
add_line(model,'Proposed two-stage reverberator/1','Save proposed output/1','autorouting','on');

set_param(model,'ZoomFactor','FitSystem');
save_system(model,fullfile(projectRoot,[model '.slx']));
fprintf('Created %s.slx\n',model);
fprintf('fs = %.0f Hz | loop delay = %d samples (%.3f s) | shelf crossover = %.0f Hz\n', ...
    fs,delaySamples,delaySamples/fs,shelfFc);
end

function add_reverb_subsystem(path,geqSections,shelfSection,delaySamples,pos,label)
add_block('simulink/Ports & Subsystems/Subsystem',path,'Position',pos);
delete_block([path '/In1']);
delete_block([path '/Out1']);
add_block('simulink/Ports & Subsystems/In1',[path '/Input'], ...
    'Position',[25 155 55 175]);
add_block('simulink/Ports & Subsystems/Out1',[path '/Output'], ...
    'Position',[80 250 110 270]);
add_block('simulink/Math Operations/Sum',[path '/Feedback Sum'], ...
    'Inputs','++','Position',[80 145 105 185]);
add_block('simulink/Discrete/Delay',[path '/Feedback Delay'], ...
    'DelayLength',num2str(delaySamples),'InitialCondition','0', ...
    'Position',[135 470 205 510]);

% The feedback signal passes through H_att(z), then the m-sample delay.
% For the proposed branch H_att = H_I * H_II (low shelf followed by GEQ).
last = 'Feedback Sum';
if ~isempty(shelfSection)
    shelfName = 'Low-shelf pre-filter';
    add_discrete_section(path,shelfName,shelfSection.num,shelfSection.den, ...
        [230 35 330 75]);
    add_line(path,[last '/1'],[shelfName '/1'],'autorouting','on');
    last = shelfName;
end

nSections = size(geqSections.num,2);
for k = 1:nSections
    row = floor((k-1)/8);
    idx = mod(k-1,8);
    if mod(row,2)==0, col = idx; else, col = 7-idx; end
    x = 230 + col*120;
    y = 110 + row*90;
    blockName = sprintf('GEQ band %02d',k);
    add_discrete_section(path,blockName, ...
        geqSections.num(:,k),geqSections.den(:,k),[x y x+100 y+40]);
    add_line(path,[last '/1'],[blockName '/1'],'autorouting','on');
    last = blockName;
end

% The summing-junction output is the system output and also drives the feedback path.
add_line(path,'Input/1','Feedback Sum/1','autorouting','on');
add_line(path,[last '/1'],'Feedback Delay/1','autorouting','on');
add_line(path,'Feedback Delay/1','Feedback Sum/2','autorouting','on');
add_line(path,'Feedback Sum/1','Output/1','autorouting','on');
set_param(path,'Description',label);
end

function add_discrete_section(parent,name,num,den,pos)
block = [parent '/' name];
add_block('simulink/Discrete/Discrete Transfer Fcn',block,'Position',pos);
set_param(block,'Numerator',mat2str(num(:).',16), ...
    'Denominator',mat2str(den(:).',16),'SampleTime','-1');
end
