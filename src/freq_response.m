function H = freq_response(b,a,w)
%FREQ_RESPONSE Toolbox-free frequency response for an IIR/FIR filter.
%   H = FREQ_RESPONSE(B,A,W) evaluates sum(b(k)*exp(-j*W*n)) /
%   sum(a(k)*exp(-j*W*n)) at radian frequencies W (radians/sample).
%   This replaces FREQZ so the project does not require Signal Processing
%   Toolbox, DSP System Toolbox, or Communications Toolbox.
w = w(:);
b = b(:).';
a = a(:).';
num = exp(-1i*w*(0:numel(b)-1))*b.';
den = exp(-1i*w*(0:numel(a)-1))*a.';
H = num./den;
end
