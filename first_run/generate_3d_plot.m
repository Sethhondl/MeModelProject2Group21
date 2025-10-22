% Generate 3D Surface Plot for Deliverable 3
%
% This script loads the existing results and creates a 3D surface plot
% of the Cp optimization landscape

clear; close all; clc;

fprintf('Loading wind turbine results...\n');
load('wind_turbine_results.mat', 'results_3');

% Create figures directory if needed
figures_dir = fullfile(pwd, 'figures');
if ~exist(figures_dir, 'dir')
    mkdir(figures_dir);
end

fprintf('Generating 3D surface plot for Deliverable 3...\n');

% Create high-resolution interpolated grid for smooth surface
fprintf('Interpolating data for smooth surface...\n');
pitch_interp = linspace(min(results_3.pitch_angles), max(results_3.pitch_angles), 200);
TSR_interp = linspace(min(results_3.TSR_values), max(results_3.TSR_values), 200);
[P_grid, T_grid] = meshgrid(pitch_interp, TSR_interp);

% Interpolate Cp values onto fine grid using cubic interpolation
[P_orig, T_orig] = meshgrid(results_3.pitch_angles, results_3.TSR_values);
Cp_interp = interp2(P_orig, T_orig, results_3.Cp_matrix, P_grid, T_grid, 'cubic');

fprintf('Creating high-resolution 3D surface plot...\n');

% Generate 3D surface plot with interpolated data
figure('Name', 'Deliverable 3 - 3D Surface', 'Position', [100, 100, 1000, 800]);
surf(P_grid, T_grid, Cp_interp, 'EdgeColor', 'none', 'FaceAlpha', 0.95);
hold on;

% Mark optimal point with a red sphere
plot3(results_3.pitch_optimal, results_3.TSR_optimal, results_3.Cp_max, 'ro', ...
    'MarkerSize', 20, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'LineWidth', 2);

% Add Betz limit plane (using interpolated grid)
Z_betz = 0.593 * ones(size(P_grid));
surf(P_grid, T_grid, Z_betz, 'FaceColor', 'r', 'FaceAlpha', 0.2, 'EdgeColor', 'none');

% Labels and formatting
xlabel('Blade Pitch Angle [deg]', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Tip Speed Ratio, \lambda [-]', 'FontSize', 14, 'FontWeight', 'bold');
zlabel('Coefficient of Power, C_P [-]', 'FontSize', 14, 'FontWeight', 'bold');
title(sprintf('Deliverable 3: 3D Power Coefficient Surface (V = %.1f m/s)', results_3.V_wind), ...
    'FontSize', 16, 'FontWeight', 'bold');

% Color settings
colorbar;
colormap(jet);
caxis([0 0.6]);  % Set color axis limits

% Grid and view settings
grid on;
view(45, 30);  % Set 3D viewing angle
set(gca, 'FontSize', 12);

% Add legend
legend({'C_P Surface', 'Optimal Point', 'Betz Limit (0.593)'}, 'Location', 'northeast', 'FontSize', 11);

% Add text annotation for optimal point
text(results_3.pitch_optimal + 1.5, results_3.TSR_optimal + 0.5, results_3.Cp_max + 0.03, ...
    sprintf('  Max C_P = %.4f\n  \\beta_{opt} = %.2f°\n  \\lambda_{opt} = %.2f', ...
    results_3.Cp_max, results_3.pitch_optimal, results_3.TSR_optimal), ...
    'BackgroundColor', 'white', 'EdgeColor', 'black', 'FontSize', 12, 'FontWeight', 'bold');

% Save figure
print(gcf, fullfile(figures_dir, 'deliverable_3_3d_surface.png'), '-dpng', '-r300');
fprintf('✓ 3D surface plot saved: deliverable_3_3d_surface.png\n');

% Also create a rotated view with high-resolution interpolated surface
figure('Name', 'Deliverable 3 - 3D Surface (Alternate View)', 'Position', [120, 120, 1000, 800]);
surf(P_grid, T_grid, Cp_interp, 'EdgeColor', 'none', 'FaceAlpha', 0.95);
hold on;

% Mark optimal point
plot3(results_3.pitch_optimal, results_3.TSR_optimal, results_3.Cp_max, 'ro', ...
    'MarkerSize', 20, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'LineWidth', 2);

% Betz limit plane (using interpolated grid)
surf(P_grid, T_grid, Z_betz, 'FaceColor', 'r', 'FaceAlpha', 0.2, 'EdgeColor', 'none');

% Labels
xlabel('Blade Pitch Angle [deg]', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Tip Speed Ratio, \lambda [-]', 'FontSize', 14, 'FontWeight', 'bold');
zlabel('Coefficient of Power, C_P [-]', 'FontSize', 14, 'FontWeight', 'bold');
title(sprintf('Deliverable 3: 3D Power Coefficient Surface - Alternate View (V = %.1f m/s)', results_3.V_wind), ...
    'FontSize', 16, 'FontWeight', 'bold');

colorbar;
colormap(jet);
caxis([0 0.6]);
grid on;
view(-45, 20);  % Different viewing angle
set(gca, 'FontSize', 12);

legend({'C_P Surface', 'Optimal Point', 'Betz Limit (0.593)'}, 'Location', 'northeast', 'FontSize', 11);

% Save alternate view
print(gcf, fullfile(figures_dir, 'deliverable_3_3d_surface_alt_view.png'), '-dpng', '-r300');
fprintf('✓ 3D surface plot (alternate view) saved: deliverable_3_3d_surface_alt_view.png\n');

fprintf('\n');
fprintf('Both 3D plots generated successfully!\n');
fprintf('View 1: Standard perspective (45°, 30°)\n');
fprintf('View 2: Alternate perspective (-45°, 20°)\n');
fprintf('\n');
