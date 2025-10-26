
%% Deliverable 6: BEM Validation
try
    fprintf('\nRunning Deliverable 6: BEM Thrust Validation\n');
    fprintf('************************************************************\n');
    results_6 = deliverable_6();
    fprintf('✓ Deliverable 6 completed successfully\n');
catch ME
    fprintf('✗ Deliverable 6 failed: %s\n', ME.message);
    rethrow(ME);
end

function results = deliverable_6()
% DELIVERABLE_6 BEM Solver Validation - Thrust Force Analysis
%
% This deliverable validates the BEM solver's thrust predictions by:
%   1. Testing thrust at 0° pitch (no power limiting)
%   2. Comparing thrust across pitch angles
%   3. Checking against expected thrust coefficients
%   4. Identifying potential under-prediction issues
%
% Output:
%   results - Structure containing validation results
%
% Author: First Run Prototype
% Date: October 26, 2025

fprintf('\n=== DELIVERABLE 6: BEM Thrust Validation ===\n');

%% Load turbine specifications and data
addpath('../data');
addpath('../bem_solver');

specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

%% Test conditions
V_wind = 18;          % Wind velocity [m/s] - same as Deliverable 4
rpm = 15.5;           % Maximum rotational velocity [rpm]
omega = rpm * 2 * pi / 60;

fprintf('\n--- Test Conditions ---\n');
fprintf('  Wind Velocity: %.2f m/s\n', V_wind);
fprintf('  Rotor Speed: %.2f rpm (%.3f rad/s)\n', rpm, omega);
fprintf('  Swept Area: %.1f m²\n', specs.swept_area);
fprintf('  Air Density: %.2f kg/m³\n', specs.air_density);

%% Test 1: Zero Pitch (Baseline)
fprintf('\n=== TEST 1: Zero Pitch (No Power Limiting) ===\n');
fprintf('Running BEM at 0° pitch...\n');

bem_0deg = BEM_solver(V_wind, omega, 0, specs, r, chord, twist, airfoil_db, airfoil_names);

fprintf('\nResults at 0° Pitch:\n');
fprintf('  Power: %.3f MW\n', bem_0deg.Power / 1e6);
fprintf('  Thrust: %.1f kN\n', bem_0deg.Thrust / 1e3);
fprintf('  Cp: %.4f\n', bem_0deg.Cp);
fprintf('  Ct: %.4f\n', bem_0deg.Ct);
fprintf('  TSR: %.3f\n', bem_0deg.TSR);

% Calculate expected thrust ranges
T_ref = 0.5 * specs.air_density * specs.swept_area * V_wind^2;
fprintf('\nReference Dynamic Pressure:\n');
fprintf('  q = 0.5 × ρ × A × V²\n');
fprintf('  q = 0.5 × %.2f × %.1f × %.1f² = %.1f kN\n', ...
    specs.air_density, specs.swept_area, V_wind, T_ref / 1e3);

fprintf('\nExpected Thrust Ranges:\n');
fprintf('  Typical Ct at high wind: 0.4 - 0.6\n');
fprintf('  Expected thrust: %.1f - %.1f kN\n', ...
    0.4 * T_ref / 1e3, 0.6 * T_ref / 1e3);

if bem_0deg.Thrust < 0.3 * T_ref
    fprintf('  ⚠ WARNING: Thrust is LOW (< 30%% of reference)\n');
elseif bem_0deg.Thrust > 0.7 * T_ref
    fprintf('  ⚠ WARNING: Thrust is HIGH (> 70%% of reference)\n');
else
    fprintf('  ✓ Thrust is within expected range\n');
end

%% Test 2: Pitch Sweep
fprintf('\n=== TEST 2: Pitch Angle Sweep ===\n');
pitch_angles = [0, 5, 10, 15, 17, 20, 25];
n_pitch = length(pitch_angles);

Power_sweep = zeros(n_pitch, 1);
Thrust_sweep = zeros(n_pitch, 1);
Cp_sweep = zeros(n_pitch, 1);
Ct_sweep = zeros(n_pitch, 1);

fprintf('Sweeping pitch angles from 0° to 25°...\n');
warning('off', 'BEM:AlphaOutOfRange');

