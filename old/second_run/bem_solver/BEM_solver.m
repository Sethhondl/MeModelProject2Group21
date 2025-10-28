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
% Method: BASIC BEM following Aerodynamics_Presentation.pdf Equations 75 & 77
%         - No tip loss factor in induction calculations (textbook approach)
%         - No Glauert correction (simplified momentum theory)
%         - Uniform wind field (no wind shear)
%
% Author: Second Run - Basic BEM Implementation
% Date: October 23, 2025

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
max_iter = 500;
tolerance = 1e-5;
relax_factor = 0.3;  % Under-relaxation for stability

%% Main BEM iteration loop
for i = 1:n_elements

    % Initialize induction factors for this element
    a_old = 0.0;
    ap_old = 0.0;

    % Skip hub region if too close
    if r(i) < specs.hub_radius * 1.01
        converged(i) = 0;
        continue;
    end

    % Use uniform wind field (basic BEM assumption)
    V_local = V_wind;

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

        % Interpolate airfoil coefficients
        if alpha(i) < min(alpha_data) || alpha(i) > max(alpha_data)
            % Extrapolation warning (but continue)
            if iter == 1  % Only warn once per element
                warning('BEM:AlphaOutOfRange', ...
                    'Alpha = %.2f° at r=%.2fm (airfoil %s) is outside data range [%.1f, %.1f]', ...
                    alpha(i), r(i), strrep(airfoil_name, '_', '-'), min(alpha_data), max(alpha_data));
            end
        end

        Cl(i) = interp1(alpha_data, Cl_data, alpha(i), 'linear', 'extrap');
        Cd(i) = interp1(alpha_data, Cd_data, alpha(i), 'linear', 'extrap');

        % Calculate normal and tangential force coefficients
        Cn(i) = Cl(i) * cos(phi(i)) + Cd(i) * sin(phi(i));
        Ct_local(i) = Cl(i) * sin(phi(i)) - Cd(i) * cos(phi(i));

        % Calculate Prandtl tip loss factor (for reference/output only)
        % NOTE: In basic BEM per PDF, F is NOT used in induction calculations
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

        % Calculate new induction factors using basic BEM theory
        % Following PDF Equation 75 (no tip loss factor, no Glauert correction)

        % Axial induction factor - PDF Equation 75
        % a = 1 / (4*sin²φ/(σ*Cn) + 1)
        if abs(Cn(i)) < 1e-10
            a_new = 0.0;  % Avoid division by zero
        else
            K = (4 * sin(phi(i))^2) / (sigma * Cn(i));
            a_new = 1 / (1 + K);
            % Limit to physical range (no Glauert correction in basic BEM)
            a_new = max(0.0, min(a_new, 0.95));
        end

        % Tangential induction factor - PDF Equation 77
        % a' = 1 / (4*sinφ*cosφ/(σ*Ct) - 1)
        if abs(Ct_local(i)) < 1e-10
            ap_new = 0.0;  % Avoid division by zero
        else
            K_prime = (4 * sin(phi(i)) * cos(phi(i))) / (sigma * Ct_local(i));
            ap_new = 1 / (K_prime - 1);
            % Limit to reasonable range
            ap_new = max(-0.5, min(ap_new, 0.5));
        end

        % Under-relaxation for stability
        a_new = relax_factor * a_new + (1 - relax_factor) * a_old;
        ap_new = relax_factor * ap_new + (1 - relax_factor) * ap_old;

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
            warning('BEM:NoConvergence', ...
                'No convergence at r=%.2fm after %d iterations (a=%.3f, ap=%.3f)', ...
                r(i), max_iter, a_new, ap_new);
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
% Total thrust [N] for all blades
Thrust = B * trapz(r, dT);

% Total torque [N·m] for all blades
Torque = B * trapz(r, dQ);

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
