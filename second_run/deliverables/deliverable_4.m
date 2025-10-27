function results = deliverable_4()
% DELIVERABLE_4 Power Limiting Control
%
% Determine blade pitch necessary to limit power to rated value (2.5 MW)
% at high wind speed (Region 3 operation):
%   - Wind velocity: 15 m/s (from Canvas)
%   - Rotational velocity: 15.5 rpm (maximum from specs)
%
% Canvas-specified operating conditions for second run analysis
%
% Output:
%   results - Structure containing power limiting control results
%
% Author: Second Run - Production Analysis
% Date: October 22, 2025

fprintf('\n=== DELIVERABLE 4: Power Limiting Control ===\n');

%% Load turbine specifications and data
addpath('../data');
addpath('../bem_solver');

specs = turbine_specs();
[r, chord, twist, airfoil_names] = blade_geometry(specs);
airfoil_db = airfoil_data();

%% Operating conditions
V_wind = 15;          % Wind velocity [m/s] (Canvas specified)
rpm = 15.5;           % Maximum rotational velocity [rpm] (from specs)
rated_power = 2.5e6;  % Rated power [W]

fprintf('\n*** CANVAS-SPECIFIED CONDITIONS ***\n');
fprintf('  Wind Velocity: %.2f m/s\n', V_wind);
fprintf('  Rotor Speed: %.2f rpm (maximum)\n', rpm);
fprintf('  Rated Power: %.2f MW\n\n', rated_power / 1e6);

% Convert rpm to rad/s
omega = rpm * 2 * pi / 60;

%% First, check power at zero pitch
fprintf('Checking power at zero pitch...\n');
bem_0 = BEM_solver(V_wind, omega, 0, specs, r, chord, twist, airfoil_db, airfoil_names);
fprintf('  Power at 0° pitch: %.3f MW\n', bem_0.Power / 1e6);

if bem_0.Power <= rated_power
    fprintf('  → No pitch required! Power already below rated.\n');
    pitch_required = 0;
    bem_control = bem_0;
else
    fprintf('  → Pitching required to limit power.\n\n');

    %% Sweep pitch angles to find required pitch
    pitch_angles = 0:0.5:25;  % From 0° to 25°
    n_pitch = length(pitch_angles);

    Power_values = zeros(n_pitch, 1);
    Cp_values = zeros(n_pitch, 1);
    Ct_values = zeros(n_pitch, 1);
    Thrust_values = zeros(n_pitch, 1);

    fprintf('Sweeping pitch angle to find required pitch for power limiting...\n');
    warning('off', 'BEM:AlphaOutOfRange');

    for i = 1:n_pitch
        pitch = pitch_angles(i);

        bem_results = BEM_solver(V_wind, omega, pitch, specs, r, chord, twist, airfoil_db, airfoil_names);

        Power_values(i) = bem_results.Power;
        Cp_values(i) = bem_results.Cp;
        Ct_values(i) = bem_results.Ct;
        Thrust_values(i) = bem_results.Thrust;

        % Progress indicator
        if mod(i, 10) == 0
            fprintf('  Progress: %d/%d (%.0f%%)\n', i, n_pitch, 100*i/n_pitch);
        end
    end

    warning('on', 'BEM:AlphaOutOfRange');
    fprintf('Sweep complete!\n');

    %% Find pitch angle where power crosses rated value
    % Find first index where power drops below rated
    idx_below = find(Power_values <= rated_power, 1, 'first');

    if isempty(idx_below)
        error('Could not find pitch angle to limit power below rated value!');
    end

    % Interpolate for more accurate pitch angle
    if idx_below == 1
        pitch_required = pitch_angles(1);
    else
        % Linear interpolation between two points
        P1 = Power_values(idx_below - 1);
        P2 = Power_values(idx_below);
        pitch1 = pitch_angles(idx_below - 1);
        pitch2 = pitch_angles(idx_below);

        pitch_required = pitch1 + (rated_power - P1) * (pitch2 - pitch1) / (P2 - P1);
    end

    %% Run BEM at required pitch for exact results
    fprintf('\nRunning BEM at required pitch angle (%.3f deg)...\n', pitch_required);
    bem_control = BEM_solver(V_wind, omega, pitch_required, specs, r, chord, twist, airfoil_db, airfoil_names);
end

%% Package results
results = struct();
results.V_wind = V_wind;
results.rpm = rpm;
results.omega = omega;
results.rated_power = rated_power;
results.pitch_angles = pitch_angles';
results.Power_values = Power_values;
results.Cp_values = Cp_values;
results.Ct_values = Ct_values;
results.Thrust_values = Thrust_values;
results.pitch_required = pitch_required;
results.Power_required = bem_control.Power;
results.Cp_control = bem_control.Cp;
results.Ct_control = bem_control.Ct;
results.Thrust_controlled = bem_control.Thrust;
results.Torque_controlled = bem_control.Torque;
results.TSR_control = bem_control.TSR;

% Store BEM details for structural analysis
results.bem_details = bem_control;

%% Display results
fprintf('\n--- POWER LIMITING CONTROL RESULTS ---\n');
fprintf('Operating Conditions (Canvas):\n');
fprintf('  Wind Speed:                 %.2f m/s\n', V_wind);
fprintf('  Rotor Speed:                %.2f rpm (maximum)\n', rpm);
fprintf('  Rated Power:                %.2f MW\n', rated_power / 1e6);
fprintf('\nControl Solution:\n');
fprintf('  Required Pitch Angle:       %.3f deg\n', pitch_required);
fprintf('  Resulting Power:            %.3f MW (target: %.2f MW)\n', ...
    bem_control.Power / 1e6, rated_power / 1e6);
fprintf('  Resulting Cp:               %.5f\n', bem_control.Cp);
fprintf('  Resulting Ct:               %.5f\n', bem_control.Ct);
fprintf('  Thrust Force:               %.1f kN\n', bem_control.Thrust / 1e3);
fprintf('  Tip Speed Ratio:            %.4f\n', bem_control.TSR);
fprintf('\n--- VALIDATION ---\n');
if abs(bem_control.Power - rated_power) / rated_power < 0.05
    fprintf('✓ Power within 5%% of rated: PASS\n');
else
    fprintf('⚠ Power error: %.1f%%\n', 100 * abs(bem_control.Power - rated_power) / rated_power);
end
fprintf('\n');

end
