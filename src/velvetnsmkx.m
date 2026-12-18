function [noiseseq,nofadein,nnonzero] = velvetnsmkx(len,density,delta)
% Extended velvet-noise sequence generator, adapted from authors' code.
fs=44100; Td=fs/density;
noiseseq=zeros(1,len);
M=round(1.0001*len/Td);
rnd=rand(1,M); a=2*round(rand(1,M))-1;
for m=1:M
    k=round(Td*(m-1)+(Td-1)*delta*rnd(m));
    if k>0 && k<=len, noiseseq(k)=a(m); end
end
noiseseq=noiseseq(1:len);
nnonzero=sum(abs(noiseseq));
nofadein=noiseseq;
env=[0.5*(1-cos(pi*(1:44)/44)) ones(1,len-88) 0.5*(1+cos(pi*(1:44)/44))];
noiseseq=env.*noiseseq;
end
