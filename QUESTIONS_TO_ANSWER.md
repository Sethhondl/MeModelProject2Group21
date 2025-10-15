# Questions to Answer for Wind Turbine Project

This document contains all the information you need to gather, research, or request from instructors to complete the wind turbine analysis project. Items are organized by category and priority.

**Legend:**
- ✓ = Information provided in project document
- ? = Needs to be found/calculated/requested
- 🔍 = Can be researched from public sources
- 📋 = Check Canvas for group-specific values
- 👨‍🏫 = Ask instructor/TA if not found elsewhere

---

## 1. Group-Specific Information (From Canvas)

**PRIORITY: HIGH - Check these immediately on Canvas**

### Deliverable 2 Conditions
- [ ] 📋 Wind velocity for pitch sweep [m/s]
- [ ] 📋 Fixed tip speed ratio (λ) for pitch sweep
- [ ] 📋 Any specific range for pitch angle sweep?

### Deliverable 3 Conditions
- [ ] 📋 Wind velocity for 2D optimization [m/s]
- [ ] 📋 Suggested ranges for pitch angle sweep?
- [ ] 📋 Suggested ranges for tip speed ratio sweep?

### Deliverable 4 Conditions
- [ ] 📋 Wind velocity for power limiting (should be between 11-25 m/s)
- [ ] 📋 Any other constraints or specifications?

### General
- [ ] 📋 Project due date
- [ ] 📋 Any appendices added to project document?
- [ ] 📋 Any additional data files posted?

---

## 2. Blade Geometry Data

**PRIORITY: HIGH - Essential for BEM calculations**

### Blade Planform (Radial Distributions)
- [ ] ? **Chord length distribution:** c(r) along blade span
  - Need values at multiple radial stations (e.g., r = 0.1R to 1.0R)
  - Units: meters
  - Typically 15-20 stations minimum

- [ ] ? **Twist angle distribution:** θ_twist(r) along blade span
  - Need values at same radial stations as chord
  - Units: degrees
  - Twist typically decreases from root to tip

- [ ] ? **Blade thickness distribution:** t/c ratio (if needed for detailed analysis)
  - Relative thickness as percentage of chord
  - Affects airfoil selection

### Blade Root/Hub Details
- [ ] ? **Hub radius:** Where blade starts (not at r=0)
  - Typically r_hub ≈ 0.05-0.10 × R
  - Given: R = 48 m, so r_hub ≈ 2-5 m?

- [ ] ? **Number of radial stations:** How finely to discretize blade
  - Recommendation: 20-30 stations for accuracy

### Where to Find This Data:
1. 👨‍🏫 Ask instructors if they have blade data
2. 🔍 Search UMN research papers/theses on C96
3. 🔍 Check if Clipper released blade specifications
4. 👨‍🏫 Request from course appendices
5. Last resort: Use similar turbine as proxy

---

## 3. Airfoil Aerodynamic Data

**PRIORITY: HIGH - Essential for BEM calculations**

### Airfoil Types Used
- [ ] ? **Which DU airfoils are used?**
  - Candidates: DU 93-W-210, DU 91-W2-250, DU 97-W-300, etc.
  - Typically multiple airfoils along span (thicker at root, thinner at tip)

- [ ] ? **Airfoil distribution:** Which airfoil at which radial stations?
  - E.g., r/R = 0-0.3: DU 40%, r/R = 0.3-0.7: DU 30%, r/R = 0.7-1.0: DU 25%

### Lift and Drag Data
For each airfoil used:
- [ ] ? **Lift coefficient data:** C_l(α)
  - Range: α = -10° to 20° (minimum)
  - Resolution: 0.5° to 1° increments
  - Format: Table or polynomial fit

- [ ] ? **Drag coefficient data:** C_d(α)
  - Same range and resolution as C_l

