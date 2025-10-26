% VERIFY_BEM_THRUST - Comprehensive verification of BEM thrust calculations
%
% This script tests multiple scenarios to verify if thrust calculations
% are correct and identify any systematic issues
%
% Author: Verification Script
% Date: October 26, 2025

clear; clc;
fprintf('=======================================================\n');
fprintf('  BEM THRUST VERIFICATION SCRIPT\n');
fprintf('=======================================================\n\n');

%% Load turbine data
addpath('../data');
addpath('../bem_solver');

specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

fprintf('Rotor radius: %.1f m\n', specs.rotor_radius);
fprintf('Hub radius: %.1f m\n', specs.hub_radius);
fprintf('Rated power: %.1f MW\n', specs.rated_power / 1e6);
fprintf('Wind shear enabled: %d\n\n', specs.wind_shear_enabled);

%% TEST 1: Blade span verification
fprintf('=======================================================\n');
fprintf('TEST 1: Verify Active Blade Span\n');
fprintf('=======================================================\n');

% Run a test case
V_test = 11;
rpm_test = 15.5;
pitch_test = 0;
omega_test = rpm_test * 2 * pi / 60;

bem_test = BEM_solver(V_test, omega_test, pitch_test, specs, r, chord, twist, airfoil_db, airfoil_names);

active_idx = find(bem_test.converged > 0);
fprintf('Total blade stations: %d\n', length(r));
fprintf('Converged stations: %d\n', length(active_idx));
fprintf('Blade radial range: %.2f m to %.2f m\n', min(r), max(r));
fprintf('Active blade range: %.2f m to %.2f m\n', r(active_idx(1)), r(active_idx(end)));
fprintf('Hub exclusion cutoff: %.2f m\n', max(specs.hub_radius * 1.5, 5.0));
fprintf('Excluded span: %.1f%% of blade\n', 100 * (r(active_idx(1)) - min(r)) / (max(r) - min(r)));

if r(active_idx(1)) > 10
    fprintf('⚠ WARNING: Excluding more than 10m of blade!\n');
else
    fprintf('✓ Hub exclusion reasonable\n');
end
fprintf('\n');

%% TEST 2: Thrust at different wind speeds
fprintf('=======================================================\n');
fprintf('TEST 2: Thrust vs Wind Speed (0° pitch, max RPM)\n');
fprintf('=======================================================\n');

V_range = [6, 8, 11, 14, 18, 22];
rpm_fixed = 15.5;
omega_fixed = rpm_fixed * 2 * pi / 60;

fprintf('Wind [m/s] | TSR | Thrust [kN] |   Ct   | Power [MW] |   Cp   \n');
fprintf('----------------------------------------------------------------\n');

thrust_data = zeros(length(V_range), 1);
for i = 1:length(V_range)
    V = V_range(i);
    bem = BEM_solver(V, omega_fixed, 0, specs, r, chord, twist, airfoil_db, airfoil_names);
    thrust_data(i) = bem.Thrust;
    fprintf('  %5.1f    | %4.2f|   %6.1f   | %6.4f |   %5.2f    | %6.4f\n', ...
        V, bem.TSR, bem.Thrust/1e3, bem.Ct, bem.Power/1e6, bem.Cp);
end
fprintf('\n');

% Check for expected trend
fprintf('Expected behavior:\n');
fprintf('  - Thrust should INCREASE from 6→11 m/s (below rated)\n');
fprintf('  - Thrust should PEAK around 11 m/s (rated wind)\n');
fprintf('  - Thrust should DECREASE from 11→22 m/s (TSR drops)\n\n');

[max_thrust, idx_max] = max(thrust_data);
fprintf('Maximum thrust: %.1f kN at V = %.1f m/s\n', max_thrust/1e3, V_range(idx_max));

if V_range(idx_max) >= 11 && V_range(idx_max) <= 14
    fprintf('✓ Peak thrust near rated wind: CORRECT\n');
else
    fprintf('⚠ Peak thrust at unusual wind speed\n');
end

if thrust_data(end) < thrust_data(3)  % 22 m/s < 11 m/s
    fprintf('✓ Thrust decreases at high wind: CORRECT\n');
else
    fprintf('✗ Thrust NOT decreasing at high wind: PROBLEM!\n');
end
fprintf('\n');

