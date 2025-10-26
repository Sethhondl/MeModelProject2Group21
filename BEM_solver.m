function results = BEM_solver(V_wind, omega, pitch_angle, specs, r, chord, twist, airfoil_db, airfoil_names)
% BEM_SOLVER Blade Element Momentum solver for wind turbine performance
%
% Inputs:
%   V_wind        - Wind velocity [m/s]
%   omega         - Rotor angular velocity [rad/s]
%   pitch_angle   - Blade pitch angle [deg]
%   specs         - Turbine specifications structure
%   r             - Radial positions [m], vector
%   chord         - Chord at each station [m], vector
%   twist         - Twist angle at each station [deg], vector
%   airfoil_db    - Structure containing airfoil data (from airfoil_data)
%   airfoil_names - Cell array of airfoil names for each station
%
% Outputs:
%   results - Structure containing:
%       .Cp         - Coefficient of power [-]
%       .Ct         - Coefficient of thrust [-]
%       .Power      - Mechanical power [W]
%       .Thrust     - Thrust force [N]
%       .Torque     - Shaft torque [N·m]
%       .TSR        - Tip speed ratio [-]
%       .a          - Axial induction factors at each station [-]
%       .ap         - Tangential induction factors at each station [-]
%       .alpha      - Angles of attack at each station [deg]
%       .phi        - Flow angles at each station [deg]
%       .Cl         - Lift coefficients at each station [-]
%       .Cd         - Drag coefficients at each station [-]
%       .F          - Prandtl tip loss factors at each station [-]
%       .Re         - Reynolds numbers at each station [-]
%       .converged  - Convergence flag for each station (1=converged, 0=failed)
%
% Method: Iterative BEM with Prandtl tip loss and Glauert correction
%
% Author: First Run Prototype
% Date: October 15, 2025

%% Extract parameters
R = specs.rotor_radius;
B = specs.num_blades;
rho = specs.air_density;
mu = specs.dynamic_viscosity;  % Dynamic viscosity for Reynolds number
A = specs.swept_area;

% Number of blade elements
n_elements = length(r);

%% Initialize arrays
a = zeros(n_elements, 1);      % Axial induction factor
ap = zeros(n_elements, 1);     % Tangential induction factor
phi = zeros(n_elements, 1);    % Flow angle [rad]
alpha = zeros(n_elements, 1);  % Angle of attack [deg]
Cl = zeros(n_elements, 1);     % Lift coefficient
Cd = zeros(n_elements, 1);     % Drag coefficient
Cn = zeros(n_elements, 1);     % Normal force coefficient
Ct_local = zeros(n_elements, 1);  % Tangential force coefficient
F = zeros(n_elements, 1);      % Prandtl tip loss factor
dT = zeros(n_elements, 1);     % Thrust per blade element [N]
dQ = zeros(n_elements, 1);     % Torque per blade element [N·m]
converged = ones(n_elements, 1);  % Convergence flag
V_local_array = zeros(n_elements, 1);  % Local wind speed at each element [m/s]
Re = zeros(n_elements, 1);     % Reynolds number at each element [-]

%% Convergence parameters
max_iter = 1000;  % Increased from 500
tolerance = 1e-5;
relax_factor = 0.3;  % Under-relaxation for stability