- [ ] ? **Reynolds number:** Re for which C_l and C_d are valid
  - Typical for wind turbines: Re ≈ 1-6 million
  - May need Re corrections if data doesn't match operating conditions

### Airfoil Performance Characteristics
- [ ] ? **Stall angle:** α_stall for each airfoil
- [ ] ? **Maximum C_l:** C_l,max
- [ ] ? **Zero-lift angle:** α_0 (where C_l = 0)

### Where to Find This Data:
1. 🔍 **TU Delft database:** Airfoil data repository
2. 🔍 **XFOIL:** Generate data if airfoil coordinates available
3. 🔍 **Literature:** Wind energy textbooks often include DU airfoil data
4. 👨‍🏫 Ask if instructor can provide or recommend source
5. 🔍 Check University of Illinois UIUC Airfoil Database

---

## 4. Environmental and Operating Conditions

**PRIORITY: MEDIUM - Most provided or standard values**

### Atmospheric Conditions
- [ ] ✓/? **Air density (ρ):** Standard = 1.225 kg/m³
  - Should we use standard or Rosemount, MN specific?
  - Elevation effects? (Rosemount is ~900 ft elevation)
  - Temperature effects?

- [ ] ? **Kinematic viscosity (ν):** For Reynolds number calculation
  - Standard at 15°C: ν ≈ 1.46×10⁻⁵ m²/s

- [ ] ? **Wind profile:** Should we consider wind shear?
  - Power law: V(z) = V_ref × (z/z_ref)^α
  - Or assume uniform wind field?

### Turbulence and Dynamic Effects
- [ ] ? **Do we need to consider turbulence?**
  - Probably not for steady-state analysis
  - But may affect structural loads

- [ ] ? **Dynamic effects:** Unsteady aerodynamics?
  - Likely not needed for this project
  - BEM assumes quasi-steady flow

---

## 5. Tower Structural Specifications

**PRIORITY: HIGH for Deliverable 5**

### Tower Geometry
- [ ] ? **Tower height:** Given as 80 m, but confirm
- [ ] ? **Tower type:** Tubular steel (typical) or other?
- [ ] ? **Cross-section type:** Circular (typical) or polygonal?
- [ ] ? **Base diameter:** D_base [m]
- [ ] ? **Top diameter:** D_top [m]
- [ ] ? **Wall thickness:** t(z) distribution along height
  - Constant or varying?
  - Typical: 20-50 mm for this size turbine
- [ ] ? **Taper type:** Linear, stepped, or other?

### Structural Properties
- [ ] ? **Material:** Steel grade (e.g., S355 structural steel)
- [ ] ? **Young's modulus:** E ≈ 200 GPa (steel)
- [ ] ? **Yield strength:** σ_y ≈ 355 MPa (for S355)
- [ ] ? **Density:** ρ_steel ≈ 7850 kg/m³
- [ ] ? **Poisson's ratio:** ν ≈ 0.3 (steel)
- [ ] ? **Safety factor required:** Typical: FS = 1.5-2.0

### Mass Properties
- [ ] ? **Tower mass:** Total or distribution m(z)
- [ ] ? **Nacelle mass:** m_nacelle [kg]
  - For C96: typically 50-100 tonnes?
- [ ] ? **Rotor mass:** m_rotor [kg]
  - Blades + hub
  - For C96: typically 30-50 tonnes?

### Loading Considerations
- [ ] ? **Wind load on tower:** Drag coefficient C_d,tower
  - Typical for circular cylinder: C_d ≈ 0.6-0.8
- [ ] ? **Load combinations:** IEC standards or simplified?
- [ ] ? **Dynamic amplification:** Consider or use static loads?

### Where to Find This Data:
1. 👨‍🏫 Ask instructor if specifications available
2. 🔍 Search for general Clipper C96 tower specs
3. 🔍 IEC 61400-1 standard (wind turbine design standard)
4. 🔍 Similar turbine as reference (e.g., Vestas V90, GE 2.5)
5. 👨‍🏫 Check if project appendices will provide data

