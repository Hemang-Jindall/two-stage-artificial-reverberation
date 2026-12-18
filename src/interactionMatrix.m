function leak = interactionMatrix(G,gw,wg,wc,bw)
% Band-interaction matrix for the cascade graphic equalizer.
M = length(wg); N = length(wc);
leak = zeros(M,N);
Gdb = 20*log10(G); Gdbw = gw*Gdb; Gw = 10.^(Gdbw/20);
if sum(abs(Gdb)) ~= 0
    for m=1:M
        [num,den] = pareq(G(m),Gw(m),wg(m),bw(m));
        H = freq_response(num,den,wc);
        Gain = 20*log10(abs(H))/Gdb(m);
        leak(m,:) = abs(Gain);
    end
else
    leak = reshape([zeros(M);eye(M)],M,[]);
    leak = leak(:,2:end);
end
end
