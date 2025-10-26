%% COMPARE_WIND_SHEAR - Compare results with and without atmospheric wind shear
%
% This script demonstrates the impact of atmospheric boundary layer wind shear
% on wind turbine performance. Runs the baseline case (Deliverable 1) with
% and without wind shear modeling to show the difference.
%
% Author: Updated for wind shear analysis
% Date: October 19, 2025

clear; close all; clc;

fprintf('\n');
fprintf('============================================================\n');
fprintf('   WIND SHEAR IMPACT COMPARISON\n');
fprintf('============================================================\n');
fprintf('\n');

%% Add paths
addpath('data');
addpath('bem_solver');

%% Load turbine specifications
specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

%% Baseline operating conditions (same as Deliverable 1)
V_wind = 10;          % Wind velocity at hub height [m/s]
rpm = 14;             % Rotational velocity [rpm]
pitch_angle = 0;      % Pitch angle [deg]
omega = rpm * 2 * pi / 60;

fprintf('\n=== RUNNING ANALYSIS WITH WIND SHEAR ===\n');
specs_with_shear = specs;
specs_with_shear.wind_shear_enabled = true;
bem_with_shear = BEM_solver(V_wind, omega, pitch_angle, specs_with_shear, ...
    r, chord, twist, airfoil_db, airfoil_names);

fprintf('\n=== RUNNING ANALYSIS WITHOUT WIND SHEAR (Uniform Wind) ===\n');
specs_no_shear = specs;
specs_no_shear.wind_shear_enabled = false;
bem_no_shear = BEM_solver(V_wind, omega, pitch_angle, specs_no_shear, ...
    r, chord, twist, airfoil_db, airfoil_names);

%% Calculate percentage differences
delta_Cp = (bem_with_shear.Cp - bem_no_shear.Cp) / bem_no_shear.Cp * 100;
delta_Power = (bem_with_shear.Power - bem_no_shear.Power) / bem_no_shear.Power * 100;
delta_Thrust = (bem_with_shear.Thrust - bem_no_shear.Thrust) / bem_no_shear.Thrust * 100;

%% Display comparison
fprintf('\n');
fprintf('============================================================\n');
fprintf('   COMPARISON RESULTS\n');
fprintf('============================================================\n');
fprintf('\n');
fprintf('%-30s | %-15s | %-15s | %s\n', 'Parameter', 'No Shear', 'With Shear', 'Change');
fprintf('%-30s-+-%-15s-+-%-15s-+-%s\n', repmat('-',1,30), repmat('-',1,15), repmat('-',1,15), repmat('-',1,10));
fprintf('%-30s | %15.5f | %15.5f | %+.2f%%\n', 'Coefficient of Power (Cp)', bem_no_shear.Cp, bem_with_shear.Cp, delta_Cp);
fprintf('%-30s | %15.5f | %15.5f | %+.2f%%\n', 'Coefficient of Thrust (Ct)', bem_no_shear.Ct, bem_with_shear.Ct, delta_Thrust);
fprintf('%-30s | %15.3f | %15.3f | %+.2f%%\n', 'Power (MW)', bem_no_shear.Power/1e6, bem_with_shear.Power/1e6, delta_Power);
fprintf('%-30s | %15.1f | %15.1f | %+.2f%%\n', 'Thrust (kN)', bem_no_shear.Thrust/1e3, bem_with_shear.Thrust/1e3, delta_Thrust);
fprintf('%-30s | %15.1f | %15.1f | --\n', 'Torque (kN·m)', bem_no_shear.Torque/1e3, bem_with_shear.Torque/1e3);
fprintf('\n');

%% Calculate wind speed profile for visualization
z_hub = specs.hub_height;
R = specs.rotor_radius;
alpha = specs.shear_exponent;

% Heights for plotting
z_plot = linspace(0.1, z_hub + R + 10, 100);  % From near ground to above rotor
V_plot = V_wind * (z_plot / z_hub).^alpha;

% Rotor disk boundaries
z_bottom = z_hub - R;
z_top = z_hub + R;

%% Plot 1: Wind Speed Profile
figure('Position', [100, 100, 1200, 500]);

subplot(1, 2, 1);
plot(V_plot, z_plot, 'b-', 'LineWidth', 2);
hold on;

