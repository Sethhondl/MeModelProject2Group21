# Wind Turbine Analysis - First Run

This folder contains a complete first-run implementation of the wind turbine analysis project for the UMN Clipper C96 2.5 MW turbine.

## ⚠️ IMPORTANT: This is a Prototype Using Assumed Data

**Before using these results in your final report:**
1. ✅ **CHECK CANVAS** for your group-specific operating conditions
2. 📋 **REQUEST** actual blade geometry (chord and twist distributions) from instructors
3. 📋 **REQUEST** actual airfoil data (Cl and Cd) from instructors
4. 📋 **REQUEST** tower specifications from instructors
5. 📖 **READ** `ASSUMPTIONS.md` for complete documentation of all assumptions

## Quick Start

### Running the Analysis

```matlab
% In MATLAB, navigate to the first_run folder
cd first_run/

% Run complete analysis (all 5 deliverables)
main_analysis

% Or run individual deliverables:
results_1 = deliverable_1();  % Baseline performance
results_2 = deliverable_2();  % Pitch sweep optimization
results_3 = deliverable_3();  % 2D optimization
results_4 = deliverable_4();  % Power limiting control
results_5 = deliverable_5(thrust, V_wind);  % Tower structural analysis
```

### Viewing Results

After running `main_analysis`, you will see:
- Console output with summary tables
- Multiple figures showing performance plots
- Saved results in `wind_turbine_results.mat`

## Folder Structure

```
first_run/
├── README.md                  ← You are here
├── ASSUMPTIONS.md             ← Complete documentation of all assumptions
├── main_analysis.m            ← Main script to run everything
│
├── data/
│   ├── turbine_specs.m        ← Turbine specifications
│   ├── blade_geometry.m       ← Blade chord & twist (ASSUMED)
│   └── airfoil_data.m         ← Airfoil Cl/Cd data (ASSUMED)
│
├── bem_solver/
│   └── BEM_solver.m           ← Core BEM algorithm
│
├── deliverables/
│   ├── deliverable_1.m        ← Baseline performance
│   ├── deliverable_2.m        ← Pitch sweep
│   ├── deliverable_3.m        ← 2D optimization
│   ├── deliverable_4.m        ← Power limiting
│   └── deliverable_5.m        ← Tower structural analysis
│
└── utilities/
    ├── plot_results.m         ← Plotting functions
    └── print_summary.m        ← Summary printing
```

## What Each Deliverable Does

### Deliverable 1: Baseline Performance
- **Input:** V = 10 m/s, n = 14 rpm, β = 0°
- **Output:** Cp, Ct at baseline conditions
- **Runtime:** ~1-2 seconds

### Deliverable 2: Pitch Sweep Optimization
- **Input:** V = 12 m/s (ASSUMED), λ = 8 (ASSUMED)
- **Output:** Optimal pitch angle for maximum Cp
- **Runtime:** ~10-15 seconds (41 pitch angles)

### Deliverable 3: 2D Optimization
- **Input:** V = 10 m/s (ASSUMED)
- **Output:** Optimal pitch and TSR for maximum Cp
- **Runtime:** ~2-3 minutes (21 × 17 = 357 evaluations)

### Deliverable 4: Power Limiting Control
- **Input:** V = 18 m/s (ASSUMED), n = 15.5 rpm (max)
- **Output:** Pitch angle required to limit power to 2.5 MW
- **Runtime:** ~10-15 seconds

### Deliverable 5: Tower Structural Analysis
- **Input:** Thrust from Deliverable 4
- **Output:** Stress, deflection, factor of safety
- **Runtime:** <1 second

**Total runtime for all deliverables: ~3-4 minutes**

## Key Assumptions Made (See ASSUMPTIONS.md for Details)

### Blade Geometry
- Hub radius: 2.4 m
- Chord: 4.0 m at root → 0.8 m at tip
- Twist: 14° at root → -2° at tip

### Airfoil Data
- Single representative DU-series airfoil
- Cl_max ≈ 1.4, linear region with stall at 15°
- Cd_min ≈ 0.01

### Operating Conditions (Group-Specific - ASSUMED!)
- Deliverable 2: V = 12 m/s, λ = 8
- Deliverable 3: V = 10 m/s
- Deliverable 4: V = 18 m/s

### Tower Specifications
- Geometry: 4.3 m → 2.2 m diameter, 35 mm wall thickness
- Material: S355 steel (σ_y = 355 MPa)
- RNA mass: 90,000 kg

## Expected Accuracy

With assumed data, expect uncertainties of:
- **Cp, Ct:** ±15-20%
- **Optimal pitch angle:** ±2-3°
- **Optimal TSR:** ±0.5-1.0
- **Tower stress:** ±25-30%

With actual data, uncertainties should reduce to ±5-10%.

## Validation Checks Implemented

The code includes automatic validation:
- ✅ Cp < 0.593 (Betz limit)
- ✅ Induction factors in physical range
- ✅ Ct in reasonable range
- ✅ BEM convergence
- ✅ Tower factor of safety > 1.5

## Troubleshooting

### "No convergence" warnings
- Normal for some operating points (high pitch angles)
- Usually < 20% of blade elements
- Results still usable if most elements converge

### "Alpha outside data range" warnings
- Occurs at extreme pitch angles
- Code extrapolates airfoil data (with warning)
- Avoid relying on results far outside design range

### Figures not displaying
- Check that you're not in a script directory
- Use `addpath` to add subfolders
- Run `main_analysis` from the `first_run/` directory

### MATLAB path issues
```matlab
% If you get "function not found" errors:
addpath(genpath('first_run'));  % Add all subfolders
```

## Modifying the Code

### To use different operating conditions:
Edit the values in each deliverable file:
- `deliverable_2.m`: Lines 29-30 (V_wind, TSR_fixed)
- `deliverable_3.m`: Line 29 (V_wind)
- `deliverable_4.m`: Line 30 (V_wind)

### To use actual blade geometry:
Replace `data/blade_geometry.m` with actual data tables

### To use actual airfoil data:
Replace `data/airfoil_data.m` with measured Cl/Cd data

### To adjust BEM solver parameters:
Edit `bem_solver/BEM_solver.m`:
- Line 65: `max_iter` (default 500)
- Line 66: `tolerance` (default 1e-5)
- Line 67: `relax_factor` (default 0.3)

## Files Generated

After running `main_analysis`:
- `wind_turbine_results.mat` - All results structures
- Multiple figure windows (save manually if needed)

## Next Steps

1. **Review results** - Do they make physical sense?
2. **Read ASSUMPTIONS.md** - Understand what was assumed
3. **Get actual data** - Canvas, instructor, literature
4. **Re-run with real data** - Update data files and re-run
5. **Generate report figures** - Save figures for report
6. **Write report** - Use results and discuss assumptions

## Questions or Issues?

Check these files for more information:
- `ASSUMPTIONS.md` - Complete assumption documentation
- `PROJECT_OVERVIEW.md` - Project requirements (in parent folder)
- `QUESTIONS_TO_ANSWER.md` - Data needs checklist (in parent folder)

## Citation

This first-run implementation was created as a prototype to demonstrate methodology.
It should be validated with actual turbine data before use in final analysis.

**Date:** October 15, 2025
**Status:** Prototype - Requires Actual Data for Production Use
