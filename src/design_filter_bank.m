function out = design_filter_bank(RT,dL,fs,shelfFc)
% Four methods from the paper, evaluated using the same target and GEQ.
methods={'geq','median','notch','shelf'};
names={'GEQ only','Median gain + GEQ','Median gain + notch + GEQ','Proposed two-stage'};
for k=1:4
    [H,w,target,h,H1,H2]=twoFilters(RT,dL,fs,methods{k},shelfFc);
    out(k).name=names{k};
    out(k).method=methods{k};
    out(k).H=H(:);
    out(k).f=w(:);
    out(k).targetDb=target(:);
    out(k).magDb=20*log10(max(abs(H(:)),1e-14));
    out(k).targetT60=-60*dL./(fs*target(:));
    out(k).t60=-60*dL./(fs*out(k).magDb);
    out(k).h=h(:);
    out(k).H1=H1(:);
    out(k).H2=H2(:);
    out(k).rmseT60=NaN;
    out(k).maxAbsT60=NaN;
end
% Compare T60 at the 31 one-third-octave centre frequencies.
fc=1000*2.^((-17:13)/3);
for k=1:4
    est=interp1(out(k).f,out(k).t60,fc,'linear','extrap');
    target=interp1(out(k).f,out(k).targetT60,fc,'linear','extrap');
    e=est-target;
    out(k).rmseT60=sqrt(mean(e.^2,'omitnan'));
    out(k).maxAbsT60=max(abs(e),[],'omitnan');
end
end
