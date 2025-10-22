%% TEST_TOWER_DRAG - Demonstrate tower drag with wind shear
%
% This script tests the new tower drag implementation by running
% deliverable 5 with realistic high-wind conditions
%
% Author: Test script for tower drag implementation
% Date: October 19, 2025

clear; close all; clc;

fprintf('\n');
fprintf('============================================================\n');
fprintf('   TOWER DRAG IMPLEMENTATION TEST\n');
fprintf('============================================================\n');
fprintf('\n');

%% Add paths
addpath('data');
addpath('bem_solver');
addpath('deliverables');

%% Load turbine specifications
specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

%% High wind condition for maximum loading (from Deliverable 4 scenario)
V_wind = 20;           % High wind speed [m/s]
rpm = 15.5;            % Maximum rotor speed [rpm]
pitch_angle = 10;      % Pitched to feather for power limiting [deg]
omega = rpm * 2 * pi / 60;

fprintf('=== Running BEM Analysis for High Wind Condition ===\n');
fprintf('  Wind speed: %.1f m/s\n', V_wind);
fprintf('  Rotor speed: %.1f rpm\n', rpm);
fprintf('  Pitch angle: %.1f deg\n', pitch_angle);
fprintf('\n');

%% Run BEM solver
bem = BEM_solver(V_wind, omega, pitch_angle, specs, r, chord, twist, airfoil_db, airfoil_names);

fprintf('\n--- BEM Results ---\n');
fprintf('  Power:  %.2f MW\n', bem.Power / 1e6);
fprintf('  Thrust: %.1f kN\n', bem.Thrust / 1e3);
fprintf('\n');

%% Run tower structural analysis with drag
fprintf('=== Running Tower Structural Analysis ===\n');
fprintf('(Including distributed wind drag with atmospheric wind shear)\n');
results = deliverable_5(bem.Thrust, V_wind);

%% Summary
fprintf('\n');
fprintf('============================================================\n');
fprintf('   TEST SUMMARY\n');
fprintf('============================================================\n');
fprintf('\n');
fprintf('STATIC ANALYSIS:\n');
fprintf('  ✓ Tower drag calculation with wind shear: IMPLEMENTED\n');
fprintf('  ✓ Wind speed varies from %.2f m/s (base) to %.2f m/s (top)\n', ...
    results.V_tower(1), results.V_tower(end));
fprintf('  ✓ Distributed drag load: %.1f to %.1f N/m\n', ...
    min(results.q), max(results.q));
fprintf('  ✓ Tower drag contributes %.1f%% of total base moment\n', ...
    results.M_drag(1) / results.M(1) * 100);
fprintf('  ✓ Static factor of safety: %.2f\n', results.factor_of_safety);
fprintf('\n');

fprintf('FATIGUE ANALYSIS:\n');
fprintf('  ✓ S-N curve fatigue analysis: IMPLEMENTED\n');
fprintf('  ✓ Design life: %d years (%.0f%% capacity factor)\n', ...
    results.design_life_years, results.capacity_factor * 100);
fprintf('  ✓ Total stress cycles: %.2e cycles\n', results.fatigue_cycles_total);
fprintf('  ✓ Miner damage ratio: D = %.4f\n', results.fatigue_damage_ratio);
fprintf('  ✓ Fatigue safety factor: FS = %.2f\n', results.fatigue_safety_factor);
fprintf('\n');

if results.factor_of_safety > 1.5 && results.fatigue_safety_factor > 10
    fprintf('RESULT: PASS - Both static and fatigue criteria satisfied\n');
elseif results.factor_of_safety > 1.0 && results.fatigue_safety_factor > 1.0
    fprintf('RESULT: MARGINAL - Acceptable but below ideal thresholds\n');
else
    fprintf('RESULT: FAIL - Static or fatigue failure predicted\n');
end
fprintf('\n');
