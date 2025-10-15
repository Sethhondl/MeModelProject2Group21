# Wind Turbine Analysis Project

Aerodynamic and structural analysis of the UMN Clipper Liberty C96 2.5 MW wind turbine using Blade Element Momentum (BEM) theory.

## Project Overview

This repository contains MATLAB code for comprehensive wind turbine analysis, including:

- **Blade Element Momentum (BEM) solver** with Prandtl tip loss and Glauert corrections
- **Aerodynamic performance analysis** (power and thrust coefficients)
- **Optimization studies** (pitch angle and tip speed ratio)
- **Power limiting control** for Region 3 operation
- **Tower structural analysis** (stress, deflection, factor of safety)

**Course:** ME 4053 - Fall 2025
**Institution:** University of Minnesota
**Turbine:** Clipper Liberty C96 2.5 MW (EOLOS Wind Research Station, Rosemount, MN)

---

## Quick Start

### Prerequisites

- MATLAB R2019b or later
- No additional toolboxes required (uses base MATLAB)

### Running the Analysis

```matlab
% Navigate to first_run folder
cd first_run/

% Run complete analysis (all 5 deliverables)
main_analysis

% Or run individual deliverables:
results_1 = deliverable_1();  % Baseline performance
results_2 = deliverable_2();  % Pitch sweep
results_3 = deliverable_3();  % 2D optimization
results_4 = deliverable_4();  % Power limiting
results_5 = deliverable_5(thrust, V_wind);  % Tower analysis
```

**Expected runtime:** 3-4 minutes for complete analysis

---

## Project Structure

```
Project2/
├── README.md                          ← You are here
├── CLAUDE.md                          ← Development instructions for AI assistant
├── PROJECT_OVERVIEW.md                ← Detailed project requirements
├── QUESTIONS_TO_ANSWER.md             ← Data needs checklist
├── Project02_WindTurbine.pdf          ← Original assignment
│
└── first_run/                         ← First-run implementation
    ├── README.md                      ← Detailed implementation guide
    ├── ASSUMPTIONS.md                 ← Complete assumptions documentation
    ├── RESEARCH_IMPROVEMENTS.md       ← Tower spec improvements
    ├── main_analysis.m                ← Master script
    │
    ├── data/
    │   ├── turbine_specs.m            ← Turbine parameters (research-based tower specs)
    │   ├── blade_geometry.m           ← Blade chord & twist (assumed)
    │   └── airfoil_data.m             ← Airfoil Cl/Cd data (assumed)
    │
    ├── bem_solver/
    │   └── BEM_solver.m               ← Core BEM algorithm
    │
    ├── deliverables/
    │   ├── deliverable_1.m            ← Baseline performance
    │   ├── deliverable_2.m            ← Pitch optimization
    │   ├── deliverable_3.m            ← 2D optimization
    │   ├── deliverable_4.m            ← Power limiting
    │   └── deliverable_5.m            ← Tower structural analysis
    │
    └── utilities/
        ├── plot_results.m             ← Plotting functions
        └── print_summary.m            ← Result formatting
```

---

## Deliverables

### 1. Baseline Performance
Calculate Cp and Ct at specified conditions (V=10 m/s, n=14 rpm, β=0°)

### 2. Pitch Angle Optimization
Find optimal pitch for maximum Cp at fixed tip speed ratio

### 3. Full 2D Optimization
Find optimal combination of pitch and TSR for maximum Cp

### 4. Power Limiting Control
Determine pitch control strategy to limit power to 2.5 MW at high winds

### 5. Tower Structural Analysis
Stress, deflection, and factor of safety for 80m tower under aerodynamic loading

---

## Key Features

### BEM Solver Implementation
- Iterative solution with under-relaxation (λ=0.3)
- Prandtl tip loss correction
- Glauert correction for high induction (a > 0.4)
- Convergence tolerance: 1×10⁻⁵
- Automatic validation checks

### Tower Specifications (Research-Based)
Tower dimensions and mass properties derived from industry data:
- **Vestas V90-3.0 MW** (tower geometry: 4.0m base, 2.3m top)
- **GE 1.5 MW** scaled to 2.5 MW (nacelle: 78t, rotor: 42t, total RNA: 120t)

See `first_run/RESEARCH_IMPROVEMENTS.md` for complete sources and methodology.

### Assumptions Documentation
All assumptions clearly documented in `first_run/ASSUMPTIONS.md`:
- 34 distinct assumptions catalogued
- Sources provided where available
- Uncertainty estimates for each parameter
- Expected combined uncertainty: ±15-25%

---

## Results Summary

Sample results from first-run implementation:

| Deliverable | Key Result |
|-------------|------------|
| **1. Baseline** | Cp = 0.394, Ct = 0.581 |
| **2. Pitch Opt** | Optimal pitch = -2.5°, Max Cp = 0.440 |
| **3. 2D Opt** | Optimal pitch = -2.0°, Optimal TSR = 9.0, Max Cp = 0.443 |
| **4. Power Limit** | Required pitch = 13.1° to limit power to 2.5 MW |
| **5. Tower** | Max stress = 33.2 MPa, Factor of safety = 10.7 |

All results validated against:
- Betz limit (Cp < 0.593) ✓
- Physical induction ranges ✓
- Material yield strength ✓

---

## Important Notes

### This is a First-Run Implementation

The current implementation uses **assumed data** for:
- Blade geometry (chord and twist distributions)
- Airfoil characteristics (Cl and Cd curves)
- Group-specific operating conditions

**Before final submission:**
1. ✅ CHECK CANVAS for actual group-specific conditions
2. 📋 REQUEST actual blade geometry from instructors
3. 📋 REQUEST actual airfoil data from instructors
4. ✅ Tower specs improved with research data (Vestas V90-3MW, GE 1.5MW)

### Validation

All code includes extensive validation:
- Physical reasonableness checks
- Convergence monitoring
- Automatic warnings for issues
- Comparison to industry standards

---

## Development

### Contributing
This is a course project. External contributions are not accepted.

### Documentation
- Code extensively commented
- All functions have detailed headers
- Assumptions clearly documented
- Sources cited for research-based values

---

## License

Educational use only. Part of ME 4053 coursework at University of Minnesota.

---

## Contact

For questions about the analysis methodology or implementation, refer to:
- `ASSUMPTIONS.md` for data sources and assumptions
- `RESEARCH_IMPROVEMENTS.md` for tower specification improvements
- `PROJECT_OVERVIEW.md` for project requirements

---

**Last Updated:** October 15, 2025
**Status:** First-run prototype with research-based tower specifications
**Next Steps:** Obtain actual blade geometry and airfoil data, verify group-specific conditions
