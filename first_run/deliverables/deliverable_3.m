function results = deliverable_3()
% DELIVERABLE_3 Full 2D Optimization (Pitch and TSR)
%
% Sweep both blade pitch angle and tip speed ratio to find maximum Cp for:
%   - Canvas Group Value: Wind velocity: 8.4 m/s
%
% NOTE: Actual wind velocity should be obtained from Canvas for your group!
%
% Output:
%   results - Structure containing 2D optimization results
%
% Author: First Run Prototype
% Date: October 15, 2025

fprintf('\n=== DELIVERABLE 3: 2D Optimization (Pitch & TSR) ===\n');

%% Load turbine specifications and data
addpath('../data');
addpath('../bem_solver');

specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

%% Operating conditions
V_wind = 8.4;          % Wind velocity [m/s] (FROM CANVAS)

fprintf('\n*** GROUP-SPECIFIC WIND VELOCITY FROM CANVAS ***\n');
fprintf('  Wind Velocity: %.2f m/s\n', V_wind);
fprintf('\n');

%% Define sweep ranges (expanded to find true optimum)
% Use finer resolution near suspected optimum region
pitch_fine = -10:0.5:-3;      % Fine resolution in negative pitch region
pitch_coarse = -2:1:15;        % Coarser resolution elsewhere
pitch_angles = [pitch_fine, pitch_coarse];  % Combined range

TSR_values = 4:0.25:12;        % TSR from 4 to 12 (finer: 0.25 steps)

n_pitch = length(pitch_angles);
n_TSR = length(TSR_values);

fprintf('Sweep ranges:\n');
fprintf('  Pitch: %.1f° to %.1f° (%d points, variable resolution)\n', ...
    min(pitch_angles), max(pitch_angles), n_pitch);
fprintf('  TSR:   %.2f to %.2f (%d points, 0.25 steps)\n', ...
    min(TSR_values), max(TSR_values), n_TSR);
fprintf('  Total evaluations: %d\n', n_pitch * n_TSR);
fprintf('  (Fine pitch resolution: -10° to -3° in 0.5° steps)\n\n');

%% Initialize result matrices
Cp_matrix = zeros(n_TSR, n_pitch);  % Rows: TSR, Columns: pitch
Ct_matrix = zeros(n_TSR, n_pitch);
Power_matrix = zeros(n_TSR, n_pitch);

%% Run 2D sweep
fprintf('Running 2D parameter sweep...\n');
% Suppress all BEM warnings during sweep
warning('off', 'BEM:AlphaOutOfRange');
warning('off', 'BEM:NoConvergence');
warning('off', 'BEM:InductionRange');
warning('off', 'BEM:PoorConvergence');
warning('off', 'BEM:BetzLimit');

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

% Re-enable warnings
warning('on', 'BEM:AlphaOutOfRange');
warning('on', 'BEM:NoConvergence');
warning('on', 'BEM:InductionRange');
warning('on', 'BEM:PoorConvergence');
warning('on', 'BEM:BetzLimit');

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
fprintf('Global Optimum:\n');
fprintf('  Optimal Pitch Angle:        %.3f deg\n', pitch_optimal);
fprintf('  Optimal Tip Speed Ratio:    %.4f\n', TSR_optimal);
fprintf('  Optimal Rotor Speed:        %.2f rpm\n', rpm_optimal);
fprintf('  Maximum Cp:                 %.5f\n', Cp_max);
fprintf('  Power at optimum:           %.3f MW\n', Power_optimal / 1e6);
fprintf('  Thrust at optimum:          %.1f kN\n', Thrust_optimal / 1e3);

%% Validation checks
fprintf('\n--- VALIDATION ---\n');

% Check Betz limit
if Cp_max < 0.593
    fprintf('✓ Cp < Betz limit (0.593): PASS\n');
    fprintf('  Cp/Betz ratio: %.1f%%\n', 100*Cp_max/0.593);
else
    fprintf('✗ Cp exceeds Betz limit: INVALID RESULT (check BEM implementation)\n');
end

% Check if at boundaries
at_pitch_boundary = (pitch_optimal == min(pitch_angles)) || (pitch_optimal == max(pitch_angles));
at_TSR_boundary = (TSR_optimal == min(TSR_values)) || (TSR_optimal == max(TSR_values));

if at_pitch_boundary && at_TSR_boundary
    fprintf('⚠ WARNING: Optimal at BOTH boundaries - expand sweep ranges\n');
    fprintf('  True optimum likely outside current range\n');
elseif at_pitch_boundary
    fprintf('⚠ Optimal pitch at boundary (%.1f°) - true optimum may be outside range\n', pitch_optimal);
    fprintf('  Consider expanding pitch range\n');
elseif at_TSR_boundary
    fprintf('⚠ Optimal TSR at boundary (%.2f) - true optimum may be outside range\n', TSR_optimal);
    fprintf('  Consider expanding TSR range\n');
else
    fprintf('✓ Optimum is interior point: PASS\n');
    fprintf('  Solution is well-constrained within sweep range\n');
end

% Check for reasonable operating point
if TSR_optimal >= 6 && TSR_optimal <= 10 && pitch_optimal >= -5 && pitch_optimal <= 5
    fprintf('✓ Operating point is in typical range: PASS\n');
else
    fprintf('⚠ Operating point is unusual (but may be valid for low wind)\n');
end

% Count how many valid solutions were found
valid_solutions = sum(Cp_matrix(:) > 0);
total_solutions = numel(Cp_matrix);
fprintf('\nConvergence Statistics:\n');
fprintf('  Valid solutions: %d/%d (%.1f%%)\n', valid_solutions, total_solutions, ...
    100*valid_solutions/total_solutions);

if valid_solutions < 0.5 * total_solutions
    fprintf('  ⚠ Less than 50%% valid solutions - BEM struggling at many conditions\n');
    fprintf('  This is expected at extreme pitch/TSR combinations\n');
else
    fprintf('  ✓ Good convergence rate across parameter space\n');
end

% Additional insight: look at Cp distribution
Cp_valid = Cp_matrix(Cp_matrix > 0);
if ~isempty(Cp_valid)
    fprintf('\nCp Distribution (valid solutions only):\n');
    fprintf('  Mean Cp:   %.4f\n', mean(Cp_valid));
    fprintf('  Median Cp: %.4f\n', median(Cp_valid));
    fprintf('  Max Cp:    %.5f\n', max(Cp_valid));
    fprintf('  Top 5%% of solutions have Cp > %.4f\n', prctile(Cp_valid, 95));
end

fprintf('\n');

end