%% Main BEM iteration loop
for i = 1:n_elements

    % Initialize induction factors for this element
    a_old = 0.0;
    ap_old = 0.0;

    % Skip hub region if too close
    % BEM theory breaks down near hub due to 3D effects and extreme flow angles
    % Exclude inner ~5m radius where circular airfoils dominate
    if r(i) < max(specs.hub_radius * 1.5, 5.0)
        converged(i) = 0;
        a(i) = 0;
        ap(i) = 0;
        continue;
    end

    % Calculate local wind speed at this radial position
    % Accounts for atmospheric boundary layer wind shear
    if specs.wind_shear_enabled
        V_local = wind_shear_profile(r(i), V_wind, specs);
    else
        V_local = V_wind;  % Uniform wind field (original behavior)
    end

    % Store local wind speed for force calculations
    V_local_array(i) = V_local;

    % Iteration loop for this blade element
    for iter = 1:max_iter

        % Calculate flow angle [rad]
        % phi = atan( V(1-a) / (omega*r*(1+ap)) )
        numerator = V_local * (1 - a_old);
        denominator = omega * r(i) * (1 + ap_old);

        if abs(denominator) < 1e-10
            phi(i) = pi/2;  % Nearly axial flow
        else
            phi(i) = atan2(numerator, denominator);
        end

        % Calculate angle of attack [deg]
        % alpha = phi - (twist + pitch)
        alpha(i) = rad2deg(phi(i)) - (twist(i) + pitch_angle);

        % Get airfoil data for this blade element
        airfoil_name = airfoil_names{i};
        alpha_data = airfoil_db.(airfoil_name).alpha;
        Cl_data = airfoil_db.(airfoil_name).Cl;
        Cd_data = airfoil_db.(airfoil_name).Cd;

        % Interpolate airfoil coefficients with better extrapolation handling
        if alpha(i) < min(alpha_data) || alpha(i) > max(alpha_data)
            % Clamp alpha to data range and warn
            if iter == 1  % Only warn once per element
                warning('BEM:AlphaOutOfRange', ...
                    'Alpha = %.2f° at r=%.2fm (airfoil %s) is outside data range [%.1f, %.1f] - clamping', ...
                    alpha(i), r(i), strrep(airfoil_name, '_', '-'), min(alpha_data), max(alpha_data));
            end
            % Clamp alpha to available range
            alpha_clamped = max(min(alpha(i), max(alpha_data)), min(alpha_data));
            Cl(i) = interp1(alpha_data, Cl_data, alpha_clamped, 'linear');
            Cd(i) = interp1(alpha_data, Cd_data, alpha_clamped, 'linear');
        else
            Cl(i) = interp1(alpha_data, Cl_data, alpha(i), 'linear');
            Cd(i) = interp1(alpha_data, Cd_data, alpha(i), 'linear');
        end

        % Calculate normal and tangential force coefficients
        Cn(i) = Cl(i) * cos(phi(i)) + Cd(i) * sin(phi(i));
        Ct_local(i) = Cl(i) * sin(phi(i)) - Cd(i) * cos(phi(i));

        % Calculate Prandtl tip loss factor
        if sin(phi(i)) < 1e-6
            F(i) = 1.0;  % Avoid division by zero
        else
            f_tip = (B/2) * (R - r(i)) / (r(i) * sin(phi(i)));
            F(i) = (2/pi) * acos(exp(-f_tip));
            if isnan(F(i)) || F(i) < 0.5
                F(i) = 0.5;  % Limit minimum value
            end
        end

        % Calculate solidity
        sigma = (B * chord(i)) / (2 * pi * r(i));

        % Calculate new induction factors
        % Using momentum theory with tip loss correction

        % Axial induction factor
        K = (4 * F(i) * sin(phi(i))^2) / (sigma * Cn(i));
        if K < 1e-10
            a_new = 0.0;
        else
            a_new = 1 / (1 + K);
        end

        % Apply Glauert correction for high induction (a > 0.4)
        if a_new > 0.4
            % Empirical correction to prevent non-physical thrust
            Ct_temp = sigma * Cn(i) * (1 - a_new)^2 / (sin(phi(i))^2);
            
            if Ct_temp > 0.96
                % Glauert's empirical relation
                a_new = 0.143 + sqrt(0.0203 - 0.6427 * (0.889 - Ct_temp));
                a_new = max(min(a_new, 0.95), 0);  % Limit to [0, 0.95]
            end
            % If Ct_temp <= 0.96, keep the momentum theory value but limit it
            a_new = min(a_new, 0.95);
        end

        % Tangential induction factor
        K_prime = (4 * F(i) * sin(phi(i)) * cos(phi(i))) / (sigma * Ct_local(i));
        if K_prime < -1e-10
            ap_new = 1 / (K_prime - 1);
        else
            ap_new = 0.0;
        end

        % Adaptive under-relaxation (more damping near hub and tip)
        local_relax = relax_factor;
        if r(i) > 0.80 * R  % Near tip (expanded region)
            local_relax = 0.02;  % Very strong damping at tip
        elseif r(i) > 0.70 * R  % Outer blade
            local_relax = 0.05;  % Strong damping
        elseif r(i) < specs.hub_radius * 2.0  % Near hub
            local_relax = 0.1;
        end
        
        % Extra damping for high induction states
        if a_old > 0.4 || abs(a_new - a_old) > 0.1
            local_relax = local_relax * 0.5;  % Cut relaxation in half
        end

        % Under-relaxation for stability
        a_new = local_relax * a_new + (1 - local_relax) * a_old;
        ap_new = local_relax * ap_new + (1 - local_relax) * ap_old;

        % Check convergence
        delta_a = abs(a_new - a_old);
        delta_ap = abs(ap_new - ap_old);

        if delta_a < tolerance && delta_ap < tolerance
            a(i) = a_new;
            ap(i) = ap_new;
            break;  % Converged
        end

        % Update for next iteration
        a_old = a_new;
        ap_old = ap_new;

        % Check if max iterations reached
        if iter == max_iter
            converged(i) = 0;
            a(i) = a_new;
            ap(i) = ap_new;
            % Only warn if not in a sweep operation (check if warnings are on)
            [~, warnID] = lastwarn;
            if ~strcmp(warnID, 'BEM:AlphaOutOfRange') || warning('query', 'BEM:NoConvergence').state(1) == 'o'
                warning('BEM:NoConvergence', ...
                    'No convergence at r=%.2fm after %d iterations (a=%.3f, ap=%.3f)', ...
                    r(i), max_iter, a_new, ap_new);
            end
        end
    end

    % Calculate local forces (per blade)
    % Use local wind speed that accounts for wind shear
    V_rel = sqrt((V_local_array(i) * (1 - a(i)))^2 + (omega * r(i) * (1 + ap(i)))^2);
    dr = 0;  % Will calculate differential from integration

    % Calculate Reynolds number at this station
    % Re = rho * V_rel * chord / mu
    Re(i) = rho * V_rel * chord(i) / mu;

    % Differential thrust and torque (will be integrated later)
    dT(i) = 0.5 * rho * V_rel^2 * chord(i) * Cn(i);  % [N/m] per blade
    dQ(i) = 0.5 * rho * V_rel^2 * chord(i) * Ct_local(i) * r(i);  % [N·m/m] per blade
