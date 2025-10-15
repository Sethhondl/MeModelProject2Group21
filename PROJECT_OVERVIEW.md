# Project 2: Wind Turbine Analysis - Overview

**Course:** ME 4053 - Fall 2025
**Subject:** UMN Clipper C96 2.5 MW Wind Turbine
**Location:** Rosemount, Minnesota
**Instructors:** M. Anderson & E. Severson
**Due Date:** 10/31/2025

---

## Project Context

This project focuses on analyzing the University of Minnesota's 2.5 MW Clipper Liberty C96 wind turbine located at the EOLOS Wind Energy Research Station in Rosemount, Minnesota. The course theme is energy conversion and storage, and this project requires modeling various mechanical components of this operational research turbine.

**Key Difference from Project 1:** Unlike Project 1, this project is more open-ended. You must determine what additional information, theory, and background knowledge are necessary to complete the analysis. Teams are expected to independently research and request information as needed.

---

## Turbine Specifications

### Basic Parameters (from Project Document)

| Parameter | Value | Notes |
|-----------|-------|-------|
| **Turbine Model** | Clipper Liberty C96 | - |
| **Rated Power** | 2.5 MW | Maximum power output |
| **Blade/Rotor Radius** | 48 m | Rotor diameter = 96 m |
| **Hub Height** | 80.4 m | Height to rotor center |
| **Cut-In Speed** | 4 m/s | Minimum wind speed for operation |
| **Rated Speed** | 11 m/s | Wind speed at rated power |
| **Cut-Out Speed** | 25 m/s | Maximum safe wind speed |
| **Rotor Speed** | 9.6 - 15.5 rpm | Variable speed operation |
| **Number of Blades** | 3 | - |
| **Configuration** | Upwind, pitch-controlled | - |
| **Yaw Angle** | 0° | Fixed for this analysis |

### Additional Specifications (from Research)

- **Blade Length:** 46.7 m (C96 version)
- **Rotor Swept Area:** 7,238 m²
- **Total Height:** ~415 feet (126.5 m) from base to blade tip
- **Tower Height:** 80 m (263 feet)
- **Airfoil Series:** DU-series (Delft University airfoils)
- **Control System:** Variable speed, pitch regulated
- **Orientation:** Horizontal axis, upwind
- **Research Facility:** EOLOS Wind Energy Research Consortium with 130-m meteorological tower

---

## Project Deliverables

### Deliverable 1: Baseline Performance Calculation

**Objective:** Calculate aerodynamic performance coefficients at specified conditions

**Given Conditions:**
- Wind velocity: 10 m/s
- Rotational velocity: 14 rpm
- Pitch angle: 0°

**Calculate:**
- **Coefficient of Power (C_P):** Ratio of actual power extracted to available wind power
  - C_P = P / (0.5 × ρ × A × V³)
  - Betz limit: C_P,max ≈ 0.593 (theoretical maximum)
- **Coefficient of Thrust (C_T):** Ratio of thrust force to wind dynamic pressure force
  - C_T = T / (0.5 × ρ × A × V²)

**Approach:**
- Implement Blade Element Momentum (BEM) theory
- Requires blade geometry and airfoil data
- Must account for tip losses and hub losses

---

### Deliverable 2: Pitch Angle Optimization (Fixed TSR)

**Objective:** Find optimal blade pitch angle for maximum power coefficient

**Given (Group-Specific from Canvas):**
- Wind velocity: [CHECK CANVAS]
- Tip speed ratio (λ): [CHECK CANVAS]

**Process:**
1. Define pitch angle sweep range (e.g., -5° to 20°)
2. For each pitch angle, calculate C_P using BEM theory
3. Plot C_P vs. pitch angle
4. Identify pitch angle that maximizes C_P

**Tip Speed Ratio:**
- λ = (ω × R) / V
- Where: ω = angular velocity [rad/s], R = rotor radius [m], V = wind speed [m/s]

---

### Deliverable 3: Full Optimization (Pitch & TSR)

**Objective:** Find optimal combination of pitch angle and tip speed ratio

**Given (Group-Specific from Canvas):**
- Wind velocity: [CHECK CANVAS]

**Process:**
1. Define sweep ranges:
   - Pitch angle: e.g., -5° to 20°
   - Tip speed ratio: e.g., 4 to 12
2. Create 2D parameter space
3. Calculate C_P for each combination
4. Generate contour plot or 3D surface plot
5. Identify global maximum C_P and corresponding parameters

**Expected Outputs:**
- Optimal pitch angle (β_opt)
- Optimal tip speed ratio (λ_opt)
- Maximum C_P achieved
- Visualization (contour or surface plot)

---

### Deliverable 4: Power Limiting Control

**Objective:** Determine pitch control strategy to prevent overpower

