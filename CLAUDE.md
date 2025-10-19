# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a mechanical engineering course project (ME 4053 - Fall 2025) focused on analyzing the University of Minnesota's 2.5 MW Clipper Liberty C96 wind turbine located at the EOLOS Wind Energy Research Station in Rosemount, Minnesota. The project involves implementing Blade Element Momentum (BEM) theory for aerodynamic analysis and performing structural analysis of the tower.

**Key characteristic:** This is an open-ended research project requiring students to determine what additional information, theory, and background knowledge are necessary to complete the analysis.

## Project Deliverables

The project has 5 main deliverables, all building toward comprehensive wind turbine analysis:

1. **Baseline Performance (Deliverable 1):** Calculate coefficient of power (C_P) and coefficient of thrust (C_T) at specified baseline conditions (10 m/s wind, 14 rpm rotation, 0° pitch)

2. **Pitch Optimization at Fixed TSR (Deliverable 2):** Find optimal blade pitch angle for maximum power coefficient at a fixed tip speed ratio (conditions are group-specific from Canvas)

3. **Full 2D Optimization (Deliverable 3):** Find optimal combination of pitch angle and tip speed ratio to maximize C_P (wind velocity is group-specific from Canvas)

4. **Power Limiting Control (Deliverable 4):** Determine pitch control strategy to prevent exceeding rated power (2.5 MW) at high wind speeds (conditions are group-specific from Canvas, wind between 11-25 m/s, rotation at 15.5 rpm max)

5. **Tower Structural Analysis (Deliverable 5):** Perform structural analysis of 80 m tower under loading conditions from Deliverable 4, including stress, deflection, and factor of safety calculations

## MATLAB Development

All analysis must be implemented in MATLAB. There is currently no MATLAB code in the repository yet.

### Expected Code Structure

The implementation will require:
- BEM theory solver (iterative solution for induction factors)
- Airfoil data interpolation (C_l and C_d as functions of angle of attack)
- Blade geometry interpolation (chord and twist distributions)
- Power and thrust calculations
- Optimization routines (pitch sweeps, 2D parameter space exploration)
- Structural analysis (beam theory for tower)
- Plotting functions for all required figures

### Key Technical Requirements

**Aerodynamic Analysis (BEM Theory):**
- Divide blade into radial elements (typically 20-30 stations)
- Implement iterative solution for axial (a) and tangential (a') induction factors
- Apply Prandtl tip loss correction factor
- Use Glauert correction for high induction (a > 0.4)
- Ensure convergence criteria (typically |a_new - a_old| < 1e-5)
- Consider under-relaxation for stability if convergence issues arise

**Key Equations:**
- C_P = P / (0.5 × ρ × A × V³) where Betz limit is C_P,max ≈ 0.593
- C_T = T / (0.5 × ρ × A × V²)
- λ = (ω × R) / V (tip speed ratio)
- Local velocity: V_rel = √[(V(1-a))² + (ωr(1+a'))²]
- Flow angle: φ = arctan[V(1-a) / (ωr(1+a'))]
- Angle of attack: α = φ - (θ_twist + θ_pitch)

**Structural Analysis:**
- Model tower as cantilever beam (fixed at base, loaded at top)
- Calculate thrust force: F_T = C_T × 0.5 × ρ × A × V²
- Apply bending stress: σ = M×c / I
- Calculate deflection using beam theory
- Compute factor of safety: FS = σ_y / σ_max

### Critical Data Requirements

Before implementation can proceed, the following data must be obtained:

1. **Group-Specific Conditions:** Check Canvas for wind velocities and tip speed ratios for Deliverables 2-4
2. **Blade Geometry:** Chord c(r) and twist θ(r) distributions along blade span (need 15-20 radial stations from hub to tip)
3. **Airfoil Data:** C_l(α) and C_d(α) for DU-series airfoils used on this turbine
4. **Tower Specifications:** Geometry (diameters, wall thickness), material properties (E, σ_y), and mass data

These requirements are documented in detail in `QUESTIONS_TO_ANSWER.md`.

## Turbine Specifications

**Basic Parameters:**
- Model: Clipper Liberty C96
- Rated Power: 2.5 MW
- Rotor Radius: 48 m (diameter 96 m)
- Hub Height: 80.4 m
- Cut-in/Rated/Cut-out speeds: 4/11/25 m/s
- Rotor Speed Range: 9.6-15.5 rpm
- Blades: 3, upwind, pitch-controlled
- Yaw: 0° (fixed for this analysis)

**Environmental:**
- Air density: ρ ≈ 1.225 kg/m³ (verify if Rosemount elevation requires adjustment)
- Airfoils: DU-series (Delft University)

## File Organization

- `PROJECT_OVERVIEW.md` - Comprehensive project description with all deliverables, methodology, theory, and implementation strategy
- `QUESTIONS_TO_ANSWER.md` - Detailed checklist of all information needed, organized by priority and category
- `Project02_WindTurbine - Google Docs.pdf` - Original project assignment document
- `logs/` - Directory for logging (currently contains status_line.json)

## Report Requirements

- Style: Executive summary format
- Length: 6-8 pages recommended, 10 pages maximum
- All figures must be generated by submitted MATLAB code (no code listings in report)
- Required sections: Introduction, Background/Theory, Results for each deliverable, Assumptions/Limitations, Conclusions
- Professional quality: no grammar/spelling errors, clear labels with units, readable fonts
- Submit report PDF and MATLAB code separately via Gradescope

## Important Validation Checks

When implementing BEM code, verify:
- C_P never exceeds Betz limit (0.593)
- Power scales as V³ at constant pitch/TSR
- Thrust coefficient remains reasonable (typically C_T < 1.0)
- Induction factors are physical (a should be 0-0.5 range typically)
- Angles of attack stay within airfoil data range
- Units are consistent (m/s, rad/s, radians vs degrees)

## Common Pitfalls

- **Units:** rpm vs rad/s, degrees vs radians, m/s vs mph
- **Convergence:** BEM iteration may not converge without relaxation factor
- **Extrapolation:** Airfoil data beyond stall angle (α > ~15-20°)
- **High induction:** Need Glauert correction when a > 0.4
- **Non-physical results:** C_P > 0.593 indicates implementation error

## Key Assumptions to Document

**Aerodynamic:**
- Steady-state flow (no dynamic effects)
- Atmospheric boundary layer wind shear modeled using power law (α = 0.14)
  - Power law: V(z) = V_ref × (z/z_ref)^α
  - Azimuth-averaged wind speed for each blade element
  - Accounts for rotating blade seeing different heights
  - No turbulence, gusts, or wind direction changes
- Perfect alignment (0° yaw)
- Rigid blades (no aeroelastic deformation)
- 2D airfoil data valid (except tip loss correction)

**Structural:**
- Static loading only (no dynamics or fatigue)
- Elastic behavior (stresses below yield)
- Simple beam theory applicable
- Simplified load cases (not full IEC standards)

## Development Workflow

1. Gather all required data (Canvas conditions, blade geometry, airfoil data, tower specs)
2. Implement and validate BEM solver with Deliverable 1 baseline case
3. Complete aerodynamic deliverables (2-4) with optimization and sweeps
4. Implement tower structural analysis (Deliverable 5)
5. Generate all required figures and results tables
6. Write report ensuring all assumptions and limitations are discussed