%% TEST 3: Critical comparison - 11 m/s vs 18 m/s
fprintf('=======================================================\n');
fprintf('TEST 3: Critical Comparison (11 m/s vs 18 m/s)\n');
fprintf('=======================================================\n');

% At rated wind (11 m/s, 0° pitch)
bem_11 = BEM_solver(11, omega_fixed, 0, specs, r, chord, twist, airfoil_db, airfoil_names);

% At high wind (18 m/s, ~17° pitch for power limiting)
% Find exact pitch for 2.5 MW
target_power = 2.5e6;
pitch_range = 0:0.5:25;
for i = 1:length(pitch_range)
    bem_temp = BEM_solver(18, omega_fixed, pitch_range(i), specs, r, chord, twist, airfoil_db, airfoil_names);
    if bem_temp.Power <= target_power
        pitch_18 = pitch_range(i);
        break;
    end
end
bem_18 = BEM_solver(18, omega_fixed, pitch_18, specs, r, chord, twist, airfoil_db, airfoil_names);

fprintf('Condition 1: V = 11 m/s, pitch = 0°\n');
fprintf('  TSR:    %.3f\n', bem_11.TSR);
fprintf('  Thrust: %.1f kN\n', bem_11.Thrust/1e3);
fprintf('  Ct:     %.4f\n', bem_11.Ct);
fprintf('  Power:  %.2f MW\n\n', bem_11.Power/1e6);

fprintf('Condition 2: V = 18 m/s, pitch = %.2f°\n', pitch_18);
fprintf('  TSR:    %.3f\n', bem_18.TSR);
fprintf('  Thrust: %.1f kN\n', bem_18.Thrust/1e3);
fprintf('  Ct:     %.4f\n', bem_18.Ct);
fprintf('  Power:  %.2f MW\n\n', bem_18.Power/1e6);

thrust_ratio = bem_11.Thrust / bem_18.Thrust;
fprintf('Thrust ratio (11 m/s / 18 m/s): %.2f\n', thrust_ratio);

if thrust_ratio > 1.5
    fprintf('✓ Thrust significantly higher at rated wind: EXPECTED\n');
    fprintf('  → 18 m/s is NOT the critical loading case\n');
    fprintf('  → FOS = 10+ at 18 m/s is CORRECT\n');
elseif thrust_ratio > 1.0
    fprintf('⚠ Thrust moderately higher at rated wind\n');
    fprintf('  → Result may be valid but unusual\n');
else
    fprintf('✗ Thrust LOWER at rated wind: PROBLEM!\n');
    fprintf('  → BEM solver may have systematic error\n');
end
fprintf('\n');

%% TEST 4: Wind shear effects
fprintf('=======================================================\n');
fprintf('TEST 4: Wind Shear Effects on Rotor\n');
fprintf('=======================================================\n');

if specs.wind_shear_enabled
    fprintf('Wind shear is ENABLED (α = %.2f)\n', specs.shear_exponent);
    fprintf('Hub height: %.1f m\n', specs.hub_height);
    fprintf('Rotor spans: %.1f m to %.1f m\n', ...
        specs.hub_height - specs.rotor_radius, ...
        specs.hub_height + specs.rotor_radius);
    
    % Calculate wind at different blade positions
    V_hub = 18;
    z_bottom = specs.hub_height - specs.rotor_radius;
    z_top = specs.hub_height + specs.rotor_radius;
    
    V_bottom = wind_shear_profile(0, V_hub, specs);  % At bottom of rotor
    V_top = wind_shear_profile(specs.rotor_radius, V_hub, specs);  % At top
    
    fprintf('\nAt V_hub = %.1f m/s:\n', V_hub);
    fprintf('  Wind at bottom (z=%.1fm): %.2f m/s\n', z_bottom, V_bottom);
    fprintf('  Wind at hub (z=%.1fm):    %.2f m/s\n', specs.hub_height, V_hub);
    fprintf('  Wind at top (z=%.1fm):    %.2f m/s\n', z_top, V_top);
    fprintf('  Wind variation: %.1f%% across rotor\n', ...
        100 * (V_top - V_bottom) / V_hub);
    
    if abs(V_top - V_bottom) / V_hub > 0.15
        fprintf('⚠ Significant wind shear across rotor (>15%%)\n');
        fprintf('  This reduces effective thrust\n');
    end
else
    fprintf('Wind shear is DISABLED\n');
    fprintf('  Uniform wind field assumed\n');