for i = 1:n_pitch
    pitch = pitch_angles(i);
    bem_temp = BEM_solver(V_wind, omega, pitch, specs, r, chord, twist, airfoil_db, airfoil_names);
    
    Power_sweep(i) = bem_temp.Power;
    Thrust_sweep(i) = bem_temp.Thrust;
    Cp_sweep(i) = bem_temp.Cp;
    Ct_sweep(i) = bem_temp.Ct;
end

warning('on', 'BEM:AlphaOutOfRange');

fprintf('\nPitch Sweep Results:\n');
fprintf('  Pitch [°]  |  Power [MW]  |  Thrust [kN]  |   Cp    |   Ct   \n');
fprintf('  ---------------------------------------------------------------\n');
for i = 1:n_pitch
    fprintf('    %5.1f    |    %6.3f    |    %7.1f    | %6.4f  | %6.4f\n', ...
        pitch_angles(i), Power_sweep(i)/1e6, Thrust_sweep(i)/1e3, ...
        Cp_sweep(i), Ct_sweep(i));
end

%% Test 3: Thrust Reduction Analysis
fprintf('\n=== TEST 3: Thrust Reduction Analysis ===\n');

thrust_0deg = Thrust_sweep(1);
thrust_17deg = Thrust_sweep(find(pitch_angles == 17));

thrust_reduction_pct = (1 - thrust_17deg/thrust_0deg) * 100;
ct_reduction_pct = (1 - Ct_sweep(find(pitch_angles == 17))/Ct_sweep(1)) * 100;

fprintf('Comparison: 0° vs 17° Pitch:\n');
fprintf('  Thrust at 0°:  %.1f kN (Ct = %.4f)\n', thrust_0deg/1e3, Ct_sweep(1));
fprintf('  Thrust at 17°: %.1f kN (Ct = %.4f)\n', thrust_17deg/1e3, Ct_sweep(find(pitch_angles == 17)));
fprintf('  Reduction:     %.1f%% thrust, %.1f%% Ct\n', thrust_reduction_pct, ct_reduction_pct);

fprintf('\nPhysical Expectation:\n');
fprintf('  Pitching reduces power significantly (target: limit to 2.5 MW)\n');
fprintf('  BUT thrust should NOT drop as much (drag increases at high pitch)\n');
fprintf('  Typical: 40-60%% thrust reduction for 80-90%% power reduction\n');

power_reduction_pct = (1 - Power_sweep(find(pitch_angles == 17))/Power_sweep(1)) * 100;
fprintf('  Your results: %.1f%% power reduction, %.1f%% thrust reduction\n', ...
    power_reduction_pct, thrust_reduction_pct);

if thrust_reduction_pct > 70
    fprintf('  ⚠ WARNING: Thrust reduction seems excessive!\n');
    fprintf('  → Possible issue: Drag under-predicted at high pitch angles\n');
    fprintf('  → Check: Airfoil data extrapolation beyond stall\n');
end

%% Test 4: Structural FOS Calculation
fprintf('\n=== TEST 4: Expected Factor of Safety ===\n');

% Use simplified tower stress calculation
% σ = M × c / I ≈ (F × H) × (D/2) / I
% For typical tower: σ ∝ Thrust

sigma_yield = specs.tower.yield_strength;  % Pa

fprintf('If thrust at 0° pitch were used in Deliverable 5:\n');
thrust_ratio = thrust_0deg / thrust_17deg;
expected_stress = 29.73 * thrust_ratio;  % Scale from current stress
expected_FOS = sigma_yield / (expected_stress * 1e6);

fprintf('  Thrust multiplier: %.2fx higher\n', thrust_ratio);
fprintf('  Expected stress: %.1f MPa (vs current 29.7 MPa)\n', expected_stress);
fprintf('  Expected FOS: %.2f (vs current 11.6)\n', expected_FOS);

if expected_FOS >= 1.5 && expected_FOS <= 4.0
    fprintf('  ✓ Expected FOS would be in reasonable range (1.5-4.0)\n');
else
    fprintf('  ⚠ Even with corrected thrust, FOS may be outside typical range\n');
end

%% Test 5: Angle of Attack Analysis
fprintf('\n=== TEST 5: Angle of Attack Analysis ===\n');

% Run BEM at 17° and examine alpha distribution
bem_17deg = BEM_solver(V_wind, omega, 17, specs, r, chord, twist, airfoil_db, airfoil_names);