**Given (Group-Specific from Canvas):**
- Wind velocity: [CHECK CANVAS] (between rated and cut-out speed)
- Rotational velocity: 15.5 rpm (maximum)

**Context:**
- Between rated speed (11 m/s) and cut-out speed (25 m/s), the turbine must limit power to 2.5 MW
- This is achieved by pitching blades to reduce C_P
- Called "Region 3" or "power regulation" operation

**Process:**
1. Calculate power at given wind speed with 0° pitch
2. If power > 2.5 MW, increase pitch angle iteratively
3. Find minimum pitch angle that keeps power ≤ 2.5 MW
4. Verify thrust coefficient remains reasonable

**Output:**
- Required pitch angle (β_control)
- Resulting C_P and C_T
- Power and thrust forces at this condition

---

### Deliverable 5: Tower Structural Analysis

**Objective:** Perform structural analysis of tower under loading from Deliverable 4

**Loading Conditions:**
- Use wind speed and pitch angle from Deliverable 4
- Calculate aerodynamic forces and moments at rotor
- Consider tower as cantilever beam

**Analysis Requirements:**

1. **Load Calculation:**
   - Thrust force: F_T = C_T × 0.5 × ρ × A × V²
   - Moment at tower base: M = F_T × (hub height)
   - Consider distributed wind load on tower
   - Include turbine nacelle weight

2. **Structural Analysis:**
   - Tower geometry (need to research/request)
   - Material properties (typically steel tube)
   - Stress analysis (bending, axial, shear)
   - Deflection analysis
   - Factor of safety calculation
   - Natural frequency (if time permits)

3. **Modeling Approach:**
   - Beam theory (Euler-Bernoulli)
   - FEA approach (optional/advanced)
   - Consider tapered tower geometry
   - Account for varying cross-section

**Output:**
- Maximum stress locations and values
- Tower tip deflection
- Factor of safety
- Stress distribution plot
- Deflection profile

---

## Methodology Overview

### Aerodynamic Analysis (BEM Theory)

**Blade Element Momentum Theory** combines:
1. **Momentum Theory:** Conservation of mass/momentum through rotor disc
2. **Blade Element Theory:** Aerodynamic forces on individual blade sections

**Key Steps:**
1. Divide blade into radial elements
2. For each element:
   - Calculate local flow angles
   - Determine angle of attack
   - Look up C_l and C_d from airfoil data
   - Calculate local forces (lift, drag, thrust, torque)
   - Apply corrections (tip loss, hub loss, Prandtl factor)
