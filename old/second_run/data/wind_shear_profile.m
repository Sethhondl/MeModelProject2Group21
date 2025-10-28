function V_avg = wind_shear_profile(r, V_ref, specs)
% WIND_SHEAR_PROFILE Calculate azimuth-averaged wind speed at radial position
%
% Implements atmospheric boundary layer wind shear using power law model.
% Accounts for blade rotation - each radial position sees different heights
% as the blade rotates through 360 degrees.
%
% Inputs:
%   r      - Radial position along blade [m]
%   V_ref  - Reference wind speed at hub height [m/s]
%   specs  - Turbine specifications structure containing:
%            .hub_height       - Hub height above ground [m]
%            .wind_ref_height  - Reference height (typically hub height) [m]
%            .shear_exponent   - Power law exponent α [-]
%
% Output:
%   V_avg  - Azimuth-averaged wind speed at radius r [m/s]
%
% Theory:
%   Power Law: V(z) = V_ref × (z/z_ref)^α
%
%   For rotating blade at radius r:
%     Height: z(θ) = z_hub + r×sin(θ)  where θ = azimuth angle
%
%   Azimuth-averaged wind speed:
%     V_avg(r) = (1/2π) ∫[0 to 2π] V(z(θ)) dθ
%
% Author: Updated for wind shear modeling
% Date: October 19, 2025

%% Extract parameters
z_hub = specs.hub_height;        % Hub height [m]
z_ref = specs.wind_ref_height;   % Reference height [m]
alpha = specs.shear_exponent;    % Shear exponent [-]

%% Check if wind shear is enabled
if ~specs.wind_shear_enabled
    % Return uniform wind speed (no shear)
    V_avg = V_ref;
    return;
end

%% Discretize azimuth angle for integration
n_azimuth = 72;  % 72 points = 5° resolution (more than sufficient)
theta = linspace(0, 2*pi, n_azimuth);  % Azimuth angles [rad]

%% Calculate height at each azimuth position
% z(θ) = z_hub + r×sin(θ)
z = z_hub + r * sin(theta);

%% Ensure height is always positive (blade doesn't go below ground)
% For very large turbines or low hub heights, bottom of rotor might be close to ground
z = max(z, 0.1);  % Minimum 0.1 m to avoid singularity at z=0

%% Apply power law at each azimuth position
% V(z) = V_ref × (z/z_ref)^α
V_local = V_ref * (z / z_ref).^alpha;

%% Calculate azimuth average using trapezoidal integration
% V_avg = (1/2π) ∫[0 to 2π] V(θ) dθ
V_avg = trapz(theta, V_local) / (2*pi);

%% Validation checks
if V_avg < 0
    error('wind_shear_profile:NegativeWind', 'Calculated wind speed is negative!');
end

if isnan(V_avg) || isinf(V_avg)
    error('wind_shear_profile:InvalidResult', 'Wind speed calculation resulted in NaN or Inf');
end

% Check that average wind speed is reasonable relative to reference
% For typical shear exponents (0.1-0.3) and hub-mounted reference:
%   - At hub (r=0): V_avg should equal V_ref
%   - Below hub: V_avg should be less than V_ref
%   - Above hub: V_avg should be greater than V_ref
if abs(r) < 1e-3 && abs(V_avg - V_ref) / V_ref > 0.01
    warning('wind_shear_profile:HubWindMismatch', ...
        'At hub (r≈0), V_avg (%.3f) differs from V_ref (%.3f) by >1%%', V_avg, V_ref);
end

end
