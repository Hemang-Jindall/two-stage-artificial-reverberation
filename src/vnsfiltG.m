function [y,ir,vns,bir] = vnsfiltG(x,lens,RT,dur,d,noseg,fs,method)
% Interleaved velvet-noise reverberator companion implementation.
% Adapted from KPrawda/Two_stage_filter (GPL-3.0).
len=round(dur*fs); density=2205; M=length(lens);
Td=80;
delta=round(floor(density/M)/density,2);
N=round(fs/density);
vns=zeros(M,max(lens));
wc=10000;
for m=1:M
    RTloss=RT-(m-1)*Td*d/fs;
    [~,~,~,hloop]=twoFilters(RTloss,lens(m),fs,method,wc);
    htot(m,:)=hloop(:).';
end
nnonzero=zeros(M,1);
for m=1:M
    rng(3);
    [~,sm,nnonzero(m)]=velvetnsmkx(lens(m),density/M,delta);
    vns(m,1:lens(m))=sm;
end
cir=zeros(M,len+d*M*(M-1)*Td);
bir=zeros(M,len+d*M*(M-1)*Td);
dc_vns=zeros(M,max(lens));
for m=1:M
    loopIR=impulse_response(1,[1 zeros(1,lens(m)-2) htot(m,:)],len);
    cir(m,(m-1)*Td*d+1:(m-1)*Td*d+len)=loopIR(:).';
    if nargin>5 && noseg~=0
        if noseg>0
            d1=cir(m,(m-1)*Td*d+1);
            d2=cir(m,(m-1)*Td*d+lens(m));
            dc_sc=[1,(d1-(d1-abs(d2))/3)/d1,(d1-2*(d1-abs(d2))/3)/d1];
            dc_len=[0 round(lens(m)*0.25) round(lens(m)*0.35) round(lens(m)*0.40)];
            for i=1:3
                dc_vns(m,sum(dc_len(1:i))+1:sum(dc_len(1:i+1)))= ...
                    dc_sc(i)*vns(m,sum(dc_len(1:i))+1:sum(dc_len(1:i+1)));
            end
            bir(m,:)=filter(dc_vns(m,1:lens(m)),1,cir(m,:));
        elseif noseg<0
            d1=20*log10(abs(sum(cir(m,(m-1)*Td*d+1:m*Td*d))));
            d2=20*log10(abs(sum(cir(m,(m-1)*Td*d+lens(m)+1:m*Td*d+lens(m)))));
            dLb=d1-d2;
            alpha=-log(10^(-dLb/20))/nnonzero(m);
            dc_vns_=zeros(1,lens(m));
            for n=1:nnonzero(m)
                lo=(n-1)*Td+1; hi=min(n*Td,lens(m));
                dc_vns_(lo:hi)=vns(m,lo:hi).*exp(-alpha*n);
            end
            bir(m,:)=filter(dc_vns_,1,cir(m,:));
        end
    else
        bir(m,:)=filter(vns(m,1:lens(m)),1,cir(m,:));
    end
    shifted=[zeros(1,(m-1)*N) bir(m,:)];
    bir(m,:)=shifted(1:len+d*M*(M-1)*Td);
end
ir=cir;
y=sum(bir,1);
end