---

## 6. BEM Theory Implementation Details

**PRIORITY: MEDIUM - Need to decide on methods**

### Correction Factors
- [ ] ? **Tip loss model:** Use Prandtl tip loss factor?
  - Formula: F = (2/π)×arccos(exp(-f))
  - Where: f = (B/2)×[(R-r)/(r×sin(φ))]
  - B = number of blades = 3

- [ ] ? **Hub loss:** Include hub loss factor?
  - Similar to tip loss but at root

- [ ] ? **High induction correction:** Use Glauert correction?
  - Needed when axial induction factor a > 0.4
  - Prevents non-physical CT values

### Iteration and Convergence
- [ ] ? **Convergence criteria:** How small must residuals be?
  - Typical: |a_new - a_old| < 1e-5

- [ ] ? **Maximum iterations:** Before declaring non-convergence
  - Typical: 100-500 iterations

- [ ] ? **Relaxation factor:** Under-relaxation for stability?
  - a_new = λ×a_calc + (1-λ)×a_old
  - λ = 0.3-0.5 for stability

### Integration Methods
- [ ] ? **Numerical integration:** How to integrate forces along blade?
  - Trapezoidal rule
  - Simpson's rule
  - Or simple summation

- [ ] ? **Units consistency:** Keep all SI units throughout

---

## 7. Computational Implementation Questions

**PRIORITY: MEDIUM - Design decisions for MATLAB code**

### Code Structure
- [ ] ? **Modular functions or single script?**
  - Recommendation: Separate functions for:
    - BEM solver
    - Airfoil data interpolation
    - Blade geometry interpolation
    - Power/thrust calculation
    - Plotting

- [ ] ? **Data storage:** How to store airfoil and blade data?
  - .mat files
  - .csv files
  - Hardcoded in functions

### Optimization Approaches
- [ ] ? **Deliverable 2 optimization:** How to sweep pitch?
  - Simple loop over pitch values
  - Find maximum C_P

- [ ] ? **Deliverable 3 optimization:** 2D parameter sweep
  - Nested loops (pitch and TSR)
  - Create meshgrid
  - Use built-in optimization? (fminunc, fminsearch)

- [ ] ? **Deliverable 4 iteration:** How to find pitch for power limit?
  - Binary search
  - Newton-Raphson
  - Simple iteration

### Validation and Testing
- [ ] ? **Test cases:** How to validate BEM code?
  - Compare to theoretical Betz limit
  - Check that C_P < 0.593
  - Verify power scales as V³
  - Check thrust coefficient reasonableness

- [ ] ? **Debugging strategy:** What checks to include?
  - Print intermediate values
  - Plot induction factors vs. radius
  - Check angle of attack range

### Performance and Efficiency
- [ ] ? **Vectorization:** Vectorize loops where possible?
- [ ] ? **Computation time:** Is speed a concern?
  - 2D sweep (Del. 3) may be slow
  - Consider coarser initial sweep, then refine

---

## 8. Theory and Fundamental Understanding

**PRIORITY: LOW-MEDIUM - Understand before implementing**

### BEM Theory Questions
- [ ] 🔍 **How does BEM theory work?**
  - Momentum theory component
  - Blade element theory component
  - How they're coupled

