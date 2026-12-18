function [Hatt,w,target_mag,h,H1,H2] = twoFilters(RT,dL,fs,method,wc)
% Reproduction implementation based on the authors' companion code.
% RT: 31 one-third-octave T60 values in seconds.
% dL: delay-line length in samples.
% method: 'geq', 'median', 'notch', or 'shelf'.
% wc: low-shelf crossover frequency in Hz (300 Hz for Fig. 2 example).
if nargin < 5 || isempty(wc), wc=300; end
RT=RT(:);
gdB=-60./RT;
gains=10.^(gdB/20);
gLin_dl=gains.^(dL/fs);
gdB_dl=20*log10(gLin_dl);

nBand=length(RT); Nfreq=2^9;
w=[logspace(log10(1),log10(fs/2-1),Nfreq-1),fs/2];
if nBand==10
    f=16000./(2.^(9:-1:0));
elseif nBand==31
    f=10^3*(2.^([-17:13]/3));
elseif nBand==30
    f=10^3*(2.^([-17:13]/3)); f(end)=[];
else
    error('Expected 10, 30, or 31 T60 bands.');
end
ind=zeros(nBand,1);
for i=1:length(f), [~,ind(i)]=min(abs(w-f(i))); end
target_mag=zeros(Nfreq,1);
target_mag(ind(1):ind(end))=interp1(f,gdB_dl,w(ind(1):ind(end)),'linear');
target_mag=interp1(w(ind(1):ind(end)),target_mag(ind(1):ind(end)),w,'nearest','extrap').';
gLin_=10.^(target_mag./20);

method=lower(method);
Hnum=[]; Hden=[];
if strcmp(method,'geq')
    Gdb_d=target_mag(ind); flag=0; Hshelf=ones(Nfreq,1);
elseif strcmp(method,'median')
    Gdb_d=target_mag(ind); flag=1; Hshelf=ones(Nfreq,1);
elseif strcmp(method,'notch')
    Gdb_d=target_mag(ind); flag=1;
    GH=10^((Gdb_d(end)-median(Gdb_d))/20);
    [Hnum,Hden]=high_shelf(GH,fs);
    Hshelf=freq_response(Hnum,Hden,2*pi*w(:)/fs);
elseif strcmp(method,'shelf')
    GL=gLin_(1); GH=gLin_(end);
    [Hnum,Hden]=low_shelf(wc,fs,GL,GH);
    Hshelf=freq_response(Hnum,Hden,2*pi*w(:)/fs);
    diff_mag=target_mag-20*log10(abs(Hshelf));
    Gdb_d=diff_mag(ind); flag=0;
else
    error('Unknown method: %s',method);
end

if nBand==10
    [nums,dens,H2]=aceq(Gdb_d,flag,fs);
else
    [nums,dens,H2]=acge3(Gdb_d,flag,fs);
end
h=impulse_response(nums(:,1),dens(:,1),Nfreq);
for i=2:nBand, h=filter(nums(:,i),dens(:,i),h); end
H1=Hshelf(:);
if ~isempty(Hnum)
    h=filter(Hnum,Hden,h);
    Hatt=H2(:).*Hshelf(:);
else
    Hatt=H2(:);
end
end