fprintf('Angle of Attack Distribution at 17° Pitch:\n');
fprintf('  Station   |  Radius [m]  |  Alpha [°]  |   Cl   |   Cd   \n');
fprintf('  ------------------------------------------------------------\n');

% Show every 5th station
for i = 1:5:length(r)
    if r(i) > 10  % Skip hub region
        fprintf('    %2d      |     %5.1f     |   %7.2f   | %6.3f | %6.4f\n', ...
            i, r(i), bem_17deg.alpha(i), bem_17deg.Cl(i), bem_17deg.Cd(i));
    end
end

% Check for extreme angles
alpha_min = min(bem_17deg.alpha(r > 10));
alpha_max = max(bem_17deg.alpha(r > 10));

fprintf('\nAngle of Attack Range (excluding hub):\n');
fprintf('  Min: %.2f°\n', alpha_min);
fprintf('  Max: %.2f°\n', alpha_max);

if alpha_min < -10 || alpha_max > 20
    fprintf('  ⚠ WARNING: Angles outside typical airfoil data range [-10°, 20°]\n');
    fprintf('  → Airfoil coefficients may be clamped/extrapolated\n');
    fprintf('  → This can under-predict drag at high angles\n');
end

%% Test 6: Expected Thrust from Literature
fprintf('\n=== TEST 6: Literature Comparison ===\n');

fprintf('Typical thrust coefficients for MW-scale turbines:\n');
fprintf('  At rated wind (11 m/s, 0° pitch):     Ct = 0.7 - 0.85\n');
fprintf('  At high wind (18 m/s, 0° pitch):      Ct = 0.5 - 0.65\n');
fprintf('  At high wind (18 m/s, 15-20° pitch):  Ct = 0.25 - 0.40\n');

fprintf('\nYour Results:\n');
fprintf('  At 18 m/s, 0° pitch:   Ct = %.4f\n', Ct_sweep(1));
fprintf('  At 18 m/s, 17° pitch:  Ct = %.4f\n', Ct_sweep(find(pitch_angles == 17)));

if Ct_sweep(1) < 0.4
    fprintf('  ⚠ 0° pitch Ct is LOW compared to literature\n');
end
if Ct_sweep(find(pitch_angles == 17)) < 0.2
    fprintf('  ⚠ 17° pitch Ct is LOW compared to literature\n');
end

%% Package results
results = struct();
results.V_wind = V_wind;
results.rpm = rpm;
results.pitch_angles = pitch_angles;
results.Power_sweep = Power_sweep;
results.Thrust_sweep = Thrust_sweep;
results.Cp_sweep = Cp_sweep;
results.Ct_sweep = Ct_sweep;
results.bem_0deg = bem_0deg;
results.bem_17deg = bem_17deg;
results.thrust_reduction_pct = thrust_reduction_pct;
results.expected_FOS = expected_FOS;

%% Summary and Recommendations
fprintf('\n=== SUMMARY AND RECOMMENDATIONS ===\n');

issues_found = 0;

if bem_0deg.Thrust < 0.3 * T_ref
    fprintf('❌ Issue 1: Thrust at 0° pitch is suspiciously low\n');
    issues_found = issues_found + 1;
end

if thrust_reduction_pct > 70
    fprintf('❌ Issue 2: Thrust drops too much with pitching (>70%%)\n');
    issues_found = issues_found + 1;
end

if alpha_min < -10 || alpha_max > 20
    fprintf('❌ Issue 3: Angles of attack exceed airfoil data range\n');
    fprintf('   → Recommendation: Implement post-stall drag model\n');
    issues_found = issues_found + 1;
end

if Ct_sweep(1) < 0.4
    fprintf('❌ Issue 4: Thrust coefficient lower than literature values\n');
    issues_found = issues_found + 1;
end

if issues_found == 0
    fprintf('✓ No major issues detected - BEM predictions appear reasonable\n');
else
    fprintf('\n%d potential issues identified.\n', issues_found);
    fprintf('\nLikely cause: Airfoil data extrapolation at high pitch angles\n');
    fprintf('Solution options:\n');
    fprintf('  1. Extend airfoil data to ±90° using Viterna-Corrigan method\n');
    fprintf('  2. Implement flat-plate theory for |alpha| > 20°\n');
    fprintf('  3. Use post-stall drag model (Cd = 1.2-1.5 for deep stall)\n');
end

fprintf('\n');

end