3. Solve iteratively for induction factors (a, a')
4. Integrate forces along blade span
5. Calculate total power and thrust
6. Compute C_P and C_T

**Key Equations:**
- Induction factors: a (axial), a' (tangential)
- Local velocity: V_rel = √[(V(1-a))² + (ωr(1+a'))²]
- Angle of attack: α = φ - (θ_twist + θ_pitch)
- Flow angle: φ = arctan[V(1-a) / (ωr(1+a'))]

**Corrections Needed:**
- Prandtl tip loss factor
- Glauert correction for high induction
- Yaw misalignment (set to 0° for this project)

---

### Structural Analysis Approach

**Tower Modeling:**
1. **Geometry:**
   - Cantilever beam (fixed at base)
   - Tapered circular cross-section (typical)
   - Need: diameter(s), wall thickness, height

2. **Loading:**
   - Point load at top (thrust force)
   - Distributed load (wind on tower + self-weight)
   - Nacelle + rotor weight

3. **Analysis Methods:**
   - **Hand calculations:** Beam bending equations
   - **MATLAB:** Discretized beam elements
   - **Advanced:** FEA (if required)

4. **Material Properties Needed:**
   - Young's modulus (E)
   - Yield strength (σ_y)
   - Density (ρ_steel)
   - Poisson's ratio (ν)

**Key Equations:**
- Bending stress: σ = M×c / I
- Deflection: δ = F×L³ / (3×E×I) (simplified)
- Factor of safety: FS = σ_y / σ_max

---

## Key Concepts and Theory

### Wind Power Fundamentals

**Available Power in Wind:**
- P_wind = 0.5 × ρ × A × V³
- ρ = air density ≈ 1.225 kg/m³ (sea level, 15°C)
- A = swept area = π × R²
- V = wind velocity

**Betz Limit:**
- Maximum theoretical C_P = 16/27 ≈ 0.593
- Real turbines: C_P ≈ 0.4-0.5 (max)

### Tip Speed Ratio (λ)
- λ = ω×R / V = (2πn×R) / (60×V) [if n in rpm]
- Optimal λ ≈ 7-9 for modern 3-blade turbines
- Low λ: High torque, low speed (e.g., water pumping)
- High λ: Low torque, high speed (e.g., electricity generation)

### Blade Pitch Control
- **Region 1** (V < cut-in): Turbine off
- **Region 2** (cut-in < V < rated): Pitch for max C_P (often β ≈ 0°)
- **Region 3** (rated < V < cut-out): Pitch to limit power
- **Cut-out** (V > 25 m/s): Feather blades, stop turbine

### Airfoil Data
- Need: C_l(α) and C_d(α) for DU-series airfoils
- Typically varies with Reynolds number
- Range: α ≈ -10° to 20° (stall region)

---

## Report Requirements

### Format
- **Style:** Executive summary
- **Length:** 6-8 pages (recommended), 10 pages maximum
- **Tone:** Professional engineering report
- **Quality:** No grammar or spelling errors

### Required Sections

1. **Introduction**
   - Project overview
   - Brief description of report contents

2. **Background/Theory** (as needed)
   - BEM theory overview
   - Structural analysis approach
   - Key assumptions

3. **Results for Each Deliverable**
   - Clear presentation of calculations
   - Figures and plots (generated by MATLAB)
   - Tables of key values
   - Discussion of results

4. **Assumptions and Limitations**
   - What was assumed and why
   - Limitations of methods used
   - Uncertainty discussion

5. **Conclusions**
   - Key findings (qualitative and quantitative)
   - Summary of all deliverables
   - Engineering insights

### Figures and Code
- All figures must be generated by submitted MATLAB code
- Do NOT include code listings in report
- Submit MATLAB code separately via Gradescope
- Figures should be professional quality with:
  - Clear labels and units
  - Legends where appropriate
  - Proper titles
  - Readable font sizes

---

## Implementation Strategy

### Phase 1: Information Gathering
1. Review BEM theory resources
2. Find/request blade geometry data
3. Obtain airfoil C_l and C_d data
4. Research tower specifications
5. Get group-specific conditions from Canvas

### Phase 2: BEM Implementation
1. Write MATLAB function for BEM solver
2. Test with known conditions
3. Implement corrections (tip loss, etc.)
4. Validate results (check against Betz limit, etc.)

### Phase 3: Complete Deliverables 1-3
1. Calculate baseline C_P and C_T (Del. 1)
2. Implement pitch sweep (Del. 2)
3. Implement 2D optimization (Del. 3)
4. Generate all aerodynamic plots

### Phase 4: Power Control Analysis
1. Implement power calculation
2. Find pitch angle for power limiting
3. Document control strategy

### Phase 5: Structural Analysis
1. Define tower geometry
2. Calculate loads from aerodynamics
3. Perform stress and deflection analysis
4. Generate structural plots

### Phase 6: Report Writing
1. Draft all sections
2. Create final figures
3. Review and edit
4. Final submission

---

## Resources and References

### Key Concepts to Research
- Blade Element Momentum theory
- DU-series airfoils
- Wind turbine control strategies
- Beam theory and structural analysis
- Prandtl tip loss factor
- Glauert correction

### Useful Sources
- Wind Energy Handbook (Burton et al.)
- NREL reports and technical documents
- AeroDyn theory manual
- University research papers on Clipper C96
- QBlade documentation (BEM explanation)

### UMN EOLOS Resources
- EOLOS Wind Energy Research Consortium website
- UMN Conservancy repository (theses on C96)
- Published papers on the UMN turbine

---

## Questions to Ask Instructor/TA

See **QUESTIONS_TO_ANSWER.md** for comprehensive list of information needed.

Key items to clarify:
1. Group-specific conditions for Deliverables 2-4
2. Availability of blade geometry data
3. Tower structural specifications
4. Expected level of detail for structural analysis
5. Computational tools/methods preferences

---

## Timeline Considerations

- **Start Early:** Information gathering takes time
- **Iterative Process:** BEM code requires debugging/validation
- **Group Coordination:** Canvas conditions are group-specific
- **Report Quality:** Allow time for writing and revision
- **Code Submission:** Ensure code is well-commented and runs

---

## Success Criteria

Your analysis should demonstrate:
1. **Understanding:** Clear grasp of BEM theory and structural mechanics
2. **Implementation:** Working MATLAB code that produces results
3. **Validation:** Results that make physical sense (check limits, trends)
4. **Completeness:** All 5 deliverables thoroughly addressed
5. **Communication:** Clear, concise, professional report
6. **Critical Thinking:** Discussion of assumptions and limitations

---

## Notes

- This is a research turbine with published data available
- Check University of Minnesota conservation repository
- Look for papers by UMN researchers (Simley, Pao, Sanz-Corretge)
- EOLOS facility has extensive instrumentation
- Real operational data may be available for validation

**Good luck with your wind turbine analysis!**
