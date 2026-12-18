function [numsopt,densopt,Hopttot] = acge3(Gdb,flag,fs)
% 31-band cascade graphic equalizer.
% Source adapted from the authors' companion repository:
% https://github.com/KPrawda/Two_stage_filter
% Original routine by Juho Liski and Vesa Valimaki.
if flag==1, G0=median(Gdb); else, G0=0; end
Gdb=Gdb(:); Gdb=Gdb-G0;
fc1=10^3*(2.^((-17:13)/3));
fc2=zeros(1,61); fc2(1:2:61)=fc1;
for k=2:2:61, fc2(k)=sqrt(fc2(k-1)*fc2(k+1)); end
wg=2*pi*fc1/fs; wc=2*pi*fc2/fs;
gw=0.4;
bw=2*pi/fs*[9.178 11.56 14.57 18.36 23.13 29.14 36.71 46.25 58.28 73.43 ...
92.51 116.6 146.9 185.0 233.1 293.7 370.0 466.2 587.4 740.1 932.4 ...
1175 1480 1865 2350 2846 3502 4253 5038 5689 5570];
leak=interactionMatrix(10^(17/20)*ones(1,31),gw,wg,wc,bw);
Gdb2=zeros(61,1); Gdb2(1:2:61)=Gdb;
for k=2:2:61, Gdb2(k)=(Gdb2(k-1)+Gdb2(k+1))/2; end
Goptdb=leak'\Gdb2; Gopt=10.^(Goptdb/20);
leak2=interactionMatrix(Gopt,gw,wg,wc,bw);
G2optdb=leak2'\Gdb2; G2opt=10.^(G2optdb/20);
G2wopt=10.^((gw*G2optdb)/20);
numsopt=zeros(3,31); densopt=zeros(3,31);
for k=1:31
    [num,den]=pareq(G2opt(k),G2wopt(k),wg(k),bw(k));
    numsopt(:,k)=num(:); densopt(:,k)=den(:);
end
numsopt=numsopt.*10^(G0/(20*length(fc1)));
Nfreq=512; f=[logspace(log10(1),log10(fs/2-1),Nfreq-1),fs/2];
Hopt=ones(Nfreq,31); Hopttot=ones(Nfreq,1);
for k=1:31
    H=freq_response(numsopt(:,k),densopt(:,k),2*pi*f(:)/fs);
    Hopt(:,k)=H(:);
    Hopttot=Hopttot.*H(:);
end
end
