function design = design_simulink_sections(RT,fs,dL,shelfFc)
% Return the individual biquad coefficients for the Simulink model.
% The coefficient design follows twoFilters.m and the authors' acge3.m.
RT = RT(:);
Nfreq = 2^9;
w = [logspace(log10(1),log10(fs/2-1),Nfreq-1),fs/2];
fc = 10^3*(2.^((-17:13)/3));
ind = zeros(numel(RT),1);
for k=1:numel(fc)
    [~,ind(k)] = min(abs(w-fc(k)));
end
% Convert T60 to the attenuation required over ONE feedback-loop delay.
% The loop gain is the per-second decay gain raised to delay/fs.
gdB = -60./RT;
gains = 10.^(gdB/20);
gLinDelay = gains.^(dL/fs);
gdBDelay = 20*log10(gLinDelay);

targetDb = zeros(Nfreq,1);
targetDb(ind(1):ind(end)) = interp1(fc,gdBDelay(:),w(ind(1):ind(end)),'linear');
targetDb = interp1(w(ind(1):ind(end)),targetDb(ind(1):ind(end)),w,'nearest','extrap').';
targetLinear = 10.^(targetDb/20);

% GEQ-only comparison branch.
[nG,dG] = acge3(targetDb(ind),0,fs);
design.geq.num = nG;
design.geq.den = dG;

% Proposed two-stage branch: low shelf first, then residual GEQ.
GL = targetLinear(1);
GH = targetLinear(end);
[bShelf,aShelf] = low_shelf(shelfFc,fs,GL,GH);
Hshelf = freq_response(bShelf,aShelf,2*pi*w(:)/fs);
residualDb = targetDb - 20*log10(max(abs(Hshelf(:)),1e-14));
[nP,dP] = acge3(residualDb(ind),0,fs);
design.proposed.num = nP;
design.proposed.den = dP;
design.shelf.num = bShelf;
design.shelf.den = aShelf;
end
