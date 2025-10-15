function print_summary(results, deliverable_num)
% PRINT_SUMMARY Print formatted summary of results to console
%
% Inputs:
%   results         - Results structure from deliverable functions
%   deliverable_num - Deliverable number (1-5)
%
% Author: First Run Prototype
% Date: October 15, 2025

fprintf('\n');
fprintf('========================================================\n');
fprintf('DELIVERABLE %d RESULTS\n', deliverable_num);
fprintf('========================================================\n');

switch deliverable_num
    case 1
        % Baseline Performance
        fprintf('\n--- Operating Conditions ---\n');
        fprintf('  Wind Velocity:     %.2f m/s\n', results.V_wind);
        fprintf('  Rotor Speed:       %.2f rpm (%.4f rad/s)\n', results.rpm, results.omega);
        fprintf('  Pitch Angle:       %.2f deg\n', results.pitch_angle);
        fprintf('  Tip Speed Ratio:   %.4f\n', results.TSR);
        fprintf('\n--- Performance Results ---\n');
        fprintf('  Coefficient of Power (Cp):  %.5f\n', results.Cp);
        fprintf('  Coefficient of Thrust (Ct): %.5f\n', results.Ct);
        fprintf('  Power:             %.3f MW\n', results.Power / 1e6);
        fprintf('  Thrust:            %.1f kN\n', results.Thrust / 1e3);
        fprintf('  Torque:            %.1f kN·m\n', results.Torque / 1e3);

    case 2
        % Pitch Sweep
        fprintf('\n--- Operating Conditions ---\n');
        fprintf('  Wind Velocity:     %.2f m/s\n', results.V_wind);
        fprintf('  Tip Speed Ratio:   %.4f (fixed)\n', results.TSR);
        fprintf('\n--- Optimization Results ---\n');
        fprintf('  Optimal Pitch Angle:        %.3f deg\n', results.pitch_optimal);
        fprintf('  Maximum Cp:                 %.5f\n', results.Cp_max);
        fprintf('  Power at Optimal Pitch:     %.3f MW\n', results.Power_optimal / 1e6);
        fprintf('  Thrust at Optimal Pitch:    %.1f kN\n', results.Thrust_optimal / 1e3);

    case 3
        % 2D Optimization
        fprintf('\n--- Operating Conditions ---\n');
        fprintf('  Wind Velocity:     %.2f m/s\n', results.V_wind);
        fprintf('\n--- Optimization Results ---\n');
        fprintf('  Optimal Pitch Angle:        %.3f deg\n', results.pitch_optimal);
        fprintf('  Optimal Tip Speed Ratio:    %.4f\n', results.TSR_optimal);
        fprintf('  Optimal Rotor Speed:        %.2f rpm\n', results.rpm_optimal);
        fprintf('  Maximum Cp:                 %.5f\n', results.Cp_max);
        fprintf('  Power at Optimum:           %.3f MW\n', results.Power_optimal / 1e6);
        fprintf('  Thrust at Optimum:          %.1f kN\n', results.Thrust_optimal / 1e3);

    case 4
        % Power Limiting
        fprintf('\n--- Operating Conditions ---\n');
        fprintf('  Wind Velocity:     %.2f m/s\n', results.V_wind);
        fprintf('  Rotor Speed:       %.2f rpm (maximum)\n', results.rpm);
        fprintf('  Rated Power:       %.2f MW\n', results.rated_power / 1e6);
        fprintf('\n--- Control Results ---\n');
        fprintf('  Required Pitch Angle:       %.3f deg\n', results.pitch_required);
        fprintf('  Resulting Cp:               %.5f\n', results.Cp_control);
        fprintf('  Resulting Ct:               %.5f\n', results.Ct_control);
        fprintf('  Power (controlled):         %.3f MW\n', results.Power_required / 1e6);
        fprintf('  Thrust (controlled):        %.1f kN\n', results.Thrust_controlled / 1e3);

    case 5
        % Structural Analysis
        fprintf('\n--- Loading Conditions ---\n');
        fprintf('  Wind Velocity:     %.2f m/s\n', results.V_wind);
        fprintf('  Thrust Force:      %.1f kN\n', results.Thrust / 1e3);
        fprintf('  Tower Height:      %.1f m\n', results.tower_height);
        fprintf('\n--- Structural Results ---\n');
        fprintf('  Maximum Stress:             %.2f MPa (at z = %.1f m)\n', ...
            results.stress_max_value / 1e6, results.stress_max_location);
        fprintf('  Yield Strength:             %.2f MPa\n', results.sigma_y / 1e6);
        fprintf('  Factor of Safety:           %.2f\n', results.factor_of_safety);
        fprintf('  Tower Tip Deflection:       %.1f mm\n', results.deflection_tip * 1000);
        fprintf('  Deflection/Height Ratio:    %.4f\n', results.deflection_tip / results.tower_height);

    otherwise
        error('print_summary:InvalidDeliverable', 'Invalid deliverable number: %d', deliverable_num);
end

fprintf('\n========================================================\n\n');

end
