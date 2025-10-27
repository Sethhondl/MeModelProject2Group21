%% MAIN_ANALYSIS - Wind Turbine Analysis (All Deliverables) - Second Run
%
% This script runs the complete wind turbine analysis for the UMN Clipper
% C96 2.5 MW wind turbine using REAL DATA and CANVAS CONDITIONS, including:
%   - Deliverable 1: Baseline performance (Cp, Ct)
%   - Deliverable 2: Pitch angle optimization at fixed TSR (Canvas: V=15 m/s, λ=7)
%   - Deliverable 3: Full 2D optimization - pitch and TSR (Canvas: V=15 m/s)
%   - Deliverable 4: Power limiting control (Canvas: V=15 m/s)
%   - Deliverable 5: Tower structural analysis (with Mohr's circle)
%
% KEY IMPROVEMENTS IN SECOND RUN:
%   ✅ Real blade geometry from BladeProfile.csv (44 stations)
%   ✅ Real airfoil data from 4 DU-series CSV files
%   ✅ Real tower geometry from towerSpecs.csv
%   ✅ Canvas-specified operating conditions (V=15 m/s, λ=7)
%   ✅ Atmospheric boundary layer wind shear (α=0.14)
%   ✅ Reynolds number tracking and analysis
%   ✅ Mohr's circle multiaxial stress analysis
%   ✅ High-resolution 3D surface plots
%
% Author: Second Run - Production Analysis
% Date: October 22, 2025

clear; close all; clc;

fprintf('\n');
fprintf('============================================================\n');
fprintf('   UMN CLIPPER C96 WIND TURBINE ANALYSIS - SECOND RUN\n');
fprintf('============================================================\n');
fprintf('\n');
fprintf('*** Production Analysis with REAL DATA and CANVAS CONDITIONS ***\n');
fprintf('*** See ASSUMPTIONS.md for remaining assumptions ***\n');
fprintf('\n');

%% Add paths to subfolders
addpath('data');
addpath('bem_solver');
addpath('deliverables');
addpath('utilities');

%% Create figures directory
figures_dir = fullfile(pwd, 'figures');
if ~exist(figures_dir, 'dir')
    mkdir(figures_dir);
end
fprintf('Figures will be saved to: %s\n\n', figures_dir);

%% Display timestamp
fprintf('Analysis started: %s\n\n', datestr(now));

%% Run Deliverable 1: Baseline Performance
fprintf('\n');
fprintf('************************************************************\n');
fprintf('Running Deliverable 1: Baseline Performance\n');
fprintf('************************************************************\n');

try
    results_1 = deliverable_1();
    fprintf('✓ Deliverable 1 completed successfully\n');
catch ME
    fprintf('✗ Deliverable 1 failed: %s\n', ME.message);
    rethrow(ME);
end

%% Run Deliverable 2: Pitch Sweep Optimization (Canvas: V=15 m/s, λ=7)
fprintf('\n');
fprintf('************************************************************\n');
fprintf('Running Deliverable 2: Pitch Sweep Optimization\n');
fprintf('************************************************************\n');

try
    results_2 = deliverable_2();
    fprintf('✓ Deliverable 2 completed successfully\n');

    % Generate plot
    figure('Name', 'Deliverable 2 - Pitch Sweep', 'Position', [100, 100, 800, 600]);
    plot(results_2.pitch_angles, results_2.Cp_values, 'b-o', 'LineWidth', 2);
    hold on;
    plot(results_2.pitch_optimal, results_2.Cp_max, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
    yline(0.593, 'r--', 'Betz Limit', 'LineWidth', 1.5);
    xlabel('Blade Pitch Angle [deg]');
    ylabel('Coefficient of Power, C_P [-]');
    title(sprintf('Deliverable 2: C_P vs Pitch (V = %.1f m/s, \\lambda = %.2f)', ...
        results_2.V_wind, results_2.TSR));
    grid on;
    legend('C_P', 'Optimum', 'Location', 'best');

    % Save figure
    print(gcf, fullfile(figures_dir, 'deliverable_2_pitch_sweep.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_2_pitch_sweep.png\n');

catch ME
    fprintf('✗ Deliverable 2 failed: %s\n', ME.message);
    rethrow(ME);
end

%% Run Deliverable 3: 2D Optimization (Canvas: V=15 m/s)
fprintf('\n');
fprintf('************************************************************\n');
fprintf('Running Deliverable 3: 2D Optimization (Pitch & TSR)\n');
fprintf('************************************************************\n');

try
    results_3 = deliverable_3();
    fprintf('✓ Deliverable 3 completed successfully\n');

    % Generate contour plot
    figure('Name', 'Deliverable 3 - 2D Optimization', 'Position', [100, 100, 900, 700]);
    contourf(results_3.pitch_angles, results_3.TSR_values, results_3.Cp_matrix, 20);
    colorbar;
    colormap(jet);
    hold on;
    plot(results_3.pitch_optimal, results_3.TSR_optimal, 'ro', ...
        'MarkerSize', 15, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'LineWidth', 2);
    xlabel('Blade Pitch Angle [deg]');
    ylabel('Tip Speed Ratio, \lambda [-]');
    title(sprintf('Deliverable 3: C_P Optimization (V = %.1f m/s)', results_3.V_wind));
    grid on;
    text(results_3.pitch_optimal + 0.5, results_3.TSR_optimal + 0.3, ...
        sprintf('  Max C_P = %.4f\n  \\beta = %.2f°\n  \\lambda = %.2f', ...
        results_3.Cp_max, results_3.pitch_optimal, results_3.TSR_optimal), ...
        'BackgroundColor', 'white', 'EdgeColor', 'black');

    % Save contour figure
    print(gcf, fullfile(figures_dir, 'deliverable_3_2d_optimization.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_3_2d_optimization.png\n');

    % Generate high-resolution 3D surface plot
    fprintf('  → Generating high-resolution 3D surface plot...\n');

    % Create finer grid for smooth surface
    pitch_fine = linspace(min(results_3.pitch_angles), max(results_3.pitch_angles), 200);
    TSR_fine = linspace(min(results_3.TSR_values), max(results_3.TSR_values), 200);
    [PITCH_fine, TSR_fine_grid] = meshgrid(pitch_fine, TSR_fine);

    % Interpolate Cp values onto fine grid using cubic interpolation
    Cp_fine = interp2(results_3.pitch_angles, results_3.TSR_values', results_3.Cp_matrix, ...
                      PITCH_fine, TSR_fine_grid, 'cubic');

    figure('Name', 'Deliverable 3 - 3D Surface', 'Position', [100, 100, 900, 700]);
    surf(PITCH_fine, TSR_fine_grid, Cp_fine, 'EdgeColor', 'none', 'FaceAlpha', 0.9);
    hold on;

    % Mark optimal point with a red sphere
    plot3(results_3.pitch_optimal, results_3.TSR_optimal, results_3.Cp_max, 'ro', ...
        'MarkerSize', 15, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'LineWidth', 2);

    % Add Betz limit plane
    Z_betz = 0.593 * ones(size(PITCH_fine));
    surf(PITCH_fine, TSR_fine_grid, Z_betz, 'FaceColor', 'r', 'FaceAlpha', 0.2, 'EdgeColor', 'none');

    % Labels and formatting
    xlabel('Blade Pitch Angle [deg]', 'FontSize', 12);
    ylabel('Tip Speed Ratio, \lambda [-]', 'FontSize', 12);
    zlabel('Coefficient of Power, C_P [-]', 'FontSize', 12);
    title(sprintf('Deliverable 3: 3D Surface Plot (V = %.1f m/s)', results_3.V_wind), 'FontSize', 14);
    colorbar;
    colormap(jet);
    grid on;
    view(45, 30);  % Set 3D viewing angle

    % Add text annotation for optimal point
    text(results_3.pitch_optimal + 1, results_3.TSR_optimal + 0.5, results_3.Cp_max + 0.02, ...
        sprintf('  Max C_P = %.4f\n  \\beta = %.2f°\n  \\lambda = %.2f', ...
        results_3.Cp_max, results_3.pitch_optimal, results_3.TSR_optimal), ...
        'BackgroundColor', 'white', 'EdgeColor', 'black', 'FontSize', 10);

    % Save 3D figure (standard view)
    print(gcf, fullfile(figures_dir, 'deliverable_3_3d_surface.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_3_3d_surface.png\n');

    % Save alternate view
    view(135, 25);
    print(gcf, fullfile(figures_dir, 'deliverable_3_3d_surface_alt_view.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_3_3d_surface_alt_view.png\n');

catch ME
    fprintf('✗ Deliverable 3 failed: %s\n', ME.message);
    rethrow(ME);
end

%% Run Deliverable 4: Power Limiting Control (Canvas: V=15 m/s)
fprintf('\n');
fprintf('************************************************************\n');
fprintf('Running Deliverable 4: Power Limiting Control\n');
fprintf('************************************************************\n');

try
    results_4 = deliverable_4();
    fprintf('✓ Deliverable 4 completed successfully\n');

    % Generate plot
    figure('Name', 'Deliverable 4 - Power Limiting', 'Position', [100, 100, 800, 600]);
    plot(results_4.pitch_angles, results_4.Power_values / 1e6, 'b-o', 'LineWidth', 2);
    hold on;
    yline(2.5, 'r--', 'Rated Power (2.5 MW)', 'LineWidth', 2);
    plot(results_4.pitch_required, results_4.Power_required / 1e6, 'go', ...
        'MarkerSize', 12, 'MarkerFaceColor', 'g');
    xlabel('Blade Pitch Angle [deg]');
    ylabel('Power [MW]');
    title(sprintf('Deliverable 4: Power vs Pitch (V = %.1f m/s)', results_4.V_wind));
    grid on;
    legend('Power', 'Rated Limit', 'Operating Point', 'Location', 'best');

    % Save figure
    print(gcf, fullfile(figures_dir, 'deliverable_4_power_limiting.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_4_power_limiting.png\n');

catch ME
    fprintf('✗ Deliverable 4 failed: %s\n', ME.message);
    rethrow(ME);
end

%% Run Deliverable 5: Tower Structural Analysis
fprintf('\n');
fprintf('************************************************************\n');
fprintf('Running Deliverable 5: Tower Structural Analysis\n');
fprintf('************************************************************\n');

try
    % Use thrust force from Deliverable 4
    results_5 = deliverable_5(results_4.Thrust_controlled, results_4.V_wind);
    fprintf('✓ Deliverable 5 completed successfully\n');

    % Generate stress plot
    figure('Name', 'Deliverable 5 - Tower Stress', 'Position', [100, 100, 800, 600]);
    plot(results_5.stress_max / 1e6, results_5.z, 'b-', 'LineWidth', 2);
    hold on;
    [max_stress, idx] = max(results_5.stress_max);
    plot(max_stress / 1e6, results_5.z(idx), 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
    xline(results_5.sigma_y / 1e6, 'r--', 'Yield Strength', 'LineWidth', 1.5);
    xlabel('Maximum Bending Stress [MPa]');
    ylabel('Height [m]');
    title('Deliverable 5: Tower Stress Distribution');
    grid on;

    % Save stress figure
    print(gcf, fullfile(figures_dir, 'deliverable_5_tower_stress.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_5_tower_stress.png\n');

    % Generate deflection plot
    figure('Name', 'Deliverable 5 - Tower Deflection', 'Position', [100, 100, 800, 600]);
    plot(results_5.deflection * 1000, results_5.z, 'b-', 'LineWidth', 2);
    hold on;
    plot(results_5.deflection_tip * 1000, results_5.z(end), 'ro', ...
        'MarkerSize', 12, 'MarkerFaceColor', 'r');
    xlabel('Deflection [mm]');
    ylabel('Height [m]');
    title('Deliverable 5: Tower Deflection Profile');
    grid on;
    yline(0, 'k-', 'Ground', 'LineWidth', 2);

    % Save deflection figure
    print(gcf, fullfile(figures_dir, 'deliverable_5_tower_deflection.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_5_tower_deflection.png\n');

catch ME
    fprintf('✗ Deliverable 5 failed: %s\n', ME.message);
    rethrow(ME);
end

%% Summary of All Results
fprintf('\n\n');
fprintf('============================================================\n');
fprintf('   SUMMARY OF ALL RESULTS\n');
fprintf('============================================================\n');

fprintf('\nDELIVERABLE 1 (Baseline Performance):\n');
fprintf('  Cp = %.5f,  Ct = %.5f\n', results_1.Cp, results_1.Ct);
fprintf('  Power = %.3f MW,  Thrust = %.1f kN\n', results_1.Power / 1e6, results_1.Thrust / 1e3);

fprintf('\nDELIVERABLE 2 (Pitch Optimization at Fixed TSR):\n');
fprintf('  Canvas Conditions: V = %.1f m/s, λ = %.2f\n', results_2.V_wind, results_2.TSR);
fprintf('  Optimal pitch = %.3f deg,  Max Cp = %.5f\n', ...
    results_2.pitch_optimal, results_2.Cp_max);
fprintf('  Power = %.3f MW,  Thrust = %.1f kN\n', ...
    results_2.Power_optimal / 1e6, results_2.Thrust_optimal / 1e3);

fprintf('\nDELIVERABLE 3 (Full 2D Optimization):\n');
fprintf('  Canvas Condition: V = %.1f m/s\n', results_3.V_wind);
fprintf('  Optimal pitch = %.3f deg,  Optimal TSR = %.4f\n', ...
    results_3.pitch_optimal, results_3.TSR_optimal);
fprintf('  Max Cp = %.5f,  Power = %.3f MW\n', ...
    results_3.Cp_max, results_3.Power_optimal / 1e6);

fprintf('\nDELIVERABLE 4 (Power Limiting):\n');
fprintf('  Canvas Condition: V = %.1f m/s\n', results_4.V_wind);
fprintf('  Required pitch = %.3f deg\n', results_4.pitch_required);
fprintf('  Power = %.3f MW (target 2.5 MW),  Thrust = %.1f kN\n', ...
    results_4.Power_required / 1e6, results_4.Thrust_controlled / 1e3);

fprintf('\nDELIVERABLE 5 (Tower Structural Analysis):\n');
fprintf('  Max stress = %.2f MPa (at z = %.1f m)\n', ...
    results_5.stress_max_value / 1e6, results_5.stress_max_location);
fprintf('  Factor of safety = %.2f\n', results_5.factor_of_safety);
fprintf('  Tip deflection = %.1f mm\n', results_5.deflection_tip * 1000);

fprintf('\n============================================================\n');
fprintf('   ALL DELIVERABLES COMPLETED SUCCESSFULLY!\n');
fprintf('============================================================\n');

%% Save results
fprintf('\nSaving results to workspace...\n');
save('wind_turbine_results.mat', 'results_1', 'results_2', 'results_3', ...
    'results_4', 'results_5');
fprintf('Results saved to: wind_turbine_results.mat\n');

%% Final notes
fprintf('\n');
fprintf('************************************************************\n');
fprintf('SECOND RUN - PRODUCTION QUALITY ANALYSIS:\n');
fprintf('************************************************************\n');
fprintf('✅ Real blade geometry: BladeProfile.csv (44 stations)\n');
fprintf('✅ Real airfoil data: 4 DU-series CSV files\n');
fprintf('✅ Real tower geometry: towerSpecs.csv\n');
fprintf('✅ Canvas operating conditions: V=15 m/s, λ=7\n');
fprintf('✅ Atmospheric boundary layer wind shear implemented\n');
fprintf('✅ Mohr''s circle stress analysis included\n');
fprintf('✅ High-resolution 3D visualization generated\n');
fprintf('\n');
fprintf('Expected uncertainties with real data: ±5-7%% (aerodynamic)\n');
fprintf('                                       ±8-12%% (structural)\n');
fprintf('\n');
fprintf('See ASSUMPTIONS.md for remaining assumptions.\n');
fprintf('All figures saved at 300 DPI for report.\n');
fprintf('************************************************************\n');

fprintf('\nAnalysis completed: %s\n', datestr(now));
fprintf('\n');
