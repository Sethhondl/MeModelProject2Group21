# Wind Turbine Analysis - Second Run (Basic BEM Implementation)

This folder contains the **basic BEM implementation** following the textbook approach from **Aerodynamics_Presentation.pdf** (Equations 75 & 77). This is a simplified version for educational comparison with the advanced first_run implementation.

---

## 🎯 Second Run vs. First Run

### What's Different:

| Aspect | First Run (Advanced BEM) | Second Run (Basic BEM) |
|--------|--------------------------|------------------------|
| **BEM Formulation** | Advanced (with corrections) | ✅ **Basic textbook (PDF Eq. 75 & 77)** |
| **Tip Loss in Induction** | ✅ Yes (Prandtl F included) | ❌ **No** (F calculated but not used) |
| **Glauert Correction** | ✅ Yes (a > 0.4) | ❌ **No** (simplified momentum) |
| **Wind Shear** | ✅ Yes (power law, α=0.14) | ❌ **No** (uniform wind field) |
| **Analysis Type** | Realistic/production-level | **Textbook/educational** |
| **Purpose** | Final report quality | **Comparison & validation** |

### Key Simplifications (Following PDF):

📚 **Basic BEM Theory:**
- **Axial induction:** `a = 1/(4sin²φ/(σCn) + 1)` - PDF Equation 75
- **Angular induction:** `a' = 1/(4sinφcosφ/(σCt) - 1)` - PDF Equation 77
- **No tip loss factor** in induction calculations (F calculated for reference only)
- **No Glauert correction** (simplified momentum theory)
- **Uniform wind field** (no atmospheric boundary layer)

### Data Quality (Same as First Run):

✅ **Real Data Used:**
- Blade geometry: 44 radial stations from actual Clipper C96 blade
- Airfoil data: Wind tunnel measurements for 4 DU-series airfoils
- Tower geometry: 30+ stations with real diameter and wall thickness profiles
- Site-specific air density: ρ = 1.1 kg/m³ (Rosemount, MN)

✅ **Canvas Operating Conditions:**
- Deliverable 2: **V = 15 m/s**, **λ = 7** (fixed TSR)
- Deliverable 3: **V = 15 m/s** (optimize pitch and TSR)
- Deliverable 4: **V = 15 m/s** (power limiting)

---

## 📁 Folder Structure

```
second_run/
├── README.md                  ← You are here
├── ASSUMPTIONS.md             ← Remaining assumptions documentation
├── main_analysis.m            ← Master script - runs all deliverables
│
├── data/
│   ├── turbine_specs.m        ← Loads real data from CSV files
│   ├── blade_geometry.m       ← 44 stations from BladeProfile.csv
│   ├── airfoil_data.m         ← 4 DU-series airfoils from CSV files
│   └── wind_shear_profile.m   ← Atmospheric boundary layer model
│
├── bem_solver/
│   └── BEM_solver.m           ← Basic BEM (PDF Eq. 75 & 77, no corrections)
│
├── deliverables/
│   ├── deliverable_1.m        ← Baseline (V=10 m/s, 14 rpm, 0°)
│   ├── deliverable_2.m        ← Pitch optimization (Canvas: V=15 m/s, λ=7)
│   ├── deliverable_3.m        ← 2D optimization (Canvas: V=15 m/s)
│   ├── deliverable_4.m        ← Power limiting (Canvas: V=15 m/s)
│   └── deliverable_5.m        ← Tower analysis (with Mohr's circle)
│
├── utilities/
│   ├── plot_results.m         ← Plotting functions
│   └── print_summary.m        ← Summary printing
│
└── figures/                   ← Generated figures (300 DPI)
    ├── deliverable_1_*.png
    ├── deliverable_2_*.png
    ├── deliverable_3_*.png (includes 3D surface plots)
    ├── deliverable_4_*.png
    └── deliverable_5_*.png
```

---

## 🚀 Quick Start

### Running the Complete Analysis

```matlab
% In MATLAB, navigate to the second_run folder
cd second_run/

% Run complete analysis (all 5 deliverables)
main_analysis
```

**Expected runtime:** 3-4 minutes for complete analysis

### Running Individual Deliverables

```matlab
% Run individual deliverables:
results_1 = deliverable_1();  % Baseline performance
results_2 = deliverable_2();  % Pitch optimization (Canvas: V=15, λ=7)
results_3 = deliverable_3();  % 2D optimization (Canvas: V=15)
results_4 = deliverable_4();  % Power limiting (Canvas: V=15)
results_5 = deliverable_5(thrust, V_wind);  % Tower analysis
```

---

## 📊 What Each Deliverable Does