end

%% Integrate forces along blade span using trapezoidal rule
% Only integrate over converged elements (exclude hub region)
active_idx = find(converged > 0);

if ~isempty(active_idx)
    % Total thrust [N] for all blades (only active sections)
    Thrust = B * trapz(r(active_idx), dT(active_idx));
    
    % Total torque [N·m] for all blades (only active sections)
    Torque = B * trapz(r(active_idx), dQ(active_idx));
else
    % No valid blade elements
    Thrust = 0;
    Torque = 0;
end

% Power [W]
Power = omega * Torque;

%% Calculate performance coefficients
% Available power in wind
P_available = 0.5 * rho * A * V_wind^3;

% Coefficient of power
Cp = Power / P_available;

% Coefficient of thrust
T_reference = 0.5 * rho * A * V_wind^2;
Ct = Thrust / T_reference;

%% Tip speed ratio
TSR = (omega * R) / V_wind;

%% Validation checks
if Cp > 0.593
    warning('BEM:BetzLimit', 'Cp = %.4f exceeds Betz limit (0.593) - check implementation!', Cp);
    % Force invalid results to prevent false optimization
    Cp = 0;  % Mark as invalid solution
    Power = 0;
end

if Ct > 1.5
    warning('BEM:HighThrust', 'Ct = %.4f is unusually high (typically < 1.0)', Ct);
end

if any(a < 0) || any(a > 0.95)
    warning('BEM:InductionRange', 'Induction factors outside typical range [0, 0.5]');
end

if sum(converged) < 0.8 * n_elements
    warning('BEM:PoorConvergence', 'Only %d/%d elements converged', sum(converged), n_elements);
end

%% Package results
results = struct();
results.Cp = Cp;
results.Ct = Ct;
results.Power = Power;
results.Thrust = Thrust;
results.Torque = Torque;
results.TSR = TSR;
results.a = a;
results.ap = ap;
results.alpha = alpha;
results.phi = rad2deg(phi);
results.Cl = Cl;
results.Cd = Cd;
results.F = F;
results.Re = Re;  % Reynolds number at each station
results.converged = converged;
results.V_wind = V_wind;
results.omega = omega;
results.pitch_angle = pitch_angle;

end