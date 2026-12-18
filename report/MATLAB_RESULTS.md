# MATLAB execution results

MATLAB R2026b completed `main.m` successfully (fs = 44.1 kHz, delay = 100 ms, 31-band Pori T60 profile).

| Method | T60 RMSE (s) | Max absolute error (s) |
|---|---:|---:|
| GEQ only | 0.03046 | 0.04731 |
| Median gain + GEQ | 0.01187 | 0.03622 |
| Median gain + notch + GEQ | 0.05739 | 0.13783 |
| Proposed, 300 Hz | 0.39987 | 0.84877 |
| Proposed, 6,000 Hz | 0.03446 | 0.11069 |

The 6 kHz crossover reduces proposed-filter RMSE by about 91.4% relative to 300 Hz for this Pori profile, but does not beat GEQ-only or median-gain-plus-GEQ. Treat 6 kHz as a profile-specific exploratory setting, not a general optimum or the paper's original parameter.
