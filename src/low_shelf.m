function [num,den] = low_shelf(wc,fs,GL,GH)
wH=2*pi*wc/fs; G=GL/GH;
aH0=tan(wH/2)+sqrt(G); aH1=tan(wH/2)-sqrt(G);
bH0=G*tan(wH/2)+sqrt(G); bH1=G*tan(wH/2)-sqrt(G);
num=GH.*[bH0 bH1]; den=[aH0 aH1];
end