### Deliverable 1: Baseline Performance ✅
- **Conditions:** V = 10 m/s, n = 14 rpm, β = 0° (from project specification)
- **Output:** C_P, C_T at baseline conditions
- **Runtime:** ~1-2 seconds

### Deliverable 2: Pitch Optimization at Fixed TSR ✅
- **Conditions (Canvas):** V = **15 m/s**, λ = **7.0** (fixed)
- **Output:** Optimal pitch angle for maximum C_P
- **Runtime:** ~10-15 seconds (41 pitch angles)

### Deliverable 3: 2D Optimization ✅
- **Conditions (Canvas):** V = **15 m/s**
- **Output:** Optimal pitch and TSR combination for maximum C_P
- **Figures:** 2D contour + high-resolution 3D surface plot
- **Runtime:** ~2-3 minutes (21 × 17 = 357 evaluations)

### Deliverable 4: Power Limiting Control ✅
- **Conditions (Canvas):** V = **15 m/s**, n = 15.5 rpm (max)
- **Output:** Pitch angle required to limit power to 2.5 MW
- **Runtime:** ~10-15 seconds

### Deliverable 5: Tower Structural Analysis ✅
- **Input:** Thrust from Deliverable 4
- **Output:** Stress, deflection, factor of safety
- **Features:** Mohr's circle for principal stresses, von Mises criterion
- **Runtime:** <1 second

**Total runtime for all deliverables: ~3-4 minutes**

---

## 📈 Expected Results (Basic BEM)

With real data, Canvas conditions, and **basic BEM formulation**:

### Aerodynamic Performance
- **C_P,max:** 0.48-0.55 (< 0.593 Betz limit) - **Slightly higher than first_run**
- **Power at 15 m/s:** Higher than first_run due to no tip loss in induction
- **Optimal TSR:** ~6-8 (typical for 3-blade turbines)
- **Note:** Basic BEM tends to be **optimistic** (3-8% higher Cp than advanced BEM)

### Comparison with First Run (Advanced BEM):
| Metric | First Run (Advanced) | Second Run (Basic) | Difference |
|--------|---------------------|-------------------|------------|
| **C_P,max** | 0.45-0.50 | 0.48-0.55 | +3-8% |
| **Tip a** | Lower (F<1) | Higher (no F) | More optimistic |
| **Realism** | Higher | Lower | Textbook only |

### Tower Structural
- **Maximum stress:** 50-150 MPa (<< 345 MPa yield strength)
- **Factor of safety:** 2.0-5.0 (> 1.5 acceptable)
- **Tip deflection:** Few tens of mm (< H/100 guideline)
- **Note:** Slightly higher thrust due to higher Cp

---

## 🔍 Validation Checks

The code automatically validates:

**Aerodynamic:**
- ✅ C_P ≤ 0.593 (Betz limit)
- ✅ 0 < a < 0.5 (induction factor range)
- ✅ C_T < 1.5 (reasonable thrust)
- ✅ BEM convergence (|Δa| < 10⁻⁵)
- ✅ α within data range (-20° to +35°)

**Structural:**
- ✅ σ_max < σ_yield (345 MPa)
- ✅ FS > 1.5 (factor of safety)
- ✅ von Mises criterion applied
- ✅ Mohr's circle for principal stresses

---

## 📋 Remaining Assumptions

See **ASSUMPTIONS.md** for complete documentation. Key remaining assumptions:

### Still Assumed (See ASSUMPTIONS.md for Details):

1. **RNA Mass** - 120,000 kg (scaled from GE 1.5MW) - ±12-15% uncertainty
2. **Wind Shear** - α = 0.14 (standard for open terrain) - ±3-5% uncertainty
3. **BEM Simplifications** - Standard practice (steady-state, rigid blades, etc.)
4. **Structural Simplifications** - Static loading, Euler-Bernoulli beam theory

### All Resolved with Real Data:

✅ Blade geometry (BladeProfile.csv)
✅ Airfoil data (4 DU-series CSV files)
✅ Tower geometry (towerSpecs.csv)
✅ Material properties (site-specific)
✅ Operating conditions (Canvas-specified)

---

## 📊 Figures Generated

All figures are saved at **300 DPI** for publication quality in the `figures/` directory:

