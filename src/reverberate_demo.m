function [y,t] = reverberate_demo(b,a,fs,duration,m)
% Simple single feedback-comb demonstration. The attenuation filter is
% placed in the feedback path; this is an illustrative listening demo,
% not the paper's four-branch interleaved velvet-noise reverberator.
N = round(duration*fs);
x = zeros(N,1); x(1)=1;
y = zeros(N,1);
zi = zeros(max(length(a),length(b))-1,1);
delay = zeros(m,1); p=1;
for n=1:N
    [fb,zi] = filter(b,a,delay(p),zi);
    y(n) = x(n) + fb;
    delay(p) = y(n);
    p = p+1; if p>m, p=1; end
end
y = y/(max(abs(y))+eps)*0.95;
t = (0:N-1)'/fs;
end
