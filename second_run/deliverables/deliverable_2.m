function results = deliverable_2()
% DELIVERABLE_2 Pitch Angle Optimization at Fixed TSR
%
% Sweep blade pitch angle to determine maximum Cp for:
%   - Wind velocity: 15 m/s (from Canvas)
%   - Tip speed ratio: 7.0 (fixed, from Canvas)
%
% Canvas-specified operating conditions for second run analysis
%
% Output:
%   results - Structure containing optimization results
%
% Author: Second Run - Production Analysis
% Date: October 22, 2025

fprintf('\n=== DELIVERABLE 2: Pitch Sweep Optimization ===\n');

%% Load turbine specifications and data
addpath('../data');
addpath('../bem_solver');

specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

%% Operating conditions (FROM CANVAS)
V_wind = 15;          % Wind velocity [m/s] (Canvas specified)
TSR_fixed = 7.0;      % Tip speed ratio [-] (Canvas specified)

fprintf('\n*** CANVAS-SPECIFIED CONDITIONS ***\n');
fprintf('  Wind Velocity: %.2f m/s\n', V_wind);
fprintf('  Tip Speed Ratio: %.2f (fixed)\n', TSR_fixed);
fprintf('\n');

% Calculate required rotor speed for fixed TSR
% TSR = omega * R / V_wind
omega_fixed = (TSR_fixed * V_wind) / specs.rotor_radius;
rpm_fixed = omega_fixed * 60 / (2 * pi);

fprintf('Calculated rotor speed: %.2f rpm (%.4f rad/s)\n', rpm_fixed, omega_fixed);

%% Pitch angle sweep range
pitch_angles = -5:0.5:15;  % From -5° to 15° in 0.5° increments
n_pitch = length(pitch_angles);

% Initialize arrays
Cp_values = zeros(n_pitch, 1);
Ct_values = zeros(n_pitch, 1);
Power_values = zeros(n_pitch, 1);
Thrust_values = zeros(n_pitch, 1);

fprintf('\nSweeping pitch angle from %.1f° to %.1f° (%d points)...\n', ...
    min(pitch_angles), max(pitch_angles), n_pitch);

%% Run BEM solver for each pitch angle
for i = 1:n_pitch
    pitch = pitch_angles(i);

    % Suppress warnings for cleaner output
    warning('off', 'BEM:AlphaOutOfRange');

    bem_results = BEM_solver(V_wind, omega_fixed, pitch, specs, r, chord, twist, airfoil_db, airfoil_names);

    Cp_values(i) = bem_results.Cp;
    Ct_values(i) = bem_results.Ct;
    Power_values(i) = bem_results.Power;
    Thrust_values(i) = bem_results.Thrust;

    % Progress indicator
    if mod(i, 10) == 0
        fprintf('  Progress: %d/%d (%.0f%%)\n', i, n_pitch, 100*i/n_pitch);
    end

    warning('on', 'BEM:AlphaOutOfRange');
end

fprintf('Sweep complete!\n');

%% Find optimal pitch angle
[Cp_max, idx_max] = max(Cp_values);
pitch_optimal = pitch_angles(idx_max);
Power_optimal = Power_values(idx_max);
Thrust_optimal = Thrust_values(idx_max);
Ct_optimal = Ct_values(idx_max);

%% Package results
results = struct();
results.V_wind = V_wind;
results.TSR = TSR_fixed;
results.rpm = rpm_fixed;
results.omega = omega_fixed;
results.pitch_angles = pitch_angles';
results.Cp_values = Cp_values;
results.Ct_values = Ct_values;
results.Power_values = Power_values;
results.Thrust_values = Thrust_values;
results.pitch_optimal = pitch_optimal;
results.Cp_max = Cp_max;
results.Ct_optimal = Ct_optimal;
results.Power_optimal = Power_optimal;
results.Thrust_optimal = Thrust_optimal;

%% Display results
fprintf('\n--- OPTIMIZATION RESULTS ---\n');
fprintf('Operating Conditions (Canvas):\n');
fprintf('  Wind Speed:                 %.2f m/s\n', V_wind);
fprintf('  Tip Speed Ratio:            %.2f (fixed)\n', TSR_fixed);
fprintf('  Rotor Speed:                %.2f rpm\n', rpm_fixed);
fprintf('\nOptimal Configuration:\n');
fprintf('  Optimal Pitch Angle:        %.3f deg\n', pitch_optimal);
fprintf('  Maximum Cp:                 %.5f\n', Cp_max);
fprintf('  Ct at optimal pitch:        %.5f\n', Ct_optimal);
fprintf('  Power at optimal pitch:     %.3f MW\n', Power_optimal / 1e6);
fprintf('  Thrust at optimal pitch:    %.1f kN\n', Thrust_optimal / 1e3);
fprintf('\n');

end
