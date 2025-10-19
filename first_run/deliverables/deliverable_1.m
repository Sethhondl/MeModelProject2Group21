function results = deliverable_1()
% DELIVERABLE_1 Baseline Performance Calculation
%
% Calculate coefficient of power (Cp) and coefficient of thrust (Ct)
% at specified baseline conditions:
%   - Wind velocity: 10 m/s
%   - Rotational velocity: 14 rpm
%   - Pitch angle: 0 deg
%
% Output:
%   results - Structure containing baseline performance metrics
%
% Author: First Run Prototype
% Date: October 15, 2025

fprintf('\n=== DELIVERABLE 1: Baseline Performance ===\n');

%% Load turbine specifications and data
addpath('../data');
addpath('../bem_solver');
addpath('../utilities');

specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

%% Baseline operating conditions (from project document)
V_wind = 10;          % Wind velocity [m/s]
rpm = 14;             % Rotational velocity [rpm]
pitch_angle = 0;      % Pitch angle [deg]

% Convert rpm to rad/s
omega = rpm * 2 * pi / 60;

fprintf('Running BEM solver at baseline conditions...\n');

%% Run BEM solver
bem_results = BEM_solver(V_wind, omega, pitch_angle, specs, r, chord, twist, airfoil_db, airfoil_names);

%% Package results
results = struct();
results.Cp = bem_results.Cp;
results.Ct = bem_results.Ct;
results.Power = bem_results.Power;
results.Thrust = bem_results.Thrust;
results.Torque = bem_results.Torque;
results.TSR = bem_results.TSR;
results.V_wind = V_wind;
results.rpm = rpm;
results.omega = omega;
results.pitch_angle = pitch_angle;

% Store detailed BEM results for analysis
results.bem_details = bem_results;

%% Display results
fprintf('\n--- BASELINE PERFORMANCE RESULTS ---\n');
fprintf('Coefficient of Power  (Cp): %.5f\n', results.Cp);
fprintf('Coefficient of Thrust (Ct): %.5f\n', results.Ct);
fprintf('Power:                      %.3f MW\n', results.Power / 1e6);
fprintf('Thrust:                     %.1f kN\n', results.Thrust / 1e3);
fprintf('Torque:                     %.1f kN·m\n', results.Torque / 1e3);
fprintf('Tip Speed Ratio (TSR):      %.4f\n', results.TSR);
fprintf('\n--- VALIDATION CHECKS ---\n');
if results.Cp < 0.593
    fprintf('✓ Cp < 0.593 (Betz limit): PASS\n');
else
    fprintf('✗ Cp exceeds Betz limit: FAIL\n');
end
if results.Ct > 0 && results.Ct < 1.5
    fprintf('✓ Ct in reasonable range: PASS\n');
else
    fprintf('⚠ Ct outside typical range [0.5, 1.0]\n');
end
fprintf('\n');

%% Generate radial distribution plots
fprintf('Generating radial distribution plots...\n');
plot_results(results, 'radial_distributions', r);

end