- [ ] 🔍 **What are induction factors?**
  - Axial induction factor (a)
  - Tangential induction factor (a')
  - Physical meaning

- [ ] 🔍 **What is the Betz limit?**
  - Maximum theoretical C_P = 16/27 ≈ 0.593
  - Physical explanation

- [ ] 🔍 **Why do we need tip loss corrections?**
  - Finite number of blades
  - Pressure equalization at tip
  - Vortex shedding

### Wind Turbine Operation Questions
- [ ] 🔍 **What are the operating regions?**
  - Region 1: Below cut-in
  - Region 2: Maximum C_P tracking
  - Region 3: Power limiting
  - Cut-out: Above 25 m/s

- [ ] 🔍 **Why pitch blades in Region 3?**
  - Reduce angle of attack
  - Reduce lift force
  - Limit power to rated value

- [ ] 🔍 **What's the relationship between pitch and C_P?**
  - Typically, C_P decreases as pitch increases
  - Optimal pitch often near 0° for Region 2

### Structural Analysis Questions
- [ ] 🔍 **Beam theory fundamentals:**
  - Euler-Bernoulli assumptions
  - Bending stress equation
  - Deflection equations

- [ ] 🔍 **Cantilever beam analysis:**
  - Boundary conditions
  - Point load vs. distributed load
  - Moment and shear diagrams

- [ ] 🔍 **Factor of safety:**
  - Definition: FS = σ_y / σ_max
  - Typical values for wind turbines
  - When is FS adequate?

---

## 9. Assumptions and Limitations to Document

**PRIORITY: MEDIUM - Must discuss in report**

### Aerodynamic Assumptions
- [ ] ? **Steady-state flow:** No dynamic/unsteady effects
- [ ] ? **Uniform wind:** No wind shear, turbulence, or gusts
- [ ] ? **No yaw error:** Turbine perfectly aligned (given as 0°)
- [ ] ? **Rigid blades:** No aeroelastic effects
- [ ] ? **2D airfoil data:** Neglect 3D effects (except tip loss)
- [ ] ? **Reynolds number:** Using data at specific Re, may not exactly match
- [ ] ? **No tower shadow:** Neglect tower wake effect on blades

### Structural Assumptions
- [ ] ? **Static loading:** No dynamic/fatigue effects
- [ ] ? **Elastic behavior:** No plasticity, all stresses below yield
- [ ] ? **Simple beam theory:** Neglect shear deformation (for slender tower)
- [ ] ? **Simplified loading:** May not include all load cases per IEC standards
- [ ] ? **Perfect geometry:** No manufacturing tolerances or defects

### Limitations to Discuss
- [ ] ? **BEM limitations:**
  - Breaks down at very high induction (a > 0.5)
  - Not valid for highly separated flow (deep stall)
  - Quasi-steady assumption

- [ ] ? **Airfoil data accuracy:**
  - If using generic DU data vs. actual blade airfoils
  - Reynolds number effects

- [ ] ? **Structural simplifications:**
  - If using simplified tower geometry
  - If neglecting fatigue
  - If using simple load cases

---

## 10. Figures and Results to Generate

**PRIORITY: MEDIUM - Plan outputs**

### Deliverable 1 Figures
- [ ] ? **Table:** C_P and C_T values at baseline condition
- [ ] ? **Optional:** Radial distribution of forces

### Deliverable 2 Figures
- [ ] ? **Plot:** C_P vs. pitch angle
  - Mark maximum C_P
  - Label optimal pitch angle

- [ ] ? **Table:** Optimal pitch and maximum C_P

### Deliverable 3 Figures
- [ ] ? **Contour plot:** C_P(pitch, TSR)
  - Or 3D surface plot
  - Mark global maximum

- [ ] ? **Table:** Optimal pitch, optimal TSR, maximum C_P

### Deliverable 4 Figures
- [ ] ? **Plot:** Power vs. pitch angle (at given wind speed)
  - Mark 2.5 MW rated power line
  - Indicate required pitch angle

- [ ] ? **Table:** Required pitch, resulting C_P, C_T, power, thrust

### Deliverable 5 Figures
- [ ] ? **Diagram:** Tower with loading (free body diagram)
- [ ] ? **Plot:** Bending stress vs. height
- [ ] ? **Plot:** Deflection vs. height
- [ ] ? **Plot:** Moment diagram (optional)
- [ ] ? **Table:** Maximum stress, location, deflection, factor of safety

### General Quality Checks
- [ ] ? All plots have axis labels with units
- [ ] ? All plots have titles
- [ ] ? All plots have legends (if multiple curves)
- [ ] ? Font sizes are readable
- [ ] ? Colors are distinguishable (avoid red-green)
- [ ] ? Figures referenced in report text

---

## 11. Report Writing Checklist

**PRIORITY: LOW - After analysis complete**

### Content Completeness
- [ ] ? Introduction paragraph
- [ ] ? Background/theory section (as needed)
- [ ] ? All 5 deliverables addressed
- [ ] ? Assumptions discussed
- [ ] ? Limitations discussed
- [ ] ? Conclusions paragraph with qualitative and quantitative summary

### Quality Checks
- [ ] ? Grammar and spelling checked
- [ ] ? Professional tone
- [ ] ? Page limit met (≤10 pages)
- [ ] ? All equations formatted properly
- [ ] ? All symbols defined
- [ ] ? All figures referenced in text
- [ ] ? All figures generated by submitted MATLAB code

### Submission Checklist
- [ ] ? Report PDF ready
- [ ] ? MATLAB code runs without errors
- [ ] ? MATLAB code generates all figures
- [ ] ? Code is well-commented
- [ ] ? Submitted to correct Gradescope portals

---

## 12. Resources to Explore

**PRIORITY: LOW-MEDIUM - Helpful references**

### Primary References (Highly Recommended)
- [ ] 🔍 **Wind Energy Handbook** by Burton et al.
  - Chapter on BEM theory
  - Aerodynamic analysis methods

- [ ] 🔍 **NREL AeroDyn Theory Manual**
  - Detailed BEM implementation
  - Correction factors

- [ ] 🔍 **QBlade Documentation**
  - Good explanation of BEM
  - Online resource

### UMN-Specific Resources
- [ ] 🔍 **EOLOS website:** eolos.umn.edu
- [ ] 🔍 **UMN Conservancy:** Search for theses on C96
- [ ] 🔍 **Research papers:** Search Google Scholar for "University of Minnesota Clipper C96"

### Airfoil Databases
- [ ] 🔍 **TU Delft:** DU airfoil data
- [ ] 🔍 **UIUC Airfoil Database**
- [ ] 🔍 **Airfoil Tools website:** airfoiltools.com

### Wind Turbine Standards
- [ ] 🔍 **IEC 61400-1:** Wind turbine design requirements (if accessible)
- [ ] 🔍 **GL Guidelines:** Germanischer Lloyd wind turbine certification

### MATLAB Resources
- [ ] 🔍 **MATLAB documentation:** Interpolation, optimization, plotting
- [ ] 🔍 **Example BEM codes:** Search GitHub or MATLAB File Exchange

---

## 13. Timeline and Milestones

**PRIORITY: HIGH - Plan your work**

### Week 1: Information Gathering
- [ ] ? Check Canvas for group-specific conditions
- [ ] ? Find/request blade geometry data
- [ ] ? Find/request airfoil data
- [ ] ? Research tower specifications
- [ ] ? Review BEM theory
- [ ] ? Set up MATLAB code structure

### Week 2: BEM Implementation
- [ ] ? Write BEM solver function
- [ ] ? Test and validate BEM code
- [ ] ? Complete Deliverable 1
- [ ] ? Debug and verify results

### Week 3: Optimization Analysis
- [ ] ? Complete Deliverable 2 (pitch sweep)
- [ ] ? Complete Deliverable 3 (2D optimization)
- [ ] ? Complete Deliverable 4 (power limiting)
- [ ] ? Generate all aerodynamic plots

### Week 4: Structural Analysis
- [ ] ? Define tower model
- [ ] ? Calculate loads from aerodynamics
- [ ] ? Perform stress/deflection analysis
- [ ] ? Complete Deliverable 5
- [ ] ? Generate structural plots

### Week 5: Report Writing
- [ ] ? Draft report sections
- [ ] ? Create final figures
- [ ] ? Write introduction and conclusions
- [ ] ? Review assumptions and limitations
- [ ] ? Proofread and edit
- [ ] ? Finalize and submit

**Note:** Adjust timeline based on actual project due date!

---

## 14. Common Pitfalls to Avoid

**PRIORITY: MEDIUM - Learn from common mistakes**

### Technical Pitfalls
- [ ] ? **Units inconsistency:** Mixing m/s, mph, rpm, rad/s, etc.
- [ ] ? **Angle confusion:** Mixing radians and degrees
- [ ] ? **Non-convergence:** BEM solver not converging (use relaxation)
- [ ] ? **Unrealistic C_P:** Getting C_P > 0.593 (check implementation)
- [ ] ? **Negative induction:** Getting a < 0 (check flow angles)
- [ ] ? **Stall region:** Extrapolating airfoil data beyond valid range

### Coding Pitfalls
- [ ] ? **Array dimensions:** Mixing row and column vectors
- [ ] ? **Index errors:** Off-by-one errors in loops
- [ ] ? **Interpolation errors:** Extrapolating instead of interpolating
- [ ] ? **Division by zero:** Check denominators
- [ ] ? **Infinite loops:** Missing convergence check

### Report Pitfalls
- [ ] ? **Too long:** Exceeding 10-page limit
- [ ] ? **Too much code:** Including code listings (don't do this!)
- [ ] ? **Poor figures:** Unreadable axes, no labels, wrong units
- [ ] ? **Missing assumptions:** Not discussing limitations
- [ ] ? **No validation:** Not checking if results make sense
- [ ] ? **Typos:** Grammar and spelling errors

---

## 15. Quick Reference: Key Equations

**PRIORITY: LOW - Reference sheet**

### Power and Thrust Coefficients
```
C_P = P / (0.5 × ρ × A × V³)
C_T = T / (0.5 × ρ × A × V²)
```

### Tip Speed Ratio
```
λ = (ω × R) / V = (2π × n × R) / (60 × V)    [n in rpm]
```

### BEM Key Equations
```
a = axial induction factor
a' = tangential induction factor

V_rel = √[(V(1-a))² + (ωr(1+a'))²]
φ = arctan[V(1-a) / (ωr(1+a'))]
α = φ - (θ_twist + θ_pitch)

dL = 0.5 × ρ × V_rel² × c × C_l × dr
dD = 0.5 × ρ × V_rel² × c × C_d × dr

dT = dL×cos(φ) + dD×sin(φ)    [per blade]
dQ = r × (dL×sin(φ) - dD×cos(φ))    [per blade]

Total thrust: T = B × ∫ dT
Total torque: Q = B × ∫ dQ
Power: P = ω × Q
```

### Prandtl Tip Loss
```
f = (B/2) × [(R-r) / (r×sin(φ))]
F = (2/π) × arccos(exp(-f))

Multiply forces by F to account for tip loss
```

### Structural Analysis
```
Bending stress: σ = M×c / I
where M = moment, c = distance to outer fiber, I = moment of inertia

For circular tube: I = π/64 × (D_outer⁴ - D_inner⁴)

Deflection (cantilever): δ = F×L³ / (3×E×I)    [point load at end]

Factor of safety: FS = σ_y / σ_max
```

---

## Summary: Most Critical Items

**START HERE:**

1. ✅ **Canvas:** Get group-specific conditions for Deliverables 2-4
2. ✅ **Blade Data:** Find chord c(r) and twist θ(r) distributions
3. ✅ **Airfoil Data:** Get C_l(α) and C_d(α) for DU airfoils
4. ✅ **Tower Specs:** Find geometry and material properties
5. ✅ **BEM Theory:** Understand fundamentals before coding
6. ✅ **Start Early:** Allow time for debugging and iteration

**Good luck with your project!**