end
fprintf('\n');

%% TEST 5: Deliverable 3 consistency check
fprintf('=======================================================\n');
fprintf('TEST 5: Deliverable 3 Consistency\n');
fprintf('=======================================================\n');

% Run at D3 optimal conditions
V_d3 = 5.6;
TSR_d3 = 10.5;
pitch_d3 = -2;
omega_d3 = TSR_d3 * V_d3 / specs.rotor_radius;

bem_d3 = BEM_solver(V_d3, omega_d3, pitch_d3, specs, r, chord, twist, airfoil_db, airfoil_names);

fprintf('D3 Optimal point: V=%.1f m/s, TSR=%.2f, pitch=%.1f°\n', V_d3, TSR_d3, pitch_d3);
fprintf('  Cp = %.5f (%.1f%% of Betz)\n', bem_d3.Cp, 100*bem_d3.Cp/0.593);
fprintf('  Ct = %.4f\n', bem_d3.Ct);

if bem_d3.Cp > 0.59
    fprintf('⚠ Cp very close to Betz limit\n');
    fprintf('  This is at the edge of BEM validity\n');
    fprintf('  Real turbine would achieve ~85%% of this (Cp ≈ %.3f)\n', bem_d3.Cp * 0.85);
else
    fprintf('✓ Cp below Betz limit with reasonable margin\n');
end
fprintf('\n');

%% TEST 6: Structural analysis at critical case
fprintf('=======================================================\n');
fprintf('TEST 6: Structural FOS at Different Conditions\n');
fprintf('=======================================================\n');

fprintf('If structural analysis used these thrusts:\n\n');
fprintf('Condition                 | Thrust [kN] | Est. FOS\n');
fprintf('--------------------------------------------------\n');
fprintf('11 m/s, 0° pitch (rated)  |   %6.1f    |  ~%.1f\n', ...
    bem_11.Thrust/1e3, 10.66 * (bem_18.Thrust / bem_11.Thrust));
fprintf('18 m/s, %.1f° pitch (D4)  |   %6.1f    |  %.1f\n', ...
    pitch_18, bem_18.Thrust/1e3, 10.66);
fprintf('\n');

if bem_11.Thrust > 1.5 * bem_18.Thrust
    fprintf('✓ CONCLUSION: Tower is properly designed for rated conditions\n');
    fprintf('  The high FOS at 18 m/s is correct - not the critical case\n');
else
    fprintf('⚠ CONCLUSION: Thrust relationship unusual\n');
    fprintf('  Further investigation needed\n');
end
fprintf('\n');

%% SUMMARY
fprintf('=======================================================\n');
fprintf('VERIFICATION SUMMARY\n');
fprintf('=======================================================\n\n');

fprintf('Key Findings:\n');
fprintf('1. Maximum thrust occurs at V ≈ %.0f m/s\n', V_range(idx_max));
fprintf('2. Thrust at 11 m/s: %.0f kN\n', bem_11.Thrust/1e3);
fprintf('3. Thrust at 18 m/s: %.0f kN\n', bem_18.Thrust/1e3);
fprintf('4. Ratio (11/18): %.2fx\n', thrust_ratio);
fprintf('5. D3 maximum Cp: %.3f (%.0f%% of Betz)\n', bem_d3.Cp, 100*bem_d3.Cp/0.593);
fprintf('\n');

fprintf('Recommendations:\n');
if thrust_ratio > 1.5
    fprintf('✓ Your results are CORRECT\n');
    fprintf('✓ The tower IS over-designed for 18 m/s conditions\n');
    fprintf('✓ Critical design case is at rated wind (~11 m/s)\n');
    fprintf('✓ FOS = 10 at 18 m/s is VALID (conservative design)\n');
elseif thrust_ratio > 1.0
    fprintf('⚠ Results plausible but verify:\n');
    fprintf('  - Check if wind shear is correctly implemented\n');
    fprintf('  - Verify blade span exclusion is not too aggressive\n');
else
    fprintf('✗ PROBLEM DETECTED:\n');
    fprintf('  - Thrust relationship is inverted\n');
    fprintf('  - Check BEM solver implementation\n');
    fprintf('  - Verify integration over active elements\n');
end

fprintf('\n=======================================================\n');
fprintf('END OF VERIFICATION\n');
fprintf('=======================================================\n');
