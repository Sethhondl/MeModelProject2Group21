function results = deliverable_5(thrust_force, V_wind)
% DELIVERABLE_5 Tower Structural Analysis with Mohr's Circle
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
% Method: 
%   - Cantilever beam with point load at top + distributed wind load
%   - Mohr's circle analysis for principal stresses
%   - von Mises failure criterion
%
% Author: First Run Prototype
% Date: October 22, 2025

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

% Section properties at each height (circular tube)
I = (pi / 64) * (D.^4 - D_inner.^4);  % Second moment of area
c = D / 2;                             % Distance from neutral axis to outer fiber
A = (pi / 4) * (D.^2 - D_inner.^2);   % Cross-sectional area
Q = (D.^3 - D_inner.^3) / 12;         % First moment of area (max at neutral axis)

%% Calculate wind speed profile on tower (with atmospheric boundary layer)
z_ref = specs.hub_height;         % Reference height [m]
alpha = specs.shear_exponent;     % Shear exponent (0.14 for open terrain)
V_tower = V_wind * (z / z_ref).^alpha;  % Wind speed at each tower station [m/s]

%% Calculate distributed wind drag load on tower
rho = specs.air_density;          % Air density [kg/m³]
Cd_tower = specs.tower.Cd;        % Drag coefficient for circular cylinder
q = 0.5 * rho * Cd_tower * D .* V_tower.^2;  % Distributed drag load [N/m]

fprintf('\n--- Tower Wind Loading ---\n');
fprintf('  Wind shear exponent: α = %.2f\n', alpha);
fprintf('  Drag coefficient: Cd = %.2f\n', Cd_tower);
fprintf('  Wind at base (z=%.1f m): %.2f m/s\n', z(1), V_tower(1));
fprintf('  Wind at top (z=%.1f m): %.2f m/s\n', z(end), V_tower(end));
fprintf('  Max distributed load: %.2f N/m (at top)\n', max(q));

