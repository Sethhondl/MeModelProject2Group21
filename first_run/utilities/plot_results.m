function plot_results(results, plot_type, varargin)
% PLOT_RESULTS Generate publication-quality plots for wind turbine analysis
%
% Inputs:
%   results   - Results structure from BEM_solver or deliverable functions
%   plot_type - Type of plot to generate:
%               'radial_distributions' - Radial distributions (a, alpha, Re, etc.) (Deliverable 1)
%               'pitch_sweep'    - Cp vs pitch angle (Deliverable 2)
%               '2d_optimization' - Cp contour plot (Deliverable 3)
%               'power_limiting'  - Power vs pitch angle (Deliverable 4)
%               'tower_stress'    - Stress vs height (Deliverable 5)
%               'tower_deflection'- Deflection vs height (Deliverable 5)
%   varargin  - Additional parameters specific to plot type
%
% Author: First Run Prototype
% Date: October 15, 2025

%% Set default figure properties
set(0, 'DefaultAxesFontSize', 12);
set(0, 'DefaultAxesFontName', 'Arial');
set(0, 'DefaultLineLineWidth', 2);

%% Generate plot based on type
switch plot_type
    case 'radial_distributions'
        % Deliverable 1: Radial distributions of BEM quantities
        % Extract data from bem_details
        bem = results.bem_details;
        r = varargin{1};  % Radial positions passed as additional argument

        % Create figure with 4 subplots
        figure('Position', [100, 100, 1200, 900]);

        % Subplot 1: Induction factors (a and a')
        subplot(2, 2, 1);
        plot(r, bem.a, 'b-o', 'LineWidth', 2, 'MarkerSize', 4);
        hold on;
        plot(r, bem.ap, 'r-s', 'LineWidth', 2, 'MarkerSize', 4);
        xlabel('Radial Position, r [m]');
        ylabel('Induction Factor [-]');
        title('Axial and Tangential Induction Factors');
        legend('Axial (a)', 'Tangential (a'')', 'Location', 'best');
        grid on;

        % Subplot 2: Angle of attack
        subplot(2, 2, 2);
        plot(r, bem.alpha, 'g-o', 'LineWidth', 2, 'MarkerSize', 4);
        xlabel('Radial Position, r [m]');
        ylabel('Angle of Attack, \alpha [deg]');
        title('Angle of Attack Distribution');
        grid on;
        % Add stall indication line (typical ~15 deg)
        yline(15, 'r--', 'Typical Stall Angle', 'LineWidth', 1.5);

        % Subplot 3: Reynolds number
        subplot(2, 2, 3);
        plot(r, bem.Re / 1e6, 'm-o', 'LineWidth', 2, 'MarkerSize', 4);
        xlabel('Radial Position, r [m]');
        ylabel('Reynolds Number [×10^6]');
        title('Reynolds Number Distribution');
        grid on;
        % Add reference line for typical wind tunnel Re
        yline(3, 'k--', 'Typical Wind Tunnel Re', 'LineWidth', 1.5);

        % Subplot 4: Tip loss factor
        subplot(2, 2, 4);
        plot(r, bem.F, 'c-o', 'LineWidth', 2, 'MarkerSize', 4);
        xlabel('Radial Position, r [m]');
        ylabel('Prandtl Tip Loss Factor, F [-]');
        title('Tip Loss Correction Factor');
        grid on;
        ylim([0, 1.1]);

        % Overall title
        sgtitle(sprintf('Radial Distributions (V = %.1f m/s, \\omega = %.1f rpm, \\beta = %.1f°)', ...
            bem.V_wind, results.omega * 60 / (2*pi), bem.pitch_angle), ...
            'FontSize', 14, 'FontWeight', 'bold');

    case 'pitch_sweep'
        % Deliverable 2: Cp vs pitch angle
        pitch_angles = results.pitch_angles;
        Cp_values = results.Cp_values;

        figure('Position', [100, 100, 800, 600]);
        plot(pitch_angles, Cp_values, 'b-o', 'LineWidth', 2, 'MarkerSize', 6);
        hold on;

        % Mark maximum
        [Cp_max, idx_max] = max(Cp_values);
        pitch_opt = pitch_angles(idx_max);
        plot(pitch_opt, Cp_max, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');

        % Add labels
        xlabel('Blade Pitch Angle [deg]');
        ylabel('Coefficient of Power, C_P [-]');
        title(sprintf('Power Coefficient vs Pitch Angle (V = %.1f m/s, \\lambda = %.2f)', ...
            results.V_wind, results.TSR));
        grid on;

        % Add text annotation
        text(pitch_opt + 1, Cp_max, sprintf('  Max: C_P = %.4f\n  at \\beta = %.2f°', ...
            Cp_max, pitch_opt), 'FontSize', 11);

        % Add Betz limit line
        yline(0.593, 'r--', 'Betz Limit', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');

        legend('C_P', 'Optimal', 'Location', 'best');

    case '2d_optimization'
        % Deliverable 3: 2D contour plot of Cp(pitch, TSR)
        pitch_angles = results.pitch_angles;
        TSR_values = results.TSR_values;
        Cp_matrix = results.Cp_matrix;

        figure('Position', [100, 100, 900, 700]);
        contourf(pitch_angles, TSR_values, Cp_matrix, 20, 'LineWidth', 0.5);
        colorbar;
        colormap(jet);
        hold on;

        % Mark global maximum
        [Cp_max, idx] = max(Cp_matrix(:));
        [row, col] = ind2sub(size(Cp_matrix), idx);
        pitch_opt = pitch_angles(col);
        TSR_opt = TSR_values(row);
        plot(pitch_opt, TSR_opt, 'ro', 'MarkerSize', 15, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'LineWidth', 2);

        % Add labels
        xlabel('Blade Pitch Angle [deg]');
        ylabel('Tip Speed Ratio, \lambda [-]');
        title(sprintf('Power Coefficient Optimization (V = %.1f m/s)', results.V_wind));

        % Add text annotation
        text(pitch_opt + 0.5, TSR_opt + 0.3, sprintf('  Optimum:\n  C_P = %.4f\n  \\beta = %.2f°\n  \\lambda = %.2f', ...
            Cp_max, pitch_opt, TSR_opt), 'FontSize', 11, 'BackgroundColor', 'white', 'EdgeColor', 'black');

        grid on;

    case 'power_limiting'
        % Deliverable 4: Power vs pitch angle
        pitch_angles = results.pitch_angles;
        Power_values = results.Power_values / 1e6;  % Convert to MW

        figure('Position', [100, 100, 800, 600]);
        plot(pitch_angles, Power_values, 'b-o', 'LineWidth', 2, 'MarkerSize', 6);
        hold on;

        % Add rated power line
        yline(2.5, 'r--', 'Rated Power (2.5 MW)', 'LineWidth', 2, 'LabelHorizontalAlignment', 'right');

        % Mark required pitch angle
        pitch_req = results.pitch_required;
        Power_req = results.Power_required / 1e6;
        plot(pitch_req, Power_req, 'go', 'MarkerSize', 12, 'MarkerFaceColor', 'g');

        % Add labels
        xlabel('Blade Pitch Angle [deg]');
        ylabel('Power [MW]');
        title(sprintf('Power vs Pitch Angle (V = %.1f m/s, \\omega = %.2f rpm)', ...
            results.V_wind, results.rpm));
        grid on;

        % Add text annotation
        text(pitch_req + 1, Power_req, sprintf('  Required: \\beta = %.2f°\n  P = %.3f MW', ...
            pitch_req, Power_req), 'FontSize', 11);

        legend('Power', 'Rated Limit', 'Operating Point', 'Location', 'best');

    case 'tower_stress'
        % Deliverable 5: Bending stress vs height
        z = results.z;
        stress_max = results.stress_max / 1e6;  % Convert to MPa

        figure('Position', [100, 100, 800, 600]);
        plot(stress_max, z, 'b-', 'LineWidth', 2);
        hold on;

        % Mark maximum stress location
        [max_stress, idx_max] = max(stress_max);
        z_max = z(idx_max);
        plot(max_stress, z_max, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');

        % Add yield strength line
        xline(results.sigma_y / 1e6, 'r--', sprintf('Yield Strength (%.0f MPa)', results.sigma_y / 1e6), ...
            'LineWidth', 1.5, 'LabelVerticalAlignment', 'bottom');

        % Add labels
        xlabel('Maximum Bending Stress [MPa]');
        ylabel('Height [m]');
        title('Tower Bending Stress Distribution');
        grid on;

        % Add text annotation
        text(max_stress * 0.95, z_max + 3, sprintf('  Max: %.1f MPa at z = %.1f m\n  FS = %.2f', ...
            max_stress, z_max, results.factor_of_safety), 'FontSize', 11);

    case 'tower_deflection'
        % Deliverable 5: Deflection vs height
        z = results.z;
        deflection = results.deflection * 1000;  % Convert to mm

        figure('Position', [100, 100, 800, 600]);
        plot(deflection, z, 'b-', 'LineWidth', 2);
        hold on;

        % Mark tip deflection
        deflection_tip = deflection(end);
        z_tip = z(end);
        plot(deflection_tip, z_tip, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');

        % Add labels
        xlabel('Deflection [mm]');
        ylabel('Height [m]');
        title('Tower Deflection Profile');
        grid on;

        % Add text annotation
        text(deflection_tip * 0.95, z_tip - 3, sprintf('  Tip: %.1f mm', deflection_tip), ...
            'FontSize', 11);

        % Add ground line
        yline(0, 'k-', 'Ground', 'LineWidth', 2);

    otherwise
        error('plot_results:InvalidType', 'Unknown plot type: %s', plot_type);
end

%% Save figure as PNG
% Create output directory if it doesn't exist
output_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'figures');
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% Generate filename
filename = sprintf('%s.png', plot_type);
filepath = fullfile(output_dir, filename);

% Save figure
print(gcf, filepath, '-dpng', '-r300');  % 300 DPI resolution
fprintf('  Figure saved: %s\n', filepath);

end
