# Simulink model guide

## Model equation

The paper analyses a feedback loop whose transfer function is

`H(z) = 1 / (1 - H_att(z) z^(-m))`

where `H_att(z)` is the attenuation filter and `m` is the delay length in samples.

The top-level Simulink model runs two loops in parallel under the same unit impulse:

1. **GEQ-only reference:** a 31-band one-third-octave GEQ in the feedback path.
2. **Proposed method:** a first-order low-shelf pre-filter cascaded with the same 31-band GEQ.

Each branch contains:
- an input/feedback summing junction,
- the attenuation filter cascade,
- a discrete delay of 4,410 samples (100 ms at 44.1 kHz),
- a return connection from the delayed signal to the summing junction.

The summing-junction signal is the loop output. Both branch outputs are sent to the same two-input Scope and to To Workspace blocks.

## How the coefficients are obtained

`design_simulink_sections.m` converts the 31 measured T60 values into the per-delay target response using the same delay scaling used in the paper's companion implementation. It then calls the project's `acge3` and `low_shelf` functions. The resulting numerator/denominator coefficients are inserted into Simulink Discrete Transfer Fcn blocks.

The filter-design calculations remain in MATLAB; Simulink performs the time-domain feedback simulation.

### Loop-gain scaling

The T60 target is a decay rate per second, but each pass through the feedback loop spans one delay of `m` samples. The per-second gain therefore has to be scaled to one delay interval before it is used as a filter target:

- `gdB = -60./RT`
- `gains = 10.^(gdB/20)`
- `gLinDelay = gains.^(delaySamples/fs)`
- `gdBDelay = 20*log10(gLinDelay)`

This matches the delay scaling in `twoFilters.m`. An early revision of the builder used `-60/T60` dB directly as the per-pass gain, which is wrong for a loop with a finite delay. If you have a model generated before this correction, rebuild it with `run_simulink_demo`.

## Run the model

From the project root in MATLAB:

```matlab
run_simulink_demo
```

This creates `Two_Stage_Attenuation_Simulink.slx`, runs a three-second impulse-response simulation, saves the full time series, and writes:
- `results/simulink_reverberator_comparison.png`
- `results/simulink_outputs.mat`
- `results/simulink_geq_only.wav`
- `results/simulink_proposed.wav`
- `results/simulink_validation.txt`

The Scope history limit is disabled so the viewer does not discard most of the 132,000 samples. The From Workspace impulse signal is zero-padded beyond the stop time and interpolation is enabled to avoid an end-of-data extrapolation error.

## Interpreting the outputs

The GEQ does not control the gain at DC and Nyquist, which is the endpoint problem the paper describes. In the saved 300 Hz run (`results/simulink_outputs.mat`), the GEQ-only branch decays but levels off at roughly 5e-4 RMS over the last 100 ms of the 3 s response. The proposed branch adds the low-shelf pre-filter before the GEQ, which sets the endpoint attenuation; it keeps decaying to roughly 3e-6 RMS over the same window. Both outputs are finite and neither grows in this run.

The committed `Two_Stage_Attenuation_Simulink.slx` is the default 300 Hz build. For the 6 kHz setting, run `run_simulink_demo(6000)`; it overwrites the model and the files in `results/`.

## Parameters

- Sampling rate: 44,100 Hz
- Feedback delay: 4,410 samples (100 ms)
- Simulation duration: 3 seconds
- Default low-shelf crossover: 300 Hz (paper's illustrative setting)
- Optional Pori-tuned experiment: `run_simulink_demo(6000)`
