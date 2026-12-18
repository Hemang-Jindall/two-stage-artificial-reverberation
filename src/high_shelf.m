function [num,den] = high_shelf(GH,fs)
wc_=20200/fs; wH=2*pi*wc_;
aH0=sqrt(GH)*tan(wH/2)+1; aH1=sqrt(GH)*tan(wH/2)-1;
bH0=sqrt(GH)*tan(wH/2)+GH; bH1=sqrt(GH)*tan(wH/2)-GH;
num=[bH0 bH1]; den=[aH0 aH1];
end
