function h = impulse_response(b,a,n)
%IMPULSE_RESPONSE Toolbox-free impulse response using MATLAB's FILTER.
% FILTER is part of base MATLAB; this replaces IMPZ from Signal Processing
% Toolbox. The returned impulse response is a column vector.
x = zeros(n,1);
if n > 0, x(1) = 1; end
h = filter(b,a,x);
h = h(:);
end
