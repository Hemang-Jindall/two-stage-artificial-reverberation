function [num,den] = pareq(G,GB,w0,B)
% Orfanidis second-order parametric equalizer section.
if G==1
    beta = tan(B/2);
else
    beta = sqrt(abs(GB^2-1)/abs(G^2-GB^2))*tan(B/2);
end
num = [(1+G*beta), -2*cos(w0), (1-G*beta)]/(1+beta);
den = [1, -2*cos(w0)/(1+beta), (1-beta)/(1+beta)];
end