% Add rotor disk region
fill([0, max(V_plot)*1.2, max(V_plot)*1.2, 0], ...
     [z_bottom, z_bottom, z_top, z_top], ...
     [0.9, 0.9, 1.0], 'EdgeColor', 'none', 'FaceAlpha', 0.3);

% Add horizontal lines
yline(z_hub, 'k--', 'Hub Height', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');
yline(z_bottom, 'r--', 'Bottom of Rotor', 'LineWidth', 1);
yline(z_top, 'r--', 'Top of Rotor', 'LineWidth', 1);
yline(0, 'k-', 'Ground', 'LineWidth', 2);

xlabel('Wind Speed [m/s]');
ylabel('Height Above Ground [m]');
title(sprintf('Atmospheric Boundary Layer Wind Profile (α = %.2f)', alpha));
grid on;
xlim([0, max(V_plot)*1.1]);
ylim([0, max(z_plot)]);
legend('Power Law Profile', 'Rotor Disk', 'Location', 'southeast');

% Add annotations
text(V_wind * 0.5, z_bottom - 5, sprintf('%.2f m/s', V_wind * (z_bottom/z_hub)^alpha), ...
    'FontSize', 10, 'Color', 'red');
text(V_wind * 0.5, z_hub - 5, sprintf('%.2f m/s (ref)', V_wind), ...
    'FontSize', 10, 'Color', 'black', 'FontWeight', 'bold');
text(V_wind * 0.5, z_top + 5, sprintf('%.2f m/s', V_wind * (z_top/z_hub)^alpha), ...
    'FontSize', 10, 'Color', 'red');

%% Plot 2: Power Coefficient Comparison
subplot(1, 2, 2);
bar_data = [bem_no_shear.Cp, bem_with_shear.Cp; ...
            bem_no_shear.Ct, bem_with_shear.Ct];
b = bar(bar_data);
b(1).FaceColor = [0.8, 0.8, 0.8];
b(2).FaceColor = [0.3, 0.6, 1.0];

set(gca, 'XTickLabel', {'C_P', 'C_T'});
ylabel('Coefficient Value');
title('Performance Coefficients Comparison');
legend('No Wind Shear (Uniform)', 'With Wind Shear (α=0.14)', 'Location', 'northwest');
grid on;

% Add Betz limit line for Cp
hold on;
plot([0.5, 1.5], [0.593, 0.593], 'r--', 'LineWidth', 2);
text(1.25, 0.6, 'Betz Limit', 'Color', 'red', 'FontSize', 10);

% Add percentage change labels
for i = 1:2
    change = (bar_data(i,2) - bar_data(i,1)) / bar_data(i,1) * 100;
    text(i, max(bar_data(i,:)) + 0.03, sprintf('+%.1f%%', change), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'Color', [0.2, 0.5, 0.2]);
end

%% Save figure
if ~exist('figures', 'dir')
    mkdir('figures');
end
print(gcf, fullfile('figures', 'wind_shear_comparison.png'), '-dpng', '-r300');
fprintf('Figure saved: figures/wind_shear_comparison.png\n');

%% Summary
fprintf('\n');
fprintf('============================================================\n');
fprintf('   SUMMARY\n');
fprintf('============================================================\n');
fprintf('\n');
fprintf('Wind shear modeling (power law with α = %.2f) shows:\n', alpha);
fprintf('  • Power increases by %.1f%% due to higher winds at top of rotor\n', delta_Power);
fprintf('  • Cp increases by %.1f%%\n', delta_Cp);
fprintf('  • Thrust increases by %.1f%%\n', delta_Thrust);
fprintf('\n');
fprintf('This demonstrates that atmospheric boundary layer effects are\n');
fprintf('significant and should be included for realistic predictions.\n');
fprintf('\n');
fprintf('Wind speed variation across rotor:\n');
fprintf('  • Bottom (%.1f m): %.2f m/s (%.0f%% of hub)\n', ...
    z_bottom, V_wind * (z_bottom/z_hub)^alpha, 100 * (z_bottom/z_hub)^alpha);
fprintf('  • Hub (%.1f m):    %.2f m/s (100%% reference)\n', z_hub, V_wind);
fprintf('  • Top (%.1f m):    %.2f m/s (%.0f%% of hub)\n', ...
    z_top, V_wind * (z_top/z_hub)^alpha, 100 * (z_top/z_hub)^alpha);
fprintf('\n');

fprintf('Analysis complete!\n\n');