%% Calculate shear force distribution
% V(z) = F_thrust + ∫[z to H] q(z') dz'
% Shear force is thrust plus integrated distributed load above each point

V_shear = zeros(size(z));
for i = 1:n_stations
    z_above = z(i:end);
    q_above = q(i:end);
    
    if length(z_above) > 1
        V_shear(i) = F_thrust + trapz(z_above, q_above);
    else
        V_shear(i) = F_thrust;  % At top, only thrust force
    end
end

%% Calculate bending moment distribution
% Point load moment from thrust
M_thrust = F_thrust * (H - z);

% Distributed load moment from tower drag (numerical integration)
M_drag = zeros(size(z));
for i = 1:n_stations
    z_above = z(i:end);
    q_above = q(i:end);
    moment_arm = z_above - z(i);
    integrand = q_above .* moment_arm;
    
    if length(z_above) > 1
        M_drag(i) = trapz(z_above, integrand);
    else
        M_drag(i) = 0;
    end
end

% Total bending moment
M = M_thrust + M_drag;

%% Calculate stress components
% BENDING STRESS (normal stress in axial direction)
% σ_x = M * c / I  (maximum at outer fiber)
sigma_bending = M .* c ./ I;  % [Pa]

% SHEAR STRESS (from transverse shear force)
% For circular tube, max shear stress occurs at neutral axis
% τ_max = V * Q / (I * t)
% For thin-walled circular tube: τ ≈ 2V/A (conservative approximation)
tau_shear = 2 * V_shear ./ A;  % [Pa]

fprintf('\n--- Stress Components ---\n');
fprintf('  Max bending stress: %.2f MPa (at z = %.1f m)\n', max(sigma_bending) / 1e6, z(find(sigma_bending == max(sigma_bending), 1)));
fprintf('  Max shear stress: %.2f MPa (at z = %.1f m)\n', max(tau_shear) / 1e6, z(find(tau_shear == max(tau_shear), 1)));

%% MOHR'S CIRCLE ANALYSIS
% For each station, calculate principal stresses
% State of stress: σ_x (bending), σ_y = 0 (no hoop stress), τ_xy (shear)
%
% Principal stresses from Mohr's circle:
% σ_1, σ_2 = (σ_x + σ_y)/2 ± sqrt[((σ_x - σ_y)/2)^2 + τ_xy^2]
%
% Since σ_y = 0 (no stress in circumferential direction for bending):
% σ_1 = σ_x/2 + sqrt((σ_x/2)^2 + τ_xy^2)
% σ_2 = σ_x/2 - sqrt((σ_x/2)^2 + τ_xy^2)

sigma_x = sigma_bending;
sigma_y = zeros(size(sigma_x));  % No hoop stress from bending
tau_xy = tau_shear;

% Center of Mohr's circle
sigma_avg = (sigma_x + sigma_y) / 2;

% Radius of Mohr's circle
R_mohr = sqrt(((sigma_x - sigma_y) / 2).^2 + tau_xy.^2);

% Principal stresses
sigma_1 = sigma_avg + R_mohr;  % Maximum principal stress
sigma_2 = sigma_avg - R_mohr;  % Minimum principal stress
sigma_3 = zeros(size(sigma_1)); % Out-of-plane stress (zero for thin-walled)

fprintf('\n--- Mohr''s Circle Analysis ---\n');
[max_sigma_1, idx_principal] = max(sigma_1);
fprintf('  Max principal stress (σ₁): %.2f MPa at z = %.1f m\n', max_sigma_1 / 1e6, z(idx_principal));
fprintf('  Min principal stress (σ₂): %.2f MPa at z = %.1f m\n', sigma_2(idx_principal) / 1e6, z(idx_principal));
fprintf('  Mohr circle radius: %.2f MPa\n', R_mohr(idx_principal) / 1e6);

%% VON MISES FAILURE CRITERION
% von Mises stress (equivalent stress):
% σ_vm = sqrt(0.5 * [(σ₁-σ₂)² + (σ₂-σ₃)² + (σ₃-σ₁)²])
%
% For plane stress (σ₃ = 0):
% σ_vm = sqrt(σ₁² - σ₁σ₂ + σ₂²)

sigma_vm = sqrt(sigma_1.^2 - sigma_1.*sigma_2 + sigma_2.^2);

% Find location of maximum von Mises stress
[sigma_vm_max, idx_max] = max(sigma_vm);
z_max_stress = z(idx_max);

% Factor of safety based on von Mises criterion
FOS_vm = sigma_y / sigma_vm_max;

fprintf('\n--- von Mises Failure Analysis ---\n');
fprintf('  Max von Mises stress: %.2f MPa\n', sigma_vm_max / 1e6);
fprintf('  Location: z = %.2f m (%.1f%% of height)\n', z_max_stress, 100 * z_max_stress / H);
fprintf('  Yield strength: %.2f MPa\n', sigma_y / 1e6);
fprintf('  Factor of Safety: %.2f\n', FOS_vm);

%% Calculate deflection using moment-area method
kappa = M ./ (E * I);

% Slope at each point (integrate curvature from top down)
theta = zeros(size(z));
for i = 1:(n_stations-1)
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

deflection_tip = deflection(end);

%% Package results
results = struct();
results.tower_height = H;
results.V_wind = V_wind;
results.Thrust = F_thrust;
results.RNA_weight = W_RNA;
results.z = z;
results.D = D;
results.t = t;
results.I = I;
results.A = A;
results.V_tower = V_tower;
results.q = q;
results.V_shear = V_shear;
results.M_thrust = M_thrust;
results.M_drag = M_drag;
results.M = M;
results.sigma_bending = sigma_bending;
results.tau_shear = tau_shear;
results.sigma_1 = sigma_1;
results.sigma_2 = sigma_2;
results.sigma_vm = sigma_vm;
results.sigma_vm_max = sigma_vm_max;
results.stress_max_location = z_max_stress;
results.sigma_y = sigma_y;
results.FOS_vm = FOS_vm;
results.deflection = deflection;
results.deflection_tip = deflection_tip;
results.deflection_ratio = deflection_tip / H;

%% Display comprehensive results
fprintf('\n=== STRUCTURAL ANALYSIS RESULTS ===\n');

% Moment contribution analysis
M_thrust_base = M_thrust(1);
M_drag_base = M_drag(1);
M_total_base = M(1);
thrust_contribution = M_thrust_base / M_total_base * 100;
drag_contribution = M_drag_base / M_total_base * 100;

fprintf('\nBending Moment at Tower Base:\n');
fprintf('  From rotor thrust:     %.1f kN·m (%.1f%%)\n', M_thrust_base / 1e3, thrust_contribution);
fprintf('  From tower drag:       %.1f kN·m (%.1f%%)\n', M_drag_base / 1e3, drag_contribution);
fprintf('  Total moment:          %.1f kN·m\n', M_total_base / 1e3);

fprintf('\nStress State at Critical Location (z = %.2f m):\n', z_max_stress);
fprintf('  Bending stress (σ_x):  %.2f MPa\n', sigma_bending(idx_max) / 1e6);
fprintf('  Shear stress (τ_xy):   %.2f MPa\n', tau_shear(idx_max) / 1e6);
fprintf('  Principal stress (σ₁): %.2f MPa\n', sigma_1(idx_max) / 1e6);
fprintf('  Principal stress (σ₂): %.2f MPa\n', sigma_2(idx_max) / 1e6);
fprintf('  von Mises stress:      %.2f MPa\n', sigma_vm(idx_max) / 1e6);

fprintf('\nFailure Analysis (von Mises Criterion):\n');
fprintf('  Yield Strength:        %.2f MPa\n', sigma_y / 1e6);
fprintf('  Factor of Safety:      %.2f\n', FOS_vm);

fprintf('\nDeflection:\n');
fprintf('  Tower tip deflection:  %.1f mm (%.3f m)\n', deflection_tip * 1000, deflection_tip);
fprintf('  Deflection/Height:     %.4f (%.3f%%)\n', results.deflection_ratio, 100 * results.deflection_ratio);

fprintf('\n=== VALIDATION ===\n');
if FOS_vm >= 4.0
    fprintf('✓ Factor of safety ≥ 4.0: EXCELLENT (very safe)\n');
elseif FOS_vm >= 3.0
    fprintf('✓ Factor of safety ≥ 3.0: PASS (adequate for design)\n');
elseif FOS_vm >= 2.0
    fprintf('⚠ Factor of safety ≥ 2.0: MARGINAL (consider redesign)\n');
elseif FOS_vm > 1.0
    fprintf('⚠ Factor of safety > 1.0 but < 2.0: UNSAFE (redesign required)\n');
else
    fprintf('✗ Factor of safety < 1.0: FAILURE (yielding predicted)\n');
end

if results.deflection_ratio < 0.01
    fprintf('✓ Deflection < 1%% of height: PASS (acceptable)\n');
elseif results.deflection_ratio < 0.02
    fprintf('⚠ Deflection between 1-2%% of height: MARGINAL\n');
else
    fprintf('⚠ Deflection > 2%% of height: EXCESSIVE\n');
end

fprintf('\n');

end