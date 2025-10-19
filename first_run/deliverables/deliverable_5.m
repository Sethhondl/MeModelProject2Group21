function results = deliverable_5(thrust_force, V_wind)
% DELIVERABLE_5 Tower Structural Analysis
%
% Perform structural analysis of wind turbine tower under loading conditions
% from Deliverable 4 (high wind, maximum thrust with power limiting)
%
% Inputs:
%   thrust_force - Thrust force from Deliverable 4 [N]
%   V_wind       - Wind velocity [m/s]
%
% Output:
%   results - Structure containing structural analysis results
%
% Method: Cantilever beam with point load at top + distributed wind load
%
% Author: First Run Prototype
% Date: October 15, 2025

fprintf('\n=== DELIVERABLE 5: Tower Structural Analysis ===\n');

%% Load turbine specifications
addpath('../data');
specs = turbine_specs();

%% Extract tower parameters
H = specs.tower.height;               % Tower height [m]
E = specs.tower.E;                    % Young's modulus [Pa]
sigma_y = specs.tower.yield_strength; % Yield strength [Pa]
rho_steel = specs.tower.density;      % Steel density [kg/m³]
m_RNA = specs.RNA_mass;               % RNA mass [kg]
g = 9.81;                             % Gravity [m/s²]

% Load actual tower geometry arrays from CSV data
z_tower = specs.tower.z;                      % Height stations [m]
D_tower = specs.tower.outer_diameter;         % Outer diameter at each station [m]
t_tower = specs.tower.wall_thickness;         % Wall thickness at each station [m]

fprintf('\n--- Tower Specifications ---\n');
fprintf('  Height: %.1f m\n', H);
fprintf('  Base diameter: %.2f m\n', D_tower(1));
fprintf('  Top diameter: %.2f m\n', D_tower(end));
fprintf('  Wall thickness: %.1f - %.1f mm (variable)\n', min(t_tower) * 1000, max(t_tower) * 1000);
fprintf('  Material: %s (σ_y = %.0f MPa)\n', specs.tower.material, sigma_y / 1e6);

%% Loading conditions
F_thrust = thrust_force;  % Thrust force at top [N]
W_RNA = m_RNA * g;        % RNA weight [N]

fprintf('\n--- Loading Conditions ---\n');
fprintf('  Wind velocity: %.2f m/s\n', V_wind);
fprintf('  Rotor thrust: %.1f kN\n', F_thrust / 1e3);
fprintf('  RNA weight: %.1f kN\n', W_RNA / 1e3);

%% Discretize tower along height for analysis
n_stations = 50;
z = linspace(0, H, n_stations)';  % Height from base [m]

% Interpolate tower geometry from CSV data to analysis stations
D = interp1(z_tower, D_tower, z, 'pchip');  % Outer diameter at each station [m]
t = interp1(z_tower, t_tower, z, 'pchip');  % Wall thickness at each station [m]
D_inner = D - 2*t;                           % Inner diameter [m]

% Second moment of area at each height (circular tube)
I = (pi / 64) * (D.^4 - D_inner.^4);

% Distance from neutral axis to outer fiber
c = D / 2;

%% Calculate bending moment distribution
% M(z) = F_thrust * (H - z)  [point load at top]
% Note: Neglecting distributed wind load on tower for simplicity
% (could add this as q(z) = 0.5 * rho * Cd * D(z) * V^2)

M = F_thrust * (H - z);  % Bending moment [N·m]

%% Calculate bending stress
% sigma = M * c / I
stress_max = M .* c ./ I;  % Maximum bending stress at outer fiber [Pa]

% Find maximum stress location
[stress_max_value, idx_max] = max(stress_max);
z_max_stress = z(idx_max);

%% Calculate factor of safety
factor_of_safety = sigma_y / stress_max_value;

%% Calculate deflection using moment-area method
% For cantilever with point load at tip:
% delta(z) = (F * (3*L*z^2 - z^3)) / (6*E*I)  for constant EI
% For variable I, use numerical integration

% Curvature: kappa = M / (E*I)
kappa = M ./ (E * I);

% Slope at each point (integrate curvature from top down)
theta = zeros(size(z));
for i = 1:(n_stations-1)
    % Trapezoidal integration from top (z=H) to current point
    z_int = z(i:end);
    kappa_int = kappa(i:end);
    theta(i) = trapz(z_int, kappa_int);
end

% Deflection (integrate slope from base up)
deflection = zeros(size(z));
for i = 2:n_stations
    z_int = z(1:i);
    theta_int = theta(1:i);
    deflection(i) = trapz(z_int, theta_int);
end

deflection_tip = deflection(end);  % Tip deflection [m]

%% Package results
results = struct();
results.tower_height = H;
results.V_wind = V_wind;
results.Thrust = F_thrust;
results.RNA_weight = W_RNA;
results.z = z;
results.D = D;
results.I = I;
results.M = M;
results.stress_max = stress_max;
results.stress_max_value = stress_max_value;
results.stress_max_location = z_max_stress;
results.sigma_y = sigma_y;
results.factor_of_safety = factor_of_safety;
results.deflection = deflection;
results.deflection_tip = deflection_tip;
results.deflection_ratio = deflection_tip / H;

%% Display results
fprintf('\n--- STRUCTURAL ANALYSIS RESULTS ---\n');
fprintf('Maximum Bending Stress:\n');
fprintf('  Location:              z = %.2f m (%.1f%% of height)\n', ...
    z_max_stress, 100 * z_max_stress / H);
fprintf('  Stress:                %.2f MPa\n', stress_max_value / 1e6);
fprintf('  Yield Strength:        %.2f MPa\n', sigma_y / 1e6);
fprintf('  Factor of Safety:      %.2f\n', factor_of_safety);
fprintf('\nDeflection:\n');
fprintf('  Tower tip deflection:  %.1f mm (%.3f m)\n', deflection_tip * 1000, deflection_tip);
fprintf('  Deflection/Height:     %.4f (%.3f%%)\n', results.deflection_ratio, 100 * results.deflection_ratio);
fprintf('\n--- VALIDATION ---\n');
if factor_of_safety > 1.5
    fprintf('✓ Factor of safety > 1.5: PASS (adequate)\n');
elseif factor_of_safety > 1.0
    fprintf('⚠ Factor of safety > 1.0 but < 1.5: MARGINAL\n');
else
    fprintf('✗ Factor of safety < 1.0: FAIL (yielding predicted)\n');
end
if results.deflection_ratio < 0.01
    fprintf('✓ Deflection < 1%% of height: PASS (acceptable)\n');
else
    fprintf('⚠ Deflection > 1%% of height: HIGH\n');
end
fprintf('\n');

end
