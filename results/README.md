# Results

Files written by the scripts in the project root, from a MATLAB R2026b run.

**`main.m`**
- `metrics.csv` - band-centre T60 error for the four methods (proposed filter at the 300 Hz crossover)
- `figure_01.png` to `figure_05.png` - MATLAB figure exports
- `filter_results.mat` - filter responses and parameters
- `ivn_proposed.wav`, `ivn_geq_only.wav` - four-branch IVN reverberator demonstrations (synthesized, not compared with a measured recording)

**`run_simulink_demo.m`** (300 Hz crossover)
- `simulink_outputs.mat` - full 3 s impulse responses of both branches, RMS envelopes and parameters
- `simulink_reverberator_comparison.png` - waveforms and 100 ms RMS envelope
- `simulink_geq_only.wav`, `simulink_proposed.wav` - normalized listening copies
- `simulink_validation.txt` - peak and decay summary for the proposed branch

**Other**
- `metrics_summary.csv` - the error table copied from the MATLAB Command Window, including the 6 kHz run (`Crossover_Hz` column). `metrics.csv` has no 6 kHz row.
- `MATLAB_results_original.rar` - archive of the original MATLAB run's output (plots, `filter_results.mat`, metrics CSV, IVN WAVs), kept unmodified. It needs a RAR-capable tool to open.

The Simulink cache folders (`slprj/`) and `.slxc` files that Simulink generates are not tracked.
