function [alpha, Cl, Cd] = airfoil_data()
% AIRFOIL_DATA Returns lift and drag coefficients for representative DU-series airfoil
%
% Outputs:
%   alpha - Angle of attack [deg], vector
%   Cl    - Lift coefficient [-], vector same size as alpha
%   Cd    - Drag coefficient [-], vector same size as alpha
%
% NOTE: These are ASSUMED values based on typical DU-series airfoil characteristics
%       Real airfoil data should be obtained from:
%         - TU Delft airfoil database
%         - Wind tunnel measurements
%         - CFD calculations
%       See ASSUMPTIONS.md for details
%
% Representative airfoil: DU 93-W-210 family characteristics
% Reynolds number: Re ~ 3 million (typical mid-span)
%
% Author: First Run Prototype
% Date: October 15, 2025

%% Angle of attack range
alpha = (-10:0.5:25)';  % From -10° to 25° in 0.5° increments

%% ASSUMED: Lift coefficient Cl(alpha)
% Characteristics:
%   - Zero lift at alpha_0 ≈ 0°
%   - Linear region: Cl ≈ 0.11 per degree (typical for airfoils)
%   - Maximum lift: Cl_max ≈ 1.4 at alpha ≈ 15°
%   - Post-stall: Gradual decrease

% Initialize
Cl = zeros(size(alpha));

for i = 1:length(alpha)
    a = alpha(i);

    if a < -5
        % Pre-stall negative alpha (linear with reduced slope)
        Cl(i) = 0.10 * a;
    elseif a <= 12
        % Linear region (typical lift curve slope)
        Cl(i) = 0.11 * a;
    elseif a <= 15
        % Near stall (reduce slope toward Cl_max)
        Cl_12 = 0.11 * 12;  % Cl at 12 degrees
        Cl_max = 1.4;
        Cl(i) = Cl_12 + (Cl_max - Cl_12) * (a - 12) / (15 - 12);
    else
        % Post-stall (gradual decrease)
        Cl_max = 1.4;
        Cl(i) = Cl_max - 0.06 * (a - 15);
    end
end

%% ASSUMED: Drag coefficient Cd(alpha)
% Characteristics:
%   - Minimum drag: Cd_min ≈ 0.010 at alpha ≈ 2°
%   - Quadratic increase in attached flow region
%   - Sharp increase in stall region (alpha > 15°)

% Initialize
Cd = zeros(size(alpha));

for i = 1:length(alpha)
    a = alpha(i);

    if a < -5
        % High drag at negative angles
        Cd(i) = 0.020 + 0.0008 * (a + 5)^2;
    elseif a <= 15
        % Attached flow: quadratic drag polar
        Cd(i) = 0.010 + 0.0002 * (a - 2)^2;
    else
        % Post-stall: high drag
        Cd_15 = 0.010 + 0.0002 * (15 - 2)^2;
        Cd(i) = Cd_15 + 0.02 * (a - 15) + 0.001 * (a - 15)^2;
    end
end

% Ensure Cd stays positive and reasonable
Cd = max(Cd, 0.008);   % Minimum Cd
Cd = min(Cd, 2.0);     % Maximum Cd (very high but physical)

%% Validation checks
if any(isnan(Cl)) || any(isnan(Cd))
    error('airfoil_data:NaN', 'NaN values detected in airfoil data');
end

if any(Cd < 0)
    error('airfoil_data:NegativeCd', 'Drag coefficient cannot be negative');
end

%% Display summary
fprintf('Airfoil Data Generated:\n');
fprintf('  Angle of attack range: %.1f° to %.1f°\n', min(alpha), max(alpha));
fprintf('  Lift coefficient range: %.3f to %.3f\n', min(Cl), max(Cl));
fprintf('  Drag coefficient range: %.4f to %.4f\n', min(Cd), max(Cd));
fprintf('  Cl_max: %.3f at alpha ≈ %.1f°\n', max(Cl), alpha(Cl == max(Cl)));
fprintf('  Cd_min: %.4f at alpha ≈ %.1f°\n', min(Cd), alpha(Cd == min(Cd)));
fprintf('\n  *** ASSUMED VALUES - representative DU-series airfoil ***\n');
fprintf('  *** See ASSUMPTIONS.md for details ***\n\n');

end
