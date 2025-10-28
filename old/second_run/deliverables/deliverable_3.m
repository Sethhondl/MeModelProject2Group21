function results = deliverable_3()
% DELIVERABLE_3 Full 2D Optimization (Pitch and TSR)
%
% Sweep both blade pitch angle and tip speed ratio to find maximum Cp for:
%   - Wind velocity: 15 m/s (from Canvas)
%
% Canvas-specified operating conditions for second run analysis
%
% Output:
%   results - Structure containing 2D optimization results
%
% Author: Second Run - Production Analysis
% Date: October 22, 2025

fprintf('\n=== DELIVERABLE 3: 2D Optimization (Pitch & TSR) ===\n');

%% Load turbine specifications and data
addpath('../data');
addpath('../bem_solver');

specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

%% Operating conditions (FROM CANVAS)
V_wind = 15;          % Wind velocity [m/s] (Canvas specified)

fprintf('\n*** CANVAS-SPECIFIED CONDITIONS ***\n');
fprintf('  Wind Velocity: %.2f m/s\n', V_wind);
fprintf('\n');

%% Define sweep ranges
pitch_angles = -5:1:15;       % Pitch angle from -5° to 15° (1° steps for speed)
TSR_values = 4:0.5:12;        % TSR from 4 to 12 (0.5 steps)

n_pitch = length(pitch_angles);
n_TSR = length(TSR_values);

fprintf('Sweep ranges:\n');
fprintf('  Pitch: %.1f° to %.1f° (%d points)\n', min(pitch_angles), max(pitch_angles), n_pitch);
fprintf('  TSR:   %.1f to %.1f (%d points)\n', min(TSR_values), max(TSR_values), n_TSR);
fprintf('  Total evaluations: %d\n\n', n_pitch * n_TSR);

%% Initialize result matrices
Cp_matrix = zeros(n_TSR, n_pitch);  % Rows: TSR, Columns: pitch
Ct_matrix = zeros(n_TSR, n_pitch);
Power_matrix = zeros(n_TSR, n_pitch);

%% Run 2D sweep
fprintf('Running 2D parameter sweep...\n');
warning('off', 'BEM:AlphaOutOfRange');

total = n_TSR * n_pitch;
count = 0;

for i = 1:n_TSR
    TSR = TSR_values(i);
    omega = (TSR * V_wind) / specs.rotor_radius;

    for j = 1:n_pitch
        pitch = pitch_angles(j);

        % Run BEM solver
        bem_results = BEM_solver(V_wind, omega, pitch, specs, r, chord, twist, airfoil_db, airfoil_names);

        Cp_matrix(i, j) = bem_results.Cp;
        Ct_matrix(i, j) = bem_results.Ct;
        Power_matrix(i, j) = bem_results.Power;

        count = count + 1;

        % Progress indicator every 10%
        if mod(count, round(total/10)) == 0
            fprintf('  Progress: %d/%d (%.0f%%)\n', count, total, 100*count/total);
        end
    end
end

warning('on', 'BEM:AlphaOutOfRange');
fprintf('Sweep complete!\n');

%% Find global optimum
[Cp_max, idx_max] = max(Cp_matrix(:));
[row_max, col_max] = ind2sub(size(Cp_matrix), idx_max);

pitch_optimal = pitch_angles(col_max);
TSR_optimal = TSR_values(row_max);
omega_optimal = (TSR_optimal * V_wind) / specs.rotor_radius;
rpm_optimal = omega_optimal * 60 / (2 * pi);
Power_optimal = Power_matrix(row_max, col_max);
Thrust_optimal = Ct_matrix(row_max, col_max) * 0.5 * specs.air_density * specs.swept_area * V_wind^2;

%% Package results
results = struct();
results.V_wind = V_wind;
results.pitch_angles = pitch_angles';
results.TSR_values = TSR_values';
results.Cp_matrix = Cp_matrix;
results.Ct_matrix = Ct_matrix;
results.Power_matrix = Power_matrix;
results.pitch_optimal = pitch_optimal;
results.TSR_optimal = TSR_optimal;
results.omega_optimal = omega_optimal;
results.rpm_optimal = rpm_optimal;
results.Cp_max = Cp_max;
results.Power_optimal = Power_optimal;
results.Thrust_optimal = Thrust_optimal;

%% Display results
fprintf('\n--- 2D OPTIMIZATION RESULTS ---\n');
fprintf('Operating Conditions (Canvas):\n');
fprintf('  Wind Speed:                 %.2f m/s\n', V_wind);
fprintf('\nGlobal Optimum:\n');
fprintf('  Optimal Pitch Angle:        %.3f deg\n', pitch_optimal);
fprintf('  Optimal Tip Speed Ratio:    %.4f\n', TSR_optimal);
fprintf('  Optimal Rotor Speed:        %.2f rpm\n', rpm_optimal);
fprintf('  Maximum Cp:                 %.5f\n', Cp_max);
fprintf('  Power at optimum:           %.3f MW\n', Power_optimal / 1e6);
fprintf('  Thrust at optimum:          %.1f kN\n', Thrust_optimal / 1e3);
fprintf('\n');

end