### Deliverable 1
- Radial distribution plots (C_l, C_d, a, a', α, Re, F vs. radius)

### Deliverable 2
- C_P vs. pitch angle (with optimal point marked)

### Deliverable 3
- 2D contour plot (C_P vs. pitch and TSR)
- **High-resolution 3D surface plot** (200×200 interpolated grid)
- 3D surface alternate view

### Deliverable 4
- Power vs. pitch angle (with rated limit and operating point)

### Deliverable 5
- Tower stress distribution
- Tower deflection profile

---

## 🎓 Educational Purpose

### Why Basic BEM?

This implementation follows the **textbook approach** from Aerodynamics_Presentation.pdf for:

1. **Understanding fundamentals:** See pure BEM equations without corrections
2. **Educational comparison:** Compare basic vs. advanced BEM results
3. **Validation:** Understand impact of tip loss and Glauert corrections
4. **Theory demonstration:** Match PDF equations exactly

### Comparison with First Run:

**For your final report, you should likely use FIRST_RUN results** as they are more realistic:
- First run includes Prandtl tip loss, Glauert correction, wind shear
- First run provides more physically accurate predictions
- Second run is useful for **understanding** and **comparison**

### Key Points About Basic BEM:

- ✅ Follows PDF Equations 75 & 77 exactly
- ✅ Good for understanding BEM fundamentals
- ⚠️ Tends to **overpredict** performance (3-8% high)
- ⚠️ Ignores important physics (tip losses, high induction)
- ⚠️ Educational/comparison purpose only

---

## ⚠️ Important Notes

### Data Sources

This second run uses **actual turbine data** from:
- `WindTurbineSpec/BladeProfile.csv` - Blade geometry
- `WindTurbineSpec/DU*.csv` - Airfoil aerodynamic data
- `WindTurbineSpec/towerSpecs.csv` - Tower geometry
- `WindTurbineSpec/MatrialProperties.png` - Material properties

### Canvas Conditions

**Verify these are correct for your group:**
- Deliverable 2: V = 15 m/s, λ = 7
- Deliverable 3: V = 15 m/s
- Deliverable 4: V = 15 m/s

If your group has different conditions, edit:
- `deliverables/deliverable_2.m` - Lines 27-28
- `deliverables/deliverable_3.m` - Line 26
- `deliverables/deliverable_4.m` - Line 28

---

## 🔧 Troubleshooting

### "File not found" errors
```matlab
% Ensure you're in the second_run directory
cd second_run/

% Add subfolders to path
addpath(genpath('.'));
```

### MATLAB path issues
```matlab
% If you get "function not found" errors:
addpath(genpath('second_run'));  % Add all subfolders
```

### Convergence warnings
- Normal for some operating points (high pitch angles)
- Usually < 20% of blade elements
- Results still usable if most elements converge

### Figures not displaying
- Check that you're running from `second_run/` directory
- Use `addpath` to add subfolders
- Figures save automatically even if not displayed

---

## 📊 BEM Formulation Comparison

### Basic BEM (Second Run) vs. Advanced BEM (First Run):

| Aspect | First Run (Advanced) | Second Run (Basic) | Impact |
|--------|---------------------|-------------------|--------|
| **Tip loss in induction** | ✅ Yes (Prandtl F) | ❌ No | +3-5% Cp |
| **Glauert correction** | ✅ Yes (a>0.4) | ❌ No | +1-3% at high pitch |
| **Wind shear** | ✅ Yes (α=0.14) | ❌ No | +3-5% Cp |
| **Total difference** | Realistic | Optimistic | **+5-10% Cp** |
| **Realism** | High | Low | First run better |

### When to Use Each:

**First Run (Advanced BEM) - USE FOR FINAL REPORT:**
- ✅ More physically accurate
- ✅ Industry-standard approach
- ✅ Realistic performance predictions
- ✅ Suitable for preliminary design

**Second Run (Basic BEM) - USE FOR LEARNING:**
- ✅ Understand BEM fundamentals
- ✅ See impact of corrections
- ✅ Match textbook equations
- ✅ Educational/comparison only

---

## 📚 Additional Documentation

- **ASSUMPTIONS.md** - Complete documentation of remaining assumptions
- **../CLAUDE.md** - Development guidance and project overview
- **../PROJECT_OVERVIEW.md** - Original project requirements
- **../REPORT_INFORMATION.md** - Comprehensive report writing guide

---

## 🏆 Summary

**Second Run Status:** Basic BEM implementation for educational comparison

**Key Features:**
- ✅ Follows PDF Equations 75 & 77 exactly
- ✅ Real turbine data (blade, airfoil, tower)
- ✅ Canvas operating conditions (V=15 m/s, λ=7)
- ✅ Pure textbook BEM (no corrections)
- ✅ High-quality figures (300 DPI)
- ✅ Comprehensive documentation

**Purpose:** Educational understanding and comparison with advanced BEM (first_run)

**Recommendation:** Use **first_run** for final report (more realistic). Use **second_run** for learning.

---

**Date:** October 23, 2025
**Status:** Basic BEM implementation complete
**Analysis Type:** Textbook/educational (Aerodynamics_Presentation.pdf)
**Runtime:** 3-4 minutes for complete analysis
**Expected Cp:** 5-10% higher than first_run (optimistic, no corrections